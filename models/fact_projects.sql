{{
  config(
    materialized = 'table',
    )
}}

WITH fact_projects AS (
    SELECT
        *
    FROM {{ ref('fact_projects_gestion') }}
)

SELECT *
FROM fact_projects