{{
  config(
    materialized = 'ephemeral',
    )
}}

WITH base AS (
    SELECT
        -- TRAVAIL
        travail.id_travail as id_travail,
        travail.taux as travail_taux,

        -- PERSONNEL
        personnel.taux as personnel_taux,

        -- CALC
        EXTRACT(HOUR FROM imputation_bureau.heure_debut) AS h1,
        EXTRACT(MINUTE FROM imputation_bureau.heure_debut) AS m1,
        EXTRACT(HOUR FROM imputation_bureau.heure_fin) AS h2,
        EXTRACT(MINUTE FROM imputation_bureau.heure_fin) AS m2

    FROM {{ source('gestion_gestion', 'travaux') }} as travail
    INNER JOIN {{ source('gestion_gestion', 'imputations_b2') }} AS imputation_bureau ON
        imputation_bureau.id_travail = travail.id_travail
    INNER JOIN {{ source('gestion_gestion', 'personnels') }} as personnel ON
        personnel.id_personnel = imputation_bureau.id_ress_hum
),

calc AS (
    SELECT 
        *,
        h2 - h1 + (m2 - m1) / 60.0 AS temps
    FROM base
),

eph_project_execution_prix_bureau_gestion AS (
     SELECT
        id_travail,
        temps * personnel_taux AS temps_MQ,
        temps * personnel_taux * travail_taux / 60 AS prix
    FROM calc
)

SELECT 
    id_travail,
    SUM(temps_MQ) AS temps_MQ,
    SUM(prix) AS prix
FROM eph_project_execution_prix_bureau_gestion
GROUP BY 
    id_travail