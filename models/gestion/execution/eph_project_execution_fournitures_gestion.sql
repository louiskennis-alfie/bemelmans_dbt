{{
  config(
    materialized = 'ephemeral',
    )
}}


WITH EXEC_prix_matiere_total_1_1 AS (
    SELECT
        travail.id_travail AS id_travail,
        offre.prix_livraison + offre.prix_certificats AS prix
    FROM {{ source('gestion_gestion', 'travaux') }} AS travail
    INNER JOIN {{ source('gestion_execution', 'executions') }} AS execution ON
        execution.id_travail = travail.id_travail AND
        (execution.type = 'BASE' OR execution.type = 'SUPP')          -- adaptation 1
    INNER JOIN {{ source('gestion_execution', 'lots') }} AS lot ON
        lot.id_execution = execution.id_execution
    INNER JOIN {{ source('gestion_execution', 'offres') }} AS offre ON
        offre.id_offre = lot.id_offre_active                         
),

EXEC_prix_matiere_total_1_2 AS (
    SELECT
        travail.id_travail AS id_travail,
        (rubrique.quantite * ensemble.quantite * assemblage.quant) * (
            CASE
                WHEN prix_objet."PU_matiere_unite" = '€/t'   THEN mass.coef_weight * prix_objet."PU_matiere" / 1000
                WHEN prix_objet."PU_matiere_unite" = '€/kg'  THEN mass.coef_weight * prix_objet."PU_matiere"
                WHEN prix_objet."PU_matiere_unite" = '€/m'   THEN prix_objet."PU_matiere" * objet.longueur / 1000
                WHEN prix_objet."PU_matiere_unite" = '€/p'   THEN prix_objet."PU_matiere"
                WHEN prix_objet."PU_matiere_unite" = '€/100' THEN prix_objet."PU_matiere" / 100
                WHEN prix_objet."PU_matiere_unite" = '€/m²'  THEN surface.surface_projetee_unitaire * prix_objet."PU_matiere"
                WHEN prix_objet."PU_matiere_unite" = '€'     THEN prix_objet."PU_matiere"
                ELSE 0
            END
        ) AS prix

    FROM {{ source('gestion_gestion', 'travaux') }} AS travail
    INNER JOIN {{ source('gestion_execution', 'executions') }} AS execution ON
        execution.id_travail = travail.id_travail AND
        (execution.type = 'BASE' OR execution.type = 'SUPP')          
    INNER JOIN {{ source('gestion_execution', 'rubriques') }} AS rubrique ON
        rubrique.id_execution = execution.id_execution
    INNER JOIN {{ source('gestion_execution', 'ensembles') }} AS ensemble ON
        ensemble.id_rubrique = rubrique.id_rubrique                   
    INNER JOIN {{ source('gestion_execution', 'assemblages') }} AS assemblage ON
        assemblage.id_ensemble = ensemble.id_ensemble                 
    INNER JOIN {{ source('gestion_execution', 'objets') }} AS objet ON
        objet.id_objet = assemblage.id_objet                         
    INNER JOIN {{ source('gestion_execution', 'lots') }} AS lot ON
        lot.id_lot = objet.id_lot
    LEFT JOIN {{ source('gestion_execution', 'prix_objets') }} AS prix_objet ON
        prix_objet.id_objet = objet.id_objet AND
        prix_objet.id_offre = lot.id_offre_active
    LEFT JOIN {{ ref('eph_execution_detail_objet_mass_gestion') }} AS mass ON
        mass.id_objet = objet.id_objet
    LEFT JOIN {{ ref('eph_execution_detail_objet_spu_gestion') }} AS surface ON
        surface.id_objet = objet.id_objet
),

EXEC_prix_matiere_total_1_3 AS (
    SELECT 
        travail.id_travail,
        SUM(        
            (rubrique.quantite * ensemble.quantite * assemblage.quant * pack.quantite) * (
            CASE 
            WHEN din.longueur = 'O' THEN boulon.quantite * prix.prix
            WHEN din.longueur = 'D' THEN boulon.quantite * prix.prix * boulon.longueur / 1000
            ELSE boulon.quantite * prix.prix
        END)) as prix
    FROM {{ source('gestion_gestion', 'travaux') }} as travail
    INNER JOIN {{ source('gestion_execution', 'executions') }} AS execution ON
        execution.id_travail = travail.id_travail AND 
        (execution.type='BASE' OR execution.type='SUPP')
    INNER JOIN {{ source('gestion_execution', 'rubriques') }} AS rubrique ON
        rubrique.id_execution = execution.id_execution
    INNER JOIN {{ source('gestion_execution', 'ensembles') }} AS ensemble ON
        ensemble.id_rubrique = rubrique.id_rubrique
    INNER JOIN {{ source('gestion_execution', 'assemblages') }} AS assemblage ON
        assemblage.id_ensemble = ensemble.id_ensemble
    INNER JOIN {{ source('gestion_execution', 'objets') }} AS objet ON
        objet.id_objet = assemblage.id_objet
    INNER JOIN {{ source('gestion_execution', 'packs') }} AS pack ON
        pack.id_objet = objet.id_objet
    INNER JOIN {{ source('gestion_execution', 'boulons') }} AS boulon ON
        boulon.id_pack = pack.id_pack  
    INNER JOIN {{ source('gestion_biblio', 'BLS__produits') }} AS din ON
        din.id_produit = boulon.id_din  
    INNER JOIN {{ source('gestion_biblio', 'BLS__qualites') }} AS qualite ON
        qualite.id_qualite = pack.id_qualite
    LEFT JOIN {{ source('gestion_execution', 'bls_prix') }} AS prix ON
        prix.id_execution = execution.id_execution AND
        prix.id_qualite = pack.id_qualite AND
        prix.id_din = boulon.id_din AND
        prix.id_metrique = pack.id_metrique AND
        (
            (
                din.longueur = 'O' AND
                prix.longueur = boulon.longueur 
            ) OR
            (
                din.longueur <> 'O'
            )
        ) AND
        (
            (
                qualite.traitement = 'O' AND
                prix.id_traitement = pack.id_traitement 
            ) OR
            (
                qualite.traitement <> 'O' 
            )
        )
    GROUP BY
        travail.id_travail
),

EXEC_prix_matiere_total_2 AS (
    SELECT 
        imputation.id_travail AS id_travail,
        SUM(imputation.prix * devise.taux) AS prix
    FROM {{ source('gestion_gestion','imputations_m') }} AS imputation
    INNER JOIN {{ source('gestion_gestion', 'devises') }} AS devise ON
        devise.id_devise = imputation.id_devise
    WHERE
        imputation.id_destination = 0
    GROUP BY 
        imputation.id_travail
),

EXEC_prix_matiere_total_3 AS (
    SELECT 
        imputation.id_travail AS id_travail,
        SUM(imputation.prix * devise.taux) AS prix
    FROM {{ source('gestion_gestion','imputations_m') }} AS imputation
    INNER JOIN {{ source('gestion_gestion', 'devises') }} AS devise ON
        devise.id_devise = imputation.id_devise
    WHERE
        imputation.id_destination = 1
    gROUP BY 
        imputation.id_travail
),

EXEC_prix_matiere_total_4 AS (
    SELECT 
        imputation.id_travail AS id_travail,
        SUM(imputation.prix * devise.taux) AS prix
    FROM {{ source('gestion_gestion','imputations_m') }} AS imputation
    INNER JOIN {{ source('gestion_gestion', 'devises') }} AS devise ON
        devise.id_devise = imputation.id_devise
    WHERE
        imputation.id_destination = 2
    GROUP BY 
        imputation.id_travail
),

EXEC_prix_matiere_total_5 AS (
    SELECT 
        bdc.id_travail AS id_travail,
        SUM(facture.montant) AS prix
    FROM {{ source('gestion_gestion','bdc') }} AS bdc
    INNER JOIN {{ source('gestion_gestion', 'DIVERS__factures') }} AS facture ON
        facture.id_bdc = bdc.id_bdc
    GROUP BY 
        bdc.id_travail
),

EXEC_prix_matiere_total AS (
    SELECT 
        *,
        '1.1' AS source
    FROM EXEC_prix_matiere_total_1_1

    UNION ALL

    SELECT 
        *,
        '1.2' AS source
    FROM EXEC_prix_matiere_total_1_2

    UNION ALL

    SELECT 
        *,
        '1.3' AS source
    FROM EXEC_prix_matiere_total_1_3

    UNION ALL
    
    SELECT 
        *,
        '2' AS source
    FROM EXEC_prix_matiere_total_2

    UNION ALL

    SELECT 
        *,
        '3' AS source
    FROM EXEC_prix_matiere_total_3

    UNION ALL

    SELECT 
        *,
        '4' AS source
    FROM EXEC_prix_matiere_total_4
    
    UNION ALL

    SELECT 
        *,
        '5' AS source
    FROM EXEC_prix_matiere_total_5
)

SELECT 
    id_travail,
    SUM(prix) AS prix
FROM EXEC_prix_matiere_total
WHERE 
    id_travail = 10969
GROUP BY 
    id_travail

