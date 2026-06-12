{% macro CoupeCoin_getDivers() %}
    CASE
        WHEN objet_epaisseur <= 15 THEN 0.5
        ELSE 1
    END
{% endmacro %}