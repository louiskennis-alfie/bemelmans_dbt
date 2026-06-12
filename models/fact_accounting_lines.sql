{{
    config(
        materialized = 'incremental',
        unique_key = 'accounting_line_id'
    )
}}

WITH fact_accounting_lines AS (
    SELECT
        CONCAT(headers.accounting_id, '_', lines.horderno) AS accounting_line_id,
        headers.accounting_id AS accounting_id,
        horderno AS line_number,
        hrem as description,
        hid as general_ledger_account,
        hcussup as customer_supplier,
        projects.project_id AS project_id,
        hamount as amount,
        lines.modifiedon::date AS updated_at
    FROM {{ source('bob50', 'ac_ahisto') }} AS lines
    LEFT JOIN {{ ref('fact_accountings') }} AS headers ON 
        CONCAT('bob50_', TRIM(lines.hdbk), '_', lines.hyear, '_', lines.hmonth, '_', lines.hdocno) = headers.accounting_id
    LEFT JOIN {{ ref('fact_projects') }} as projects ON 
        projects.reference = cost_chantiers
    WHERE
        lines.hyear >= 2020
)

SELECT *
FROM fact_accounting_lines

{% if is_incremental() %}
    WHERE updated_at > (SELECT MAX(updated_at) FROM {{ this }})
{% endif %}