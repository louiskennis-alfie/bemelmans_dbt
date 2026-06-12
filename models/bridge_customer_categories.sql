{{
  config(
    materialized = 'table',
    )
}}

WITH bridge_customer_categories AS (
    SELECT
        *
    FROM {{ ref('bridge_customer_categories_gestion') }}
) 

SELECT *
FROM bridge_customer_categories