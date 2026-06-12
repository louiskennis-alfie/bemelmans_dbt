{{
  config(
    materialized = 'ephemeral',
    )
}}

WITH fact_quote_details_gestion AS (
    SELECT 
        id_rubrique AS quote_detail_id,
        quote.quote_id AS quote_id,
        rubrique AS quote_detail_name,
        repere AS reference,
        quantite AS quantity,
        0 as unit_price,
        mass.weight,
        mass.coef_weight,
        time.total_time
    FROM {{ source('gestion_devis', 'rubriques') }} AS detail
    LEFT JOIN {{ ref('fact_quotes_gestion') }} AS quote ON 
        quote.quote_id = detail.id_devis
    LEFT JOIN {{ ref('eph_quote_detail_mass_gestion') }} AS mass ON
        mass.quote_detail_id = detail.id_rubrique
    LEFT JOIN {{ ref('eph_quote_detail_time_gestion') }} AS time ON
        time.quote_detail_id = detail.id_rubrique
)

SELECT 
    *,
    unit_price * quantity AS total_price
FROM fact_quote_details_gestion