{{
  config(
    materialized = 'ephemeral',
    )
}}

WITH dim_project_status_gestion AS (
    SELECT
        id_etat_trav as project_status_id,
        etat_trav as project_status_name
    FROM {{ source('gestion_gestion', 'TRAVAUX__etats') }}
)

SELECT *
FROM dim_project_status_gestion