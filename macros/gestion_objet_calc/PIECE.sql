{% macro PIECE_getMasse(coef) %}
    /*
    $id_piece = $this->objet->id_piece;
    $requete_piece = "SELECT * FROM pieces WHERE id_piece='$id_piece'";
    $result_piece = MYSQL_BIBLIO($requete_piece);
    if($piece = $result_piece->fetch_object())
    {
        $q = $this->quantite();
        $masse = $q * $piece->poids * $coef;
    }
    else
    {
        $masse = 0;
    }
    return($masse);
    */

    quantite * COALESCE(piece_poids, 0) * {{ coef }}
{% endmacro %}

{% macro PIECE_EXEC_getMasseUnitaire(coef) %}
    COALESCE(piece_poids, 0)
{% endmacro %}

{% macro PIECE_getSection() %}
    0
{% endmacro %}