{% macro PS_getPointage() %}
    action_temps_unitaire
{% endmacro %}

{% macro PS_getSoudage() %}
    {{ PS_getMasseUnitaireFil() }} / (NULLIF({{ PS_getDepotSoudure() }}, 0) / 60)
{% endmacro %}

{% macro PS_getMasseUnitaireFil() %}
    (pow(action_apotheme/100, 2)) * (action_longueur_soudure / 100) * 7.85
{% endmacro %}

{% macro PS_getDepotSoudure() %}
    rubrique_depot_soudure
{% endmacro %}
