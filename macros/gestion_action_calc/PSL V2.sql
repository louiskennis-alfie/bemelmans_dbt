{% macro PSLV2_getPointage() %}
    (objet_longueur / 1000 * action_temps_unitaire_pointage)
{% endmacro %}

{% macro PSLV2_getSoudage() %}
    {{ PSLV2_getMasseUnitaireFil() }} / (NULLIF({{ PSLV2_getDepotSoudure() }}, 0) / 60)
{% endmacro %}

{% macro PSLV2_getMasseUnitaireFil() %}
    (pow(action_apotheme/100, 2)) * ({{ PSLV2_getLongueurUnitaireSoudure() }} / 100) * 7.85
{% endmacro %}

{% macro PSLV2_getDepotSoudure() %}
    rubrique_depot_soudure
{% endmacro %}

{% macro PSLV2_getLongueurUnitaireSoudure() %}
    objet_longueur * 2 * action_pourcentage / 100
{% endmacro %}