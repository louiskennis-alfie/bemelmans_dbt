{% macro ROND_getMasse(coef) %}
    quantite * objet_longueur / 100 * {{ ROND_getSection() }} / 100 * matiere_densite * {{ coef }}
{% endmacro %}

{% macro ROND_getSection() %}
    (3.14159265358 * objet_diametre / 10 * objet_diametre / 10 / 4)
{% endmacro %}