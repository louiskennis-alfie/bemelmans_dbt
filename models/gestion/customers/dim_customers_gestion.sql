{{
  config(
    materialized = 'ephemeral'
    )
}}

WITH dim_customers_gestion AS (
    SELECT
        entreprises.id_entreprise as customer_id,
        entreprise as customer_name
    FROM {{ source('gestion_gestion', 'entreprises') }} AS entreprises
    WHERE 
	    entreprise IS NOT NULL OR 
	    entreprise <> ''
)

SELECT *
FROM dim_customers_gestion