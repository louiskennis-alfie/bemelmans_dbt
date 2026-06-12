{{
  config(
    materialized = 'table',
    )
}}

WITH fact_quote_details AS (
    SELECT
        *
    FROM {{ ref('fact_quote_details_gestion') }}
) 

SELECT *
FROM fact_quote_details