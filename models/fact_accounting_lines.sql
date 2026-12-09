{{
    config(
        materialized = 'incremental',
        unique_key = 'accounting_line_id',
        incremental_strategy = 'delete+insert'
    )
}}

WITH source_lines AS (
    SELECT
        lines.*,
        CONCAT('bob50_', TRIM(lines.hdbk), '_', lines.hyear, '_', lines.hmonth, '_', lines.hdocno) AS accounting_id,
        ROW_NUMBER() OVER (
            PARTITION BY TRIM(lines.hdbk), lines.hyear, lines.hmonth, lines.hdocno, lines.horderno
            ORDER BY lines.modifiedon DESC
        ) AS rn
    FROM {{ source('bob50', 'ac_ahisto') }} AS lines
    WHERE lines.hyear >= 2020
    {% if is_incremental() %}
        AND lines.modifiedon >= (SELECT MAX(updated_at) FROM {{ this }})
    {% endif %}
),

fact_accounting_lines AS (
    SELECT
        CONCAT(lines.accounting_id, '_', lines.horderno) AS accounting_line_id,
        headers.accounting_id AS accounting_id,
        lines.horderno AS line_number,
        lines.hrem AS description,
        lines.hid AS general_ledger_account,
        lines.hcussup AS customer_supplier,
        projects.project_id AS project_id,
        lines.hamount AS amount,
        lines.modifiedon AS updated_at          -- timestamp, plus de ::date
    FROM source_lines AS lines
    LEFT JOIN {{ ref('fact_accountings') }} AS headers
        ON lines.accounting_id = headers.accounting_id
    LEFT JOIN {{ ref('fact_projects') }} AS projects
        ON projects.reference = lines.cost_chantiers
    WHERE lines.rn = 1
)

SELECT * FROM fact_accounting_lines