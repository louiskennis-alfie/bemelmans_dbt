{{
  config(
    materialized = 'ephemeral',
    )
}}

WITH eph_execution_detail_objet_quantity AS (
    SELECT 
        objet.id_objet AS id_objet,
        SUM(rubrique.quantite * ensemble.quantite * assemblage.quant) AS quantite_totale
    FROM {{ source('gestion_execution', 'objets') }} AS objet
    INNER JOIN {{ source('gestion_execution', 'assemblages') }} AS assemblage ON
        assemblage.id_objet = objet.id_objet
    INNER JOIN {{ source('gestion_execution', 'ensembles') }} AS ensemble ON
        ensemble.id_ensemble = assemblage.id_ensemble
    INNER JOIN {{ source('gestion_execution', 'rubriques') }} AS rubrique ON
        rubrique.id_rubrique = ensemble.id_rubrique
    GROUP BY objet.id_objet
)

SELECT 
    *
FROM eph_execution_detail_objet_quantity