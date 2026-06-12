{{
  config(
    materialized = 'ephemeral',
    )
}}


WITH EXEC_prix_frais_total_1 AS (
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


EXEC_prix_frais_total AS (
    SELECT 
        *,
        '1' AS source
    FROM EXEC_prix_frais_total_1
)

SELECT 
    id_travail,
    SUM(prix) AS prix
FROM EXEC_prix_frais_total
WHERE 
    id_travail = 10969
GROUP BY 
    id_travail

