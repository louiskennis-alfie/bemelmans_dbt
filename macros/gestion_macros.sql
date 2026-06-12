{% macro getQuantiteObjet() %}
    CASE
        WHEN action.proportionnel = 'N' THEN 1
        WHEN action.proportionnel = 'R' THEN COALESCE(rubrique.quantite, 0)
        ELSE 
            CASE 
                WHEN objet.proportionnel = 'N' THEN COALESCE(objet.quantite, 0)
                ELSE COALESCE(objet.quantite, 0) * COALESCE(rubrique.quantite, 0)
            END 
    END
{% endmacro %}

{% macro getNbrBarre() %}
CASE
    WHEN objet_longueur > 6000 THEN quantite_objet
    WHEN objet_longueur = 0 THEN 0
    ELSE CEIL((quantite_objet::numeric) / NULLIF(FLOOR(6000::numeric / NULLIF(objet_longueur::numeric, 0)), 0))
END
{% endmacro %}

{% macro getQuantity() %}
    CASE 
        WHEN objet.proportionnel = 'N' THEN objet.quantite
        ELSE rubrique.quantite * objet.quantite
    END
{% endmacro %}

{% macro getMasse(coef) %}
    CASE 
        WHEN objet_type = 'BLS' THEN {{ BLS_getMasse(coef) }}
        WHEN objet_type = 'CAILLEBOTIS' THEN {{ CAILLEBOTIS_getMasse(coef) }}
        WHEN objet_type = 'CARRE' THEN {{ CARRE_getMasse(coef) }}
        WHEN objet_type = 'DISQUE' THEN {{ DISQUE_getMasse(coef) }}
        WHEN objet_type = 'DIVERS' THEN {{ DIVERS_getMasse(coef) }}
        WHEN objet_type = 'PIECE' THEN {{ PIECE_getMasse(coef) }}
        WHEN objet_type = 'PLAT' THEN {{ PLAT_getMasse(coef) }}
        WHEN objet_type = 'PROFIL' THEN {{ PROFIL_getMasse(coef) }}
        WHEN objet_type = 'ROND' THEN {{ ROND_getMasse(coef) }}
        WHEN objet_type = 'TCI' THEN {{ TCI_getMasse(coef) }}
        WHEN objet_type = 'TOLE' THEN {{ TOLE_getMasse(coef) }}
        WHEN objet_type = 'TRAPEZE' THEN {{ TRAPEZE_getMasse(coef) }}
        ELSE 0
    END
{% endmacro %}

{% macro getSection() %}
    CASE 
        WHEN objet_type = 'BLS' THEN {{ BLS_getSection() }}
        WHEN objet_type = 'CAILLEBOTIS' THEN {{ CAILLEBOTIS_getSection() }}
        WHEN objet_type = 'CARRE' THEN {{ CARRE_getSection() }}
        WHEN objet_type = 'DISQUE' THEN {{ DISQUE_getSection() }}
        WHEN objet_type = 'DIVERS' THEN {{ DIVERS_getSection() }}
        WHEN objet_type = 'PIECE' THEN {{ PIECE_getSection() }}
        WHEN objet_type = 'PLAT' THEN {{ PLAT_getSection() }}
        WHEN objet_type = 'PROFIL' THEN {{ PROFIL_getSection() }}
        WHEN objet_type = 'ROND' THEN {{ ROND_getSection() }}
        WHEN objet_type = 'TCI' THEN {{ TCI_getSection() }}
        WHEN objet_type = 'TOLE' THEN {{ TOLE_getSection() }}
        WHEN objet_type = 'TRAPEZE' THEN {{ TRAPEZE_getSection() }}
        ELSE 0
    END
{% endmacro %}

{% macro getDebitage() %}
    CASE
        WHEN action_type = 'SFR' THEN {{ SFR_getDebitage() }}
        WHEN action_type = 'SFM' THEN {{ SFM_getDebitage() }}
        WHEN action_type = 'COUPE PLASMA' THEN {{ CoupePlasma_getDebitage() }}
        WHEN action_type = 'FRAISAGE TROU' THEN {{ FraisageTrou_getDebitage() }}
        ELSE 0
    END 
{% endmacro %}

{% macro getPointage() %}
    CASE
        WHEN action_type = 'PS' THEN {{ PS_getPointage() }}
        WHEN action_type = 'PSA' THEN {{ PSA_getPointage() }}
        WHEN action_type = 'PSL V2' THEN {{ PSLV2_getPointage() }}
        WHEN action_type = 'PSLR' THEN {{ PSLR_getPointage() }}
        WHEN action_type = 'PSR' THEN {{ PSR_getPointage() }}
        WHEN action_type = 'ROTAB' THEN {{ ROTAB_getPointage() }}
        WHEN action_type = 'COUPE PLASMA' THEN {{ CoupePlasma_getPointage() }}
        WHEN action_type = 'GRUGEAGE' THEN {{ GRUGEAGE_getPointage() }}
        WHEN action_type = 'ASSEMBL' THEN {{ ASSEMBL_getPointage() }}
        WHEN action_type = 'CHANFREIN' THEN {{ CHANFREIN_getPointage() }}
        ELSE 0
    END
{% endmacro %}

{% macro getSoudage() %}
    CASE
        WHEN action_type = 'PSA' THEN {{ PSA_getSoudage() }}
        WHEN action_type = 'PSR' THEN {{ PSR_getSoudage() }}
        WHEN action_type = 'PS' THEN {{ PS_getSoudage() }}
        WHEN action_type = 'PSL V2' THEN {{ PSLV2_getSoudage() }}
        WHEN action_type = 'PSLR' THEN {{ PSLR_getSoudage() }}
        ELSE 0
    END
{% endmacro %}

{% macro getRotab() %}
    CASE 
        WHEN action_type = 'ROTAB' THEN {{ ROTAB_getRotab() }}
        ELSE 0
    END
{% endmacro %}

{% macro getDivers() %}
    CASE 
        WHEN action_type = 'GABARIT' THEN {{ GABARIT_getDivers() }}
        WHEN action_type = 'COUPE COIN' THEN {{ CoupeCoin_getDivers() }}
        ELSE action_quantite * action_temps_unitaire
    END
{% endmacro %}

{% macro getAssembl() %}
    CASE 
        WHEN action_type = 'ASSEMBL' THEN {{ ASSEMBL_getAssembl() }}
        ELSE 0
    END
{% endmacro %}

{% macro getSurface() %}
    CASE 
        WHEN objet_type = 'CAILLEBOTIS' THEN {{ CAILLEBOTIS_getSurface() }}
        WHEN objet_type = 'TOLE' THEN {{ TOLE_getSurface() }}
        ELSE 0
    END
{% endmacro %}

{% macro EXEC_getSurfaceProjeteeUnitaire() %}
    CASE 
        WHEN objet_type = 'TOLE' THEN {{ TOLE_getSurfaceProjeteeUnitaire() }}
        WHEN objet_type = 'TOLE PROFIL' THEN {{ TOLE_PROFIL_getSurfaceProjeteeUnitaire() }}
        WHEN objet_type = 'DIVERS' THEN objet_sap
        WHEN objet_type = 'CAILLEBOTIS' THEN 5
        ELSE 0
    END
{% endmacro %}

{% macro EXEC_getMasseUnitaire(coef) %}
    CASE 
        WHEN objet_type = 'DISQUE' THEN {{ DISQUE_EXEC_getMasseUnitaire(coef) }}
        WHEN objet_type = 'TOLE' THEN {{ TOLE_EXEC_getMasseUnitaire(coef) }}
        WHEN objet_type = 'TOLE PROFIL' THEN {{ TOLE_PROFIL_EXEC_getMasseUnitaire(coef) }}
        WHEN objet_type = 'PROFIL' THEN {{ PROFIL_EXEC_getMasseUnitaire(coef) }}
        WHEN objet_type = 'PIECE' THEN {{ PIECE_EXEC_getMasseUnitaire(coef) }}
        WHEN objet_type = 'DIVERS' THEN {{ DIVERS_EXEC_getMasseUnitaire(coef) }}
        ELSE 0
    END
{% endmacro %}
