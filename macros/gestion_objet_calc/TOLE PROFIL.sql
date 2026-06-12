{% macro TOLE_PROFIL_getSurfaceProjeteeUnitaire() %}
    COALESCE(tole_nbr_ondes * tole_largeur_onde / 1000 * objet_longueur / 1000, 0)
{% endmacro %}

{% macro TOLE_PROFIL_EXEC_getMasseUnitaire(coef) %}
    (tole_masse / (tole_nbr_ondes * tole_largeur_onde / 1000)) * objet_longueur / 1000
{% endmacro %}