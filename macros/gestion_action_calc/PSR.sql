{% macro PSR_getPointage() %}
    CASE
        WHEN objet_type IN ('PLAT', 'TOLE') THEN action_temps_unitaire
        WHEN objet_type = 'PROFIL' AND profil_id_famille IN (25, 26) THEN action_temps_unitaire
        ELSE 0
    END
{% endmacro %}

{% macro PSR_getSoudage() %}
    CASE 
        WHEN objet_type = 'PLAT' THEN {{ PSR_getMasseUnitaireFil() }} / (NULLIF({{ PSR_getDepotSoudure() }}, 0) / 60)
        WHEN objet_type = 'PROFIL' THEN 
            CASE 
                WHEN profil_id_famille IN (25,26) THEN {{ PSR_getMasseUnitaireFil() }} / (NULLIF({{ PSR_getDepotSoudure() }}, 0) / 60)
                ELSE 0
            END
        WHEN objet_type = 'TOLE' THEN {{ PSR_getMasseUnitaireFil() }} / (NULLIF({{ PSR_getDepotSoudure() }}, 0) / 60)
        ELSE 0
    END
{% endmacro %}

{% macro PSR_getMasseUnitaireFil() %}
    (pow(action_apotheme/100, 2)) * ({{ PSR_getLongueurUnitaireSoudure() }} / 100) * 7.85
{% endmacro %}

{% macro PSR_getDepotSoudure() %}
    rubrique_depot_soudure
{% endmacro %}

{% macro PSR_getLongueurUnitaireSoudure() %}
    CASE 
        WHEN objet_type = 'PLAT' THEN objet_longueur * 2 + objet_largeur * 4
        WHEN objet_type = 'PROFIL' THEN 
            CASE 
                WHEN profil_id_famille IN (25,26) THEN objet_longueur * 2 + profil_b * 4
                ELSE 0
            END
        WHEN objet_type = 'TOLE' THEN objet_longueur * 2 + objet_largeur * 4
        ELSE 0
    END
{% endmacro %}