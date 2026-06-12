{{
  config(
    materialized = 'table'
    )
}}

WITH dim_customers AS (
    SELECT
        *
    FROM {{ ref('dim_customers_gestion') }}
)

SELECT *
FROM dim_customers