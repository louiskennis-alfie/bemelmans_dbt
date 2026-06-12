{{
  config(
    materialized = 'table',
    )
}}

WITH fact_quotes AS (
    SELECT
        *
    FROM {{ ref('fact_quotes_gestion') }}
) 

SELECT *
FROM fact_quotes