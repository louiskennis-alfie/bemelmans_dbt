{{
  config(
    materialized = 'ephemeral',
    )
}}

WITH fact_projects_gestion AS (
    SELECT
      travail.id_travail as project_id,
      CONCAT('TRAV-', travail.id_travail) as reference,
      travail as project_name,
      customers.customer_id as customer_id,
      types.project_type_id as project_type_id,
      status.project_status_id as project_status_id,
      description as project_description,
      etat_soumission as submission_type,
      renderers.customer_id as renderer_id,
      architects.customer_id as architect_id,
      engineering_offices.customer_id as engineering_office_id,
      date_intro::date as introduction_date,
      adresse_rue as street,
      adresse_numero as street_number,
      adresse_localite as city,
      adresse_code_postal as postal_code,
      COALESCE(mdo.prix, 0) + COALESCE(bureau.prix, 0) as mdo_price,
      'Belgique' as country
    FROM {{ source('gestion_gestion', 'travaux') }} AS travail
    LEFT JOIN {{ ref('dim_customers_gestion') }} AS customers ON 
      customers.customer_id = id_client
    LEFT JOIN {{ ref('dim_project_types_gestion') }} AS types ON 
      types.project_type_id = id_type
    LEFT JOIN {{ ref('dim_project_status_gestion') }} AS status ON 
      status.project_status_id = id_etat
    LEFT JOIN {{ ref("dim_customers_gestion") }} AS renderers ON 
      renderers.customer_id = id_rendeur
    LEFT JOIN {{ ref("dim_customers_gestion") }} AS architects ON 
      architects.customer_id = id_architecte
    LEFT JOIN {{ ref("dim_customers_gestion") }} AS engineering_offices ON 
      engineering_offices.customer_id = id_bureau_etude
    LEFT JOIN {{ ref('eph_project_execution_mdo_gestion') }} AS mdo ON 
      mdo.id_travail = travail.id_travail
    LEFT JOIN {{ ref('eph_project_execution_bureau_gestion') }} AS bureau ON
      bureau.id_travail = travail.id_travail
    
)

SELECT *
FROM fact_projects_gestion