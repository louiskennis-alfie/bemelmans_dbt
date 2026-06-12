{% macro getPointageTimePSR() %}
CASE
    WHEN objet_type IN ('PLAT', 'TOLE') THEN action_temps_unitaire
    WHEN objet_type = 'PROFIL' AND profil_id_famille IN (25, 26) THEN action_temps_unitaire
    ELSE 0
END
{% endmacro %}

{% macro getPointageTimeROTAB() %}
CASE
    WHEN action_action = 'AILE' THEN 0.3 * action_nbr_forage
    WHEN action_action = 'AME' THEN 0.6 * action_nbr_forage
    ELSE 0
END
{% endmacro %}