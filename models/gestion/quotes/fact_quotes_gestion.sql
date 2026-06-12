{{
  config(
    materialized = 'ephemeral',
    )
}}

WITH fact_quotes_gestion AS (
  SELECT 
    devis.id_devis AS quote_id,
    projects.project_id AS project_id,
    CONCAT('DEV-', devis.id_devis) AS reference,
    projects.customer_id AS customer_id,
    devis.titre AS quote_name,
    devis.prix_revient_mo AS labor_cost,
    devis.prix_revient_autre AS other_cost,
    devis.prix_vente AS sale_price,
    devis.temps_execution AS labor_time,
    devis.type AS quote_type,
    devis.marge_erreur AS error_margin,
    devis.date_creation::date AS creation_date
  FROM {{ source('gestion_devis', 'devis') }} AS devis
  LEFT JOIN {{ ref('fact_projects_gestion') }} AS projects ON 
    devis.id_travail = projects.project_id
)

SELECT *
FROM fact_quotes_gestion