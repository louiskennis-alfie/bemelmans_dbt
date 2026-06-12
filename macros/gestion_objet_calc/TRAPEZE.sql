{% macro TRAPEZE_getMasse(coef) %}
    /*
    $q=$this->quantite();
    $lo1=$this->objet->longueur;
    $lo2=$this->objet->longueur2;
    $la=$this->objet->largeur;
    $ep=$this->objet->epaisseur;
    $dens=$this->densite();
    $masse=$q*(($lo1+$lo2)/2)/100*$la/100*$ep/100*$dens*$coef;
    return($masse);
    */

    quantite * ((objet_longueur + objet_longueur2) / 2) / 100 * objet_largeur / 100 * objet_epaisseur / 100 * matiere_densite * {{ coef }}
{% endmacro %}

{% macro TRAPEZE_getSection() %}
    0
{% endmacro %}