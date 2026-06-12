
{% macro getDebitageTimeCoupePlasma() %}
    1 + action_longueur * 1/600
{% endmacro %}

{% macro getDebitageTimeFraisageTrou() %}
    action_quantite * 0.5
{% endmacro %}

{% macro getDebitageTimeSFR() %}
    (0.9 * (2 + 0.5 * action_nbr_forage) / NULLIF(quantite_objet,0)) +
    (0.9 * (1 / NULLIF(quantite_objet, 0) * (2.5 + 0.15 * section) * nbr_barre)) +
    (0.00007 * objet_longueur * sqrt(section))
{% endmacro %}

{% macro getDebitageTimeSFM(temps_sciage, action_nbr_forage, temps_forage) %}
    {{ temps_sciage }} + {{ action_nbr_forage }} * {{ temps_forage }}
{% endmacro %}