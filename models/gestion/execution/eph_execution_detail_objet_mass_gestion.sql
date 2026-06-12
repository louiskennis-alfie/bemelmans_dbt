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

        -- MATIERE
        matiere.densite AS matiere_densite,

        -- TOLE 
        tole.masse AS tole_masse,
        tole.nbr_ondes AS tole_nbr_ondes,
        tole.largeur_onde AS tole_largeur_onde,

        -- PIECE
        piece.poids AS piece_poids,

        -- PROFIL 
        profil.poids_commercial as profil_poids_commercial,
        profil.id_profil as profil_id_profil,
        profil."A" as profil_a

    FROM {{ source('gestion_execution', 'objets') }} AS objet
    LEFT JOIN {{ source('gestion_biblio', 'matieres') }} AS matiere
        ON objet.id_matiere = matiere.id_matiere
    LEFT JOIN {{ source('gestion_execution', 'rubriques') }} AS rubrique
        ON objet.id_rubrique = rubrique.id_rubrique
    LEFT JOIN {{ source('gestion_biblio', 'profils') }} AS profil
        ON objet.id_profil = profil.id_profil
    LEFT JOIN {{ source('gestion_biblio', 'toles') }} AS tole
        ON objet.id_tole = tole.id_tole
    LEFT JOIN {{ source('gestion_biblio', 'pieces') }} AS piece
        ON objet.id_piece = piece.id_piece
    
),

eph_execution_detail_objet_mass_gestion AS (
    SELECT 
        id_objet,
        id_rubrique,
        {{ EXEC_getMasseUnitaire(1) }} AS weight,
        {{ EXEC_getMasseUnitaire(1.02) }} AS coef_weight
    FROM base

)

SELECT 
    *
FROM eph_execution_detail_objet_mass_gestion