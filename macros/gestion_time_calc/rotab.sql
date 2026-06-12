{% macro getRotabTimeROTAB() %}
    CASE
        WHEN {{ getRotabTimeROTABT4() }} > 0 THEN
            COALESCE({{ getRotabTimeROTABT1() }}, 0) +
            COALESCE({{ getRotabTimeROTABT2() }}, 0) +
            COALESCE({{ getRotabTimeROTABT3() }}, 0) +
            COALESCE({{ getRotabTimeROTABT4() }}, 0)
        ELSE 0
    END
{% endmacro %}

{% macro getRotabTimeROTABT1() %}
    3 / NULLIF(quantite_objet, 0)
{% endmacro %}

{% macro getRotabTimeROTABT2() %}
    0
{% endmacro %}

{% macro getRotabTimeROTABT3() %}
    0.5 * action_nbr_forage
{% endmacro %}

{% macro getRotabTimeROTABT4() %}
    {{ getRotabTimeROTABV() }} * {{ getRotabTimeROTAEP() }} * action_nbr_forage
{% endmacro %}

{% macro getRotabTimeROTABV() %}
    CASE 
        WHEN action_diametre_forage <= 14 THEN 0.05
        WHEN action_diametre_forage <= 18 THEN 0.07
        WHEN action_diametre_forage <= 22 THEN 0.1
        WHEN action_diametre_forage <= 26 THEN 0.15
        ELSE 0.2
    END
{% endmacro %}

{% macro getRotabTimeROTAEP() %}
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