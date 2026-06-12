-- Soudage Time
{% macro getSoudageTimePSA() %}
    {{ getMasseUnitaireFilPSA() }} / (NULLIF({{ getDepotSoudure() }}, 0) / 60)
{% endmacro %}

{% macro getSoudageTimePSR() %}
    CASE 
        WHEN objet_type = 'PLAT' THEN {{ getMasseUnitaireFilPSR() }} / (NULLIF({{ getDepotSoudure() }}, 0) / 60)
        WHEN objet_type = 'PROFIL' THEN 
            CASE 
                WHEN profil_id_famille IN (25,26) THEN {{ getMasseUnitaireFilPSR() }} / (NULLIF({{ getDepotSoudure() }}, 0) / 60)
                ELSE 0
            END
        WHEN objet_type = 'TOLE' THEN {{ getMasseUnitaireFilPSR() }} / (NULLIF({{ getDepotSoudure() }}, 0) / 60)
        ELSE 0
    END
{% endmacro %}

{% macro getSoudageTimePS() %}
    {{ getMasseUnitaireFilPS() }} / (NULLIF({{ getDepotSoudure() }}, 0) / 60)
{% endmacro %}

{% macro getSoudageTimePSLV2() %}
    {{ getMasseUnitaireFilPSLV2() }} / (NULLIF({{ getDepotSoudure() }}, 0) / 60)
{% endmacro %}

{% macro getSoudageTimePSLR() %}
    {{ getSoudageTimePSLRT1() }} + {{ getSoudageTimePSLRT2() }} + {{ getSoudageTimePSLRT3() }}
{% endmacro %}

{% macro getSoudageTimePSLRT1() %}
    10
{% endmacro %}

{% macro getSoudageTimePSLRT2() %}
    CASE 
        WHEN CEIL(pow(action_apotheme, 2) / 36) = 1 THEN 5
        ELSE CEIL(pow(action_apotheme, 2) / 36) * 10
    END
{% endmacro %}

{% macro getSoudageTimePSLRT3() %}
    CASE 
        WHEN action_pourcentage = 100 THEN objet_longueur/1000 * 2 * 3
        ELSE objet_longueur/1000 * 2 * action_pourcentage/100 * 4
    END
{% endmacro %}

-- Masse Unitaire Fil
{% macro getMasseUnitaireFilPSA() %}
    CASE 
        WHEN objet_type = 'PROFIL' THEN 
            CASE 
                WHEN profil_id_famille IN (1,2,3,4,5,6,12,13,15,24) THEN 
                    ((pow(action_apotheme_aile/100, 2)) * (4 * profil_b/100) + (pow(action_apotheme_ame/100, 2)) * (2 * profil_h/100)) * 7.85
                WHEN profil_id_famille IN (7,8,9,10,14,25,26) THEN 
                    ((pow(action_apotheme_aile/100, 2)) * (2 * profil_b/100) + (pow(action_apotheme_ame/100, 2)) * (2 * profil_h/100)) * 7.85
                WHEN profil_id_famille IN (28) THEN 
                    ((pow(action_apotheme_aile/100, 2)) * (3.141592653 * profil_d/100)) * 7.85
                ELSE 0
            END
        ELSE 0
    END
{% endmacro%}

{% macro getMasseUnitaireFilPSR() %}
    (pow(action_apotheme/100, 2)) * ({{ getLongueurUnitaireSoudurePSR() }} / 100) * 7.85
{% endmacro%}

{% macro getMasseUnitaireFilPS() %}
    (pow(action_apotheme/100, 2)) * (action_longueur_soudure / 100) * 7.85
{% endmacro%}

{% macro getMasseUnitaireFilPSLV2() %}
    (pow(action_apotheme/100, 2)) * ({{ getLongueurUnitaireSoudurePSLV2() }} / 100) * 7.85
{% endmacro%}

-- Autres
{% macro getLongueurUnitaireSoudurePSR() %}
    CASE 
        WHEN objet_type = 'PLAT' THEN objet_longueur * 2 + objet_largeur * 4
        WHEN objet_type = 'PROFIL' THEN 
            CASE 
                WHEN profil_id_famille IN (25,26) THEN objet_longueur * 2 + profil_b * 4
                ELSE 0
            END
        WHEN objet_type = 'TOLE' THEN objet_longueur * 2 + objet_largeur * 4
        ELSE 0
    END
{% endmacro %}

{% macro getLongueurUnitaireSoudurePSLV2() %}
    objet_longueur * 2 * action_pourcentage / 100
{% endmacro %}

{% macro getDepotSoudure() %}
    rubrique_depot_soudure
{% endmacro %}
