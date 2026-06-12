{% macro PLAT_getMasse(coef) %}
    quantite * objet_longueur / 100 * {{ PLAT_getSection() }} / 100 * matiere_densite * {{ coef }}
{% endmacro %}

{% macro PLAT_getSection() %}
    (objet_largeur / 10 * objet_epaisseur / 10)
{% endmacro %}