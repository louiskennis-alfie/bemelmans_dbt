{{
  config(
    materialized = 'ephemeral',
    )
}}

WITH base AS (
    SELECT 
        -- ID
        objet.id_objet AS id_objet,
        rubrique.id_rubrique AS id_rubrique,
        
        -- OBJET
        objet.longueur AS objet_longueur,

        -- PRIX OBJET
        prix_objet."PU_matiere_unite" AS prix_objet_pu_matiere_unite,
        prix_objet."PU_matiere" AS prix_objet_pu_matiere,

        -- MASS
        mass.coef_weight AS mass_coef_weight,

        -- CALC 
        {{ getQuantity() }} AS quantite

    FROM {{ source('gestion_devis', 'rubriques') }} AS rubrique
    LEFT JOIN {{ source('gestion_devis', 'objets') }} AS objet
        ON rubrique.id_rubrique = objet.id_rubrique
    LEFT JOIN {{ ref("eph_quote_detail_objet_mass_gestion") }} AS mass
        ON mass.id_objet = objet.id_objet
    LEFT JOIN {{ source('gestion_devis', 'lots') }} AS lot
        ON lot.id_lot = objet.id_lot
    LEFT JOIN {{ source('gestion_devis', 'prix_objets') }} AS prix_objet ON 
        prix_objet.id_objet = objet.id_objet AND
        prix_objet.id_offre = lot.id_offre_active
        
),


eph_quote_detail_price_gestion AS (
    SELECT 
        id_rubrique,
        CASE 
            WHEN prix_objet_pu_matiere_unite = '€/t' THEN prix_objet_pu_matiere * mass_coef_weight / 1000
            WHEN prix_objet_pu_matiere_unite = '€/kg' THEN prix_objet_pu_matiere * mass_coef_weight
            WHEN prix_objet_pu_matiere_unite = '€/m' THEN prix_objet_pu_matiere * objet_longueur * quantite / 1000
            WHEN prix_objet_pu_matiere_unite = '€/m²' THEN 0
            WHEN prix_objet_pu_matiere_unite = '€/p' THEN 0
            WHEN prix_objet_pu_matiere_unite = '€/100' THEN 0
            WHEN prix_objet_pu_matiere_unite = '€' THEN 0
            ELSE 0
        END AS price
    FROM base
)

SELECT
    id_rubrique AS quote_detail_id,
    price AS price
FROM eph_quote_detail_price_gestion
WHERE 
    id_rubrique = 65879