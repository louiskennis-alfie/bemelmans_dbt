{% macro TCI_getMasse(coef) %}
    quantite * objet_longueur / 100 * {{ TCI_getSection() }} / 100 * matiere_densite * {{ coef }}
{% endmacro %}

{% macro TCI_getSection() %}
    -- $s=3.14159265358*$e/10*($d/10-$e/10);
    (3.14159265358 * objet_epaisseur / 10 * (objet_diametre / 10 - objet_epaisseur / 10))
{% endmacro %}