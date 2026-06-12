    {{
    config(
        materialized = 'incremental',
        unique_key = 'accounting_id'
        )
    }}

    WITH fact_accountings AS (
        SELECT
            CONCAT('bob50_', TRIM(hdbk), '_', hyear, '_', hmonth, '_', hdocno) AS accounting_id,
            TRIM(hdbk) AS journal,
            hyear AS exercice,
            hmonth as period,
            hdocno AS number,
            TRIM(hdbtype) AS type, 
            MIN(hdocdate::date) AS date,
            MIN(hduedate::date) AS due_date,
            MAX(modifiedon::date) AS updated_at
        FROM {{ source('bob50', 'ac_ahisto') }}
        WHERE
            hyear >= 2020
        GROUP BY
            hdbk,
            hyear,
            hmonth,
            hdocno,
            hdbtype
    )

    SELECT *
    FROM fact_accountings

    {% if is_incremental() %}
        WHERE updated_at > (SELECT MAX(updated_at) FROM {{ this }})
    {% endif %}