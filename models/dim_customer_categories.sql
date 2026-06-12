{{
  config(
    materialized = 'table',
    )
}}

WITH dim_customer_categories AS (
    SELECT
        *
    FROM {{ ref('dim_customer_categories_gestion') }}
) 

SELECT *
FROM dim_customer_categories