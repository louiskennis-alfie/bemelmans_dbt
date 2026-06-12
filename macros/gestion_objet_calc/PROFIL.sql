{% macro PROFIL_getMasse(coef) %}
    /*
    $q = $this->quantite();
    $l = $this->objet->longueur;
    $s = $this->section();
    $d = $this->densite();
    $m = $q * $l/100 * $s/100 * $d * $coef;
    return($m);
    */

    quantite * objet_longueur / 100 * {{ PROFIL_getSection() }} / 100 * matiere_densite * {{ coef }}
{% endmacro %}

{% macro PROFIL_EXEC_getMasseUnitaire(coef) %}
    CASE 
        WHEN profil_id_profil IS NULL THEN 0
        WHEN profil_poids_commercial > 0 THEN objet_longueur / 1000 * profil_poids_commercial 
        ELSE objet_longueur / 100 * COALESCE(profil_a, 0) / 100 * COALESCE(matiere_densite, 0) * {{ coef }}
    END
{% endmacro %}

{% macro PROFIL_getSection() %}
    profil_a
{% endmacro %}