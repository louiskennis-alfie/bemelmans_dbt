{% macro CAILLEBOTIS_getMasse(coef) %}
    quantite * (
        {{ CAILLEBOTIS_getMasseCadre() }} + 
        {{ CAILLEBOTIS_getMassePorteurs() }} + 
        {{ CAILLEBOTIS_getMasseSecondaires() }}
    )
{% endmacro %}

{% macro CAILLEBOTIS_getSection() %}
    0
{% endmacro %}

{% macro CAILLEBOTIS_getMasseCadre() %}
    --$caillebotis->largeur_cadre/100 * $caillebotis->epaisseur_cadre/100 * 2 * ($this->objet->longueur/100 + $this->objet->largeur/100) * $this->densite();
    (caillebotis_largeur_cadre * caillebotis_epaisseur_cadre / 100 * 2 * (objet_longueur / 100 + objet_largeur / 100) * matiere_densite)
{% endmacro %}

{% macro CAILLEBOTIS_getMassePorteurs() %}
    --$nbr_porteurs * $caillebotis->largeur_porteur/100 * $caillebotis->epaisseur_porteur/100 * $this->objet->longueur/100 * $this->densite();
    ({{ CAILLEBOTIS_getNbrPorteurs() }} * caillebotis_largeur_porteur / 100 * caillebotis_epaisseur_porteur / 100 * objet_longueur / 100 * matiere_densite)
{% endmacro %}

{% macro CAILLEBOTIS_getMasseSecondaires() %}
    --$nbr_secondaires * $caillebotis->largeur_secondaire/100 * $caillebotis->epaisseur_secondaire/100 * $this->objet->largeur/100 * $this->densite();
    ({{ CAILLEBOTIS_getNbrSecondaires() }} * caillebotis_largeur_secondaire / 100 * caillebotis_epaisseur_secondaire / 100 * objet_largeur / 100 * matiere_densite)
{% endmacro %}

{% macro CAILLEBOTIS_getNbrPorteurs() %}
    CASE 
        WHEN FLOOR(objet_longueur / caillebotis_entraxe_porteur) - 1 < 0 THEN 0
        ELSE FLOOR(objet_longueur / caillebotis_entraxe_porteur) - 1
    END
{% endmacro %}

{% macro CAILLEBOTIS_getNbrSecondaires() %}
    CASE 
        WHEN FLOOR(objet_largeur / caillebotis_entraxe_secondaire) - 1 < 0 THEN 0
        ELSE FLOOR(objet_largeur / caillebotis_entraxe_secondaire) - 1
    END
{% endmacro %}