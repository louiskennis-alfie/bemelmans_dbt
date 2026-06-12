{{
  config(
    materialized = 'table'
    )
}}

WITH dim_project_types AS (
    SELECT
        *
    FROM {{ ref('dim_project_types_gestion') }}
)

SELECT *
FROM dim_project_types