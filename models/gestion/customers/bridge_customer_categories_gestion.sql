{{
  config(
    materialized = 'ephemeral',
    )
}}

WITH bridge_customer_categories_gestion AS (
    SELECT 
        customers.customer_id,
        customer_categories.customer_category_id
    FROM {{ source('gestion_gestion', 'REPERTOIRE__affectations') }} AS affectations
    LEFT JOIN {{ ref('dim_customer_categories_gestion') }} AS customer_categories
        ON affectations.id_categorie = customer_categories.customer_category_id
    LEFT JOIN {{ ref('dim_customers_gestion') }} AS customers
        ON affectations.id_entreprise = customers.customer_id
)

SELECT *
FROM bridge_customer_categories_gestion