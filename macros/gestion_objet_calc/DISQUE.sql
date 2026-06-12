{% macro DISQUE_getMasse(coef) %}
    quantite * 3.14159265358 * objet_diametre / 100 * objet_diametre / 100 / 4 * objet_epaisseur / 100 * matiere_densite * {{ coef }}
{% endmacro %}

{% macro DISQUE_EXEC_getMasseUnitaire(coef) %}
    3.14159265358 * objet_diametre / 100 * objet_diametre / 100 / 4 * objet_epaisseur / 100 * matiere_densite * {{ coef }}
{% endmacro %}

{% macro DISQUE_getSection() %}
    0
{% endmacro %}