#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${PROJECT_DIR:-/app}"
PROFILES_DIR="${DBT_PROFILES_DIR:-/app/profiles}"
DBT_TARGET="${DBT_TARGET:-prod}"
DBT_THREADS="${DBT_THREADS:-4}"
DBT_SSLMODE="${DBT_SSLMODE:-prefer}"
DBT_TYPE="${DBT_TYPE:-postgres}"  # postgres/redshift/bigquery/etc.
FORCE_REWRITE_PROFILES="${FORCE_REWRITE_PROFILES:-0}"

# Détecte le nom du profil depuis dbt_project.yml si DBT_PROFILE_NAME non défini
if [ -z "${DBT_PROFILE_NAME:-}" ]; then
  if [ -f "$PROJECT_DIR/dbt_project.yml" ]; then
    DBT_PROFILE_NAME="$(
      sed -n 's/^[[:space:]]*profile:[[:space:]]*[\"'\'']\{0,1\}\(.*\)[\"'\'']\{0,1\}.*/\1/p' \
      "$PROJECT_DIR/dbt_project.yml" | head -n1 | tr -d '[:space:]'
    )"
  fi
fi

if [ -z "${DBT_PROFILE_NAME:-}" ]; then
  echo "ERREUR: impossible de déterminer le profil (dbt_project.yml: profile: ...) et DBT_PROFILE_NAME n'est pas défini."
  exit 1
fi

mkdir -p "$PROFILES_DIR"

# (Re)génération du profiles.yml si absent ou si forcée
if [ ! -f "$PROFILES_DIR/profiles.yml" ] || [ "$FORCE_REWRITE_PROFILES" = "1" ]; then
  : "${DBT_HOST:?DBT_HOST manquant}"
  : "${DBT_PORT:?DBT_PORT manquant}"
  : "${DBT_USER:?DBT_USER manquant}"
  : "${DBT_PASSWORD:?DBT_PASSWORD manquant}"
  : "${DBT_DBNAME:?DBT_DBNAME manquant}"
  : "${DBT_SCHEMA:?DBT_SCHEMA manquant}"

  cat > "$PROFILES_DIR/profiles.yml" <<EOF
$DBT_PROFILE_NAME:
  target: $DBT_TARGET
  outputs:
    $DBT_TARGET:
      type: $DBT_TYPE
      host: $DBT_HOST
      port: $DBT_PORT
      user: $DBT_USER
      password: $DBT_PASSWORD
      dbname: $DBT_DBNAME
      schema: $DBT_SCHEMA
      threads: $DBT_THREADS
      sslmode: $DBT_SSLMODE
EOF
  echo "profiles.yml généré → $PROFILES_DIR/profiles.yml (profil: $DBT_PROFILE_NAME)"
else
  echo "profiles.yml déjà présent. Utilisation de $PROFILES_DIR/profiles.yml (profil: $DBT_PROFILE_NAME)"
fi

exec "$@"
