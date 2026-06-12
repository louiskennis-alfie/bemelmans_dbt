{{
  config(
    materialized = 'table'
    )
}}

WITH dim_project_status AS (
    SELECT
        *
    FROM {{ ref('dim_project_status_gestion') }}
)

SELECT *
FROM dim_project_status