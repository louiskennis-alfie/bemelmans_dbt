{{
  config(
    materialized = 'ephemeral',
    )
}}

WITH dim_customer_categories_gestion AS (
    SELECT
        id_categorie as customer_category_id,
        categorie as customer_category_name
    FROM {{ source('gestion_gestion', 'REPERTOIRE__categories') }}
)

SELECT *
FROM dim_customer_categories_gestion