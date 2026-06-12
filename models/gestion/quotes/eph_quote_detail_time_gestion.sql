{{
  config(
    materialized = 'ephemeral',
    )
}}

WITH base AS (
    SELECT 
        -- ACTION
        action.id_action,
        action.type as action_type,
        action.id_objet as action_id_objet,
        action.nbr_forage as action_nbr_forage,
        action.angle_sciage as action_angle_sciage,
        action.diametre_forage as action_diametre_forage,
        action.profondeur_forage as action_profondeur_forage,
        action.longueur as action_longueur,
        action.quantite as action_quantite,
        action.temps_unitaire as action_temps_unitaire,
        action.temps_unitaire_pointage as action_temps_unitaire_pointage,
        action.action AS action_action,
        action.apotheme AS action_apotheme,
        action.longueur_soudure AS action_longueur_soudure,
        action.apotheme_aile AS action_apotheme_aile,
        action.apotheme_ame AS action_apotheme_ame,
        action.pourcentage AS action_pourcentage,
        action.id_metrique AS action_id_metrique,
        action.nbr_tiges AS action_nbr_tiges,
        
        -- OBJET
        objet.longueur as objet_longueur,
        objet.longueur2 as objet_longueur2,
        objet.type as objet_type,
        objet.largeur as objet_largeur,
        objet.proportionnel as objet_proportionnel,
        objet.quantite as objet_quantite,
        objet.epaisseur as objet_epaisseur,
        objet.diametre as objet_diametre,
        objet.masse as objet_masse,

        -- PROFIL
        profil.id_famille as profil_id_famille,
        profil.b AS profil_b,
        profil.h AS profil_h,
        profil.d AS profil_d,
        profil.tf AS profil_tf,
        profil.t AS profil_t,
        profil.tw AS profil_tw,
        profil."A" AS profil_a,
        
        -- RUBRIQUE
        rubrique.depot_soudure AS rubrique_depot_soudure,
        rubrique.quantite AS rubriques_quantite,
        rubrique.id_rubrique AS rubrique_id_rubrique,

        -- CAILLEBOTIS
        caillebotis.largeur_cadre AS caillebotis_largeur_cadre,
        caillebotis.epaisseur_cadre AS caillebotis_epaisseur_cadre,
        caillebotis.entraxe_porteur AS caillebotis_entraxe_porteur,
        caillebotis.largeur_porteur AS caillebotis_largeur_porteur,
        caillebotis.epaisseur_porteur AS caillebotis_epaisseur_porteur,
        caillebotis.entraxe_secondaire AS caillebotis_entraxe_secondaire,
        caillebotis.largeur_secondaire AS caillebotis_largeur_secondaire,
        caillebotis.epaisseur_secondaire AS caillebotis_epaisseur_secondaire,

        -- MATIERE
        matiere.densite AS matiere_densite,

        -- PIECE
        piece.poids AS piece_poids,

        -- OBJET LIEN
        objet_lien.type AS objet_lien_type,

        -- PROFIL LIEN
        profil_lien.id_famille AS profil_lien_id_famille,
        profil_lien.b AS profil_lien_b,
        profil_lien.h AS profil_lien_h,
        profil_lien.d AS profil_lien_d,

        -- CALCUL
        {{ getQuantiteObjet() }} as quantite_objet,
        {{ getQuantity() }} as quantite

    FROM {{ source('gestion_devis', 'actions_a') }} AS action
    LEFT JOIN {{ source('gestion_devis', 'objets') }} AS objet
        ON action.id_objet = objet.id_objet
    LEFT JOIN {{ source('gestion_devis', 'rubriques') }} AS rubrique
        ON objet.id_rubrique = rubrique.id_rubrique
    LEFT JOIN {{ source('gestion_biblio', 'profils') }} AS profil
        ON objet.id_profil = profil.id_profil
    LEFT JOIN {{ source('gestion_biblio', 'caillebotis') }} AS caillebotis
        ON objet.id_caillebotis = caillebotis.id_caillebotis
    LEFT JOIN {{ source('gestion_biblio', 'pieces') }} AS piece
        ON objet.id_piece = piece.id_piece
    LEFT JOIN {{ source('gestion_biblio', 'matieres') }} AS matiere
        ON objet.id_matiere = matiere.id_matiere
    LEFT JOIN {{ source ('gestion_devis', 'objets') }} AS objet_lien
        ON action.id_objet_lien = objet_lien.id_objet
    LEFT JOIN {{ source ('gestion_biblio', 'profils') }} AS profil_lien
        ON objet_lien.id_profil = profil_lien.id_profil
),

calc AS (
    SELECT 
        {{ getNbrBarre() }} as nbr_barre,
        {{ getMasse(1) }} as masse,
        {{ getSection() }} as section,
        *
    FROM base
),

fact_quote_detail_operation_actions_gestion AS (
    SELECT 
        rubrique_id_rubrique,
        quantite,
        quantite_objet,
        {{ getDebitage() }} AS debitage_time,
        {{ getPointage() }} AS pointage_time,
        {{ getSoudage() }} soudage_time,
        {{ getRotab() }} AS rotab_time,
        {{ getDivers() }} AS divers_time,
        {{ getAssembl() }} AS assembl_time

    FROM calc
)

SELECT
    rubrique_id_rubrique AS quote_detail_id,
    SUM(debitage_time + pointage_time + soudage_time + rotab_time + divers_time + assembl_time) AS unit_time,
    SUM((debitage_time + pointage_time + soudage_time + rotab_time + divers_time + assembl_time) * quantite_objet) AS total_time
FROM fact_quote_detail_operation_actions_gestion
GROUP BY rubrique_id_rubrique