{% macro CHANFREIN_getPointage() %}
    (pow(action_apotheme, 2) / pow(5, 2) * action_longueur_soudure / 1000 * 5)
{% endmacro %}