{% macro SFM_getDebitage() %}
    {{ SFM_getTempsSciage() }} + action_nbr_forage * {{ SFM_getTempsForage() }}
{% endmacro %}

{% macro SFM_getTempsSciage() %}
    CASE
        WHEN quantite_objet = 0 THEN 0
        WHEN NULLIF(Sin(action_angle_sciage / 180 * 3.14159265358), 0) IS NULL THEN 0
        ELSE
            (0.837 * (2 / NULLIF(quantite_objet, 0))) +
            (0.837 * ((2.5 + 0.15 * {{ getSection() }}) * nbr_barre / NULLIF(quantite_objet, 0))) +
            (0.837 * LN(1 + {{ getSection() }} / NULLIF(Sin(action_angle_sciage / 180 * 3.14159265358), 0))) +
            (0.837 * 0.1) +
            (0.837 * LN(1 + {{ getSection() }} / 30)) +
            (0.837 * 0.0000785 * objet_longueur * sqrt({{ getSection() }}))
    END
{% endmacro %}

{% macro SFM_getTempsForage() %}
    CASE 
        WHEN action_nbr_forage <= 0 THEN 0
        WHEN quantite_objet = 0 THEN 0
        ELSE
            (1.2 * 4 / NULLIF(quantite_objet * action_nbr_forage, 0)) + 
            (1.2 / NULLIF(quantite_objet, 0)) + 
            (1.2 * 0.5 / NULLIF(action_nbr_forage, 0)) + 
            (1.2 * 0.00000175 * {{ getSection() }} * 100 * objet_longueur / NULLIF(action_nbr_forage, 0)) + 
            (1.2 * (3.14159265358 * action_diametre_forage / 5000 * (4 * action_profondeur_forage / 3 + 6.6667 + 0.26667 * action_diametre_forage)) * 1.5) + 
            (1.2 * 0.15)
    END
{% endmacro %}