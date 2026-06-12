{% macro BLS_getMasse(coef) %}
    0
{% endmacro %}

{% macro BLS_getSection() %}
    /*
    $m=$this->objet->metrique;
    $d=substr($m,1,strlen($m)-1);
    $s=3.14159265358*$d/10*$d/10/4;
    return($s);
    */

    (3.14159265358 * objet_diametre / 10 * objet_diametre / 10 / 4)
{% endmacro %}