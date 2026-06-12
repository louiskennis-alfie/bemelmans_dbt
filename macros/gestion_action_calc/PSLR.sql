{% macro PSLR_getPointage() %}
    (objet_longueur / 1000 * action_temps_unitaire_pointage)
{% endmacro %}

{% macro PSLR_getSoudage() %}
    {{ PSLR_getSoudage_1() }} + 
    {{ PSLR_getSoudage_2() }} + 
    {{ PSLR_getSoudage_3() }}
{% endmacro %}

{% macro PSLR_getSoudage_1(args) %}
    10
{% endmacro %}

{% macro PSLR_getSoudage_2(args) %}
    CASE 
        WHEN CEIL(pow(action_apotheme, 2) / 36) = 1 THEN 5
        ELSE CEIL(pow(action_apotheme, 2) / 36) * 10
    END
{% endmacro %}

{% macro PSLR_getSoudage_3(args) %}
    CASE 
        WHEN action_pourcentage = 100 THEN objet_longueur/1000 * 2 * 3
        ELSE objet_longueur/1000 * 2 * action_pourcentage/100 * 4
    END
{% endmacro %}