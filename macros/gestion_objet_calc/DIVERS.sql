{% macro DIVERS_getMasse(coef) %}
    /*
    $q=$this->quantite();
    $m=$this->objet->masse;
    return($q*$m*$coef);
    */
    quantite * objet_masse * {{ coef }}
{% endmacro %}

{% macro DIVERS_EXEC_getMasseUnitaire(coef) %}
    objet_masse * {{ coef }}
{% endmacro %}

{% macro DIVERS_getSection() %}
    0
{% endmacro %}