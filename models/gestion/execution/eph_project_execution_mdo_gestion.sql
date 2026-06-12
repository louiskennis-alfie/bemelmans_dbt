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

        -- IMPUTATION
        imputation.id_activite as imputation_id_activite,

        -- PERSONNEL
        personnel.taux as personnel_taux,

        -- CALC
        EXTRACT(HOUR FROM imputation.heure_debut) AS h1,
        EXTRACT(MINUTE FROM imputation.heure_debut) AS m1,
        EXTRACT(HOUR FROM imputation.heure_fin) AS h2,
        EXTRACT(MINUTE FROM imputation.heure_fin) AS m2

    FROM {{ source('gestion_gestion', 'travaux') }} as travail
    INNER JOIN {{ source('gestion_gestion', 'imputations_a2') }} AS imputation ON
        imputation.id_travail = travail.id_travail
    INNER JOIN {{ source('gestion_gestion', 'personnels') }} as personnel ON
        personnel.id_personnel = imputation.id_ress_hum

    UNION ALL 

    SELECT
        -- TRAVAIL
        travail.id_travail as id_travail,
        travail.taux as travail_taux,

        -- IMPUTATION
        imputation.id_activite as imputation_id_activite,

        -- PERSONNEL
        personnel.taux as personnel_taux,

        -- CALC
        EXTRACT(HOUR FROM imputation.heure_debut) AS h1,
        EXTRACT(MINUTE FROM imputation.heure_debut) AS m1,
        EXTRACT(HOUR FROM imputation.heure_fin) AS h2,
        EXTRACT(MINUTE FROM imputation.heure_fin) AS m2

    FROM {{ source('gestion_gestion', 'travaux') }} as travail
    INNER JOIN {{ source('gestion_execution', 'executions') }} AS execution ON
        execution.id_travail = travail.id_travail
    INNER JOIN {{ source('gestion_gestion', 'imputations_ouvriers') }} AS imputation ON
        imputation.id_execution = execution.id_execution
    INNER JOIN {{ source('gestion_gestion', 'personnels') }} as personnel ON
        personnel.id_personnel = imputation.id_personnel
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
        imputation_id_activite,
        temps,
        temps * personnel_taux AS temps_MQ,
        temps * personnel_taux * travail_taux / 60 AS prix
    FROM calc
)

SELECT 
    id_travail,
    SUM(temps) AS temps,
    SUM(temps_MQ) AS temps_MQ,
    SUM(prix) AS prix
FROM eph_project_execution_prix_bureau_gestion
WHERE 
    imputation_id_activite > 0 AND
    imputation_id_activite <= 18
GROUP BY 
    id_travail
