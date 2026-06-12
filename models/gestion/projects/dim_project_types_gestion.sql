{{
  config(
    materialized = 'ephemeral'
    )
}}

WITH dim_project_types_gestion AS (
    SELECT
        id_type as project_type_id,
        type as project_type_name
    FROM {{ source('gestion_biblio', 'types_travaux') }}
)

SELECT *
FROM dim_project_types_gestion