{% macro TOLE_getMasse(coef) %}
    /*
    $q=$this->quantite();
    $lo=$this->objet->longueur;
    $la=$this->objet->largeur;
    $ep=$this->objet->epaisseur;
    $dens=$this->densite();
    $masse=$q*$lo/100*$la/100*$ep/100*$dens*$coef;
    return($masse);
    */
    quantite * objet_longueur / 100 * objet_largeur / 100 * objet_epaisseur / 100 * matiere_densite * {{ coef }}
{% endmacro %}

{% macro TOLE_EXEC_getMasseUnitaire(coef=1) %}
    CASE 
        WHEN COALESCE(objet_surface, 0) = 0 THEN
            (COALESCE(objet_longueur, 0) * COALESCE(objet_largeur, 0)) / 10000
            * COALESCE(objet_epaisseur, 0) / 100
            * COALESCE(matiere_densite, 0)
            * {{ coef }}
        ELSE
            COALESCE(objet_surface, 0) / 10000
            * COALESCE(objet_epaisseur, 0) / 100
            * COALESCE(matiere_densite, 0)
            * {{ coef }}
    END
{% endmacro %}

{% macro TOLE_getSection() %}
    0
{% endmacro %}

{% macro TOLE_getSurfaceProjeteeUnitaire() %}
    CASE 
        WHEN objet_surface = 0 THEN objet_longueur * objet_largeur / 1000000
        ELSE objet_surface / 1000000
    END
{% endmacro %}