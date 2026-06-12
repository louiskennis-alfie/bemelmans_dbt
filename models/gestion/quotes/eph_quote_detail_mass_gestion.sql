{{
  config(
    materialized = 'ephemeral',
    )
}}

WITH eph_quote_detail_operation_mass_gestion AS (
    SELECT 
        id_rubrique AS quote_detail_id,
        SUM(weight) AS weight,
        SUM(coef_weight) AS coef_weight
    FROM {{ ref('eph_quote_detail_objet_mass_gestion') }}
    GROUP BY 
        quote_detail_id
)

SELECT 
    *
FROM eph_quote_detail_operation_mass_gestion