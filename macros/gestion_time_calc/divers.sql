{% macro getDiversTimeGABARIT() %}
    {{ getDiversTimeGABARITTG() }} + action_nbr_tiges * {{ getDiversTimeGABARITTT() }}
{% endmacro %}

{% macro getDiversTimeGABARITTG() %}
    CASE 
        WHEN action_id_metrique = 7 THEN 12
        WHEN action_id_metrique = 8 THEN 14
        WHEN action_id_metrique = 9 THEN 16
        WHEN action_id_metrique = 10 THEN 18
        WHEN action_id_metrique = 13 THEN 19
        WHEN action_id_metrique = 11 THEN 20
        ELSE 0
    END
{% endmacro %}

{% macro getDiversTimeGABARITTT() %}
    CASE 
        WHEN action_id_metrique = 7 THEN 2.5
        WHEN action_id_metrique = 8 THEN 3
        WHEN action_id_metrique = 9 THEN 3.5
        WHEN action_id_metrique = 10 THEN 4
        WHEN action_id_metrique = 13 THEN 4.5
        WHEN action_id_metrique = 11 THEN 5
        ELSE 0
    END
{% endmacro %}

{% macro getDiversTimeCoupeCoin() %}
    CASE
        WHEN objet_epaisseur <= 15 THEN 0.5
        ELSE 1
    END
{% endmacro %}