{% macro SFR_getDebitage() %}
    (0.9 * (2 + 0.5 * action_nbr_forage) / NULLIF(quantite_objet,0)) +
    (0.9 * (1 / NULLIF(quantite_objet, 0) * (2.5 + 0.15 * {{ getSection() }}) * nbr_barre)) +
    (0.00007 * objet_longueur * sqrt({{ getSection() }}))
{% endmacro %}