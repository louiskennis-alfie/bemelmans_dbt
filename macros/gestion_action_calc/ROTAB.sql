{% macro ROTAB_getPointage() %}
    CASE
        WHEN action_action = 'AILE' THEN 0.3 * action_nbr_forage
        WHEN action_action = 'AME' THEN 0.6 * action_nbr_forage
        ELSE 0
    END
{% endmacro %}

{% macro ROTAB_getRotab() %}
    CASE
        WHEN {{ ROTAB_getRotab4() }} > 0 THEN
            COALESCE({{ ROTAB_getRotab1() }}, 0) +
            COALESCE({{ ROTAB_getRotab2() }}, 0) +
            COALESCE({{ ROTAB_getRotab3() }}, 0) +
            COALESCE({{ ROTAB_getRotab4() }}, 0)
        ELSE 0
    END
{% endmacro %}


{% macro ROTAB_getRotab1() %}
    (3 / NULLIF(quantite_objet, 0))
{% endmacro %}

{% macro ROTAB_getRotab2() %}
    (masse / NULLIF(quantite,0) / 1000 * 10)
{% endmacro %}

{% macro ROTAB_getRotab3() %}
    (0.5 * action_nbr_forage)
{% endmacro %}

{% macro ROTAB_getRotab4() %}
    ({{ ROTAB_getRotabV() }} * {{ ROTAB_getRotabEP() }} * action_nbr_forage)
{% endmacro %}

{% macro ROTAB_getRotabV() %}
    CASE 
        WHEN action_diametre_forage <= 14 THEN 0.05
        WHEN action_diametre_forage <= 18 THEN 0.07
        WHEN action_diametre_forage <= 22 THEN 0.1
        WHEN action_diametre_forage <= 26 THEN 0.15
        ELSE 0.2
    END
{% endmacro %}

{% macro ROTAB_getRotabEP() %}
    CASE 
        WHEN objet_type = 'PROFIL' THEN 
            CASE 
                WHEN action_action = 'AILE' THEN 
                    CASE 
                        WHEN profil_tf > 0 THEN profil_tf
                        WHEN profil_t > 0 THEN profil_t
                        ELSE 0
                    END
                WHEN action_action = 'AME' THEN 
                    CASE 
                        WHEN profil_tw > 0 THEN profil_tw
                        WHEN profil_t > 0 THEN profil_t
                        ELSE 0
                    END
                ELSE 0
            END
        WHEN objet_type = 'PLAT' THEN objet_epaisseur
        ELSE 0
    END
{% endmacro %}