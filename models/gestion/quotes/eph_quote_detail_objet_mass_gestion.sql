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
        devis.id_devis AS id_devis,

        -- OBJET
        objet.type AS objet_type,
        objet.longueur AS objet_longueur,
        objet.longueur2 AS objet_longueur2,
        objet.largeur AS objet_largeur,
        objet.diametre AS objet_diametre,
        objet.epaisseur AS objet_epaisseur,
        objet.masse AS objet_masse,

        -- CAILLEBOTIS
        caillebotis.largeur_cadre AS caillebotis_largeur_cadre,
        caillebotis.epaisseur_cadre AS caillebotis_epaisseur_cadre,
        caillebotis.entraxe_porteur AS caillebotis_entraxe_porteur,
        caillebotis.largeur_porteur AS caillebotis_largeur_porteur,
        caillebotis.epaisseur_porteur AS caillebotis_epaisseur_porteur,
        caillebotis.entraxe_secondaire AS caillebotis_entraxe_secondaire,
        caillebotis.largeur_secondaire AS caillebotis_largeur_secondaire,
        caillebotis.epaisseur_secondaire AS caillebotis_epaisseur_secondaire,
        
        -- MATIERE
        matiere.densite AS matiere_densite,

        -- PIECE 
        piece.poids AS piece_poids,

        -- PROFIL 
        profil."A" as profil_a,

        -- DEVIS
        devis.coef_masse AS devis_coef_masse,

        -- CALCUL
        {{ getQuantity() }} AS quantite

    FROM {{ source('gestion_devis', 'objets') }} AS objet
    LEFT JOIN {{ source('gestion_biblio', 'matieres') }} AS matiere
        ON objet.id_matiere = matiere.id_matiere
    LEFT JOIN {{ source('gestion_devis', 'rubriques') }} AS rubrique
        ON objet.id_rubrique = rubrique.id_rubrique
    LEFT JOIN {{ source('gestion_biblio', 'caillebotis') }} AS caillebotis
        ON objet.id_caillebotis = caillebotis.id_caillebotis
    LEFT JOIN {{ source('gestion_biblio', 'pieces') }} AS piece
        ON objet.id_piece = piece.id_piece
    LEFT JOIN {{ source('gestion_biblio', 'profils') }} AS profil
        ON objet.id_profil = profil.id_profil
    LEFT JOIN {{ source('gestion_devis', 'devis') }} AS devis
        ON rubrique.id_devis = devis.id_devis
    
),

fact_quote_detail_operation_mass_gestion AS (
    SELECT 
        id_objet,
        id_rubrique,
        {{ getMasse(1) }} AS weight,
        {{ getMasse("devis_coef_masse") }} AS coef_weight
    FROM base

)

SELECT 
    *
FROM fact_quote_detail_operation_mass_gestion