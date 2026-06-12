{% macro PSA_getPointage() %}
    action_temps_unitaire
{% endmacro %}

{% macro PSA_getSoudage() %}
    {{ PSA_getMasseUnitaireFil() }} / (NULLIF({{ PSA_getDepotSoudure() }}, 0) / 60)
{% endmacro %}

{% macro PSA_getMasseUnitaireFil() %}
    CASE 
        WHEN objet_lien_type = 'PROFIL' THEN 
            CASE 
                WHEN profil_lien_id_famille IN (1,2,3,4,5,6,12,13,15,24) THEN 
                    ((pow(action_apotheme_aile/100, 2)) * (4 * profil_lien_b/100) + (pow(action_apotheme_ame/100, 2)) * (2 * profil_lien_h/100)) * 7.85
                WHEN profil_lien_id_famille IN (7,8,9,10,14,25,26) THEN 
                    ((pow(action_apotheme_aile/100, 2)) * (2 * profil_lien_b/100) + (pow(action_apotheme_ame/100, 2)) * (2 * profil_lien_h/100)) * 7.85
                WHEN profil_lien_id_famille IN (28) THEN 
                    ((pow(action_apotheme_aile/100, 2)) * (3.141592653 * profil_lien_d/100)) * 7.85
                ELSE 0
            END
        ELSE 0
    END
{% endmacro %}

{% macro PSA_getDepotSoudure() %}
    rubrique_depot_soudure
{% endmacro %}

