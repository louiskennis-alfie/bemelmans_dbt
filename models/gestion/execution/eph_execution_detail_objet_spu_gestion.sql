{{
  config(
    materialized = 'ephemeral',
    )
}}

WITH base AS (
    SELECT 
        -- ID
        objet.id_objet AS id_objet,
        rubrique.id_rubrique AS id_rubrique,
        
        -- OBJET
        objet.type AS objet_type,
        objet.longueur AS objet_longueur,
        objet.largeur AS objet_largeur,
        objet.diametre AS objet_diametre,
        objet.epaisseur AS objet_epaisseur,
        objet.masse AS objet_masse,
        objet.surface AS objet_surface,
        objet.sap AS objet_sap,

        -- TOLE
        tole.nbr_ondes AS tole_nbr_ondes,
        tole.largeur_onde AS tole_largeur_onde

    FROM {{ source('gestion_execution', 'objets') }} AS objet
    LEFT JOIN {{ source('gestion_biblio', 'matieres') }} AS matiere
        ON objet.id_matiere = matiere.id_matiere
    LEFT JOIN {{ source('gestion_execution', 'rubriques') }} AS rubrique
        ON objet.id_rubrique = rubrique.id_rubrique
    LEFT JOIN {{ source('gestion_biblio', 'toles') }} AS tole
        ON objet.id_tole = tole.id_tole
    
),

eph_execution_detail_objet_surface_projetee_unitaire_gestion AS (
    SELECT 
        id_objet,
        id_rubrique,
        {{ EXEC_getSurfaceProjeteeUnitaire() }} AS surface_projetee_unitaire
    FROM base

)

SELECT 
    *
FROM eph_execution_detail_objet_surface_projetee_unitaire_gestion