{% macro CARRE_getMasse(coef) %}
    quantite * objet_longueur / 100 * {{ CARRE_getSection() }} / 100 * matiere_densite * {{ coef }}
{% endmacro %}

{% macro CARRE_getSection() %}
    (objet_largeur / 10 * objet_largeur / 10)
{% endmacro %}