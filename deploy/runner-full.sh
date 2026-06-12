#!/usr/bin/env bash
set -euo pipefail

# Lock anti-concurrence
if mkdir /tmp/dbt_run_lock 2>/dev/null; then
  trap 'rmdir /tmp/dbt_run_lock' EXIT
else
  echo "Un run dbt est déjà en cours — abandon."
  exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="${PROJECT_DIR:-/app}"
PROFILES_DIR="${DBT_PROFILES_DIR:-/app/profiles}"
DBT_TARGET="${DBT_TARGET:-prod}"

echo "Using PROJECT_DIR=$PROJECT_ROOT"
echo "Using PROFILES_DIR=$PROFILES_DIR"
echo "Using DBT_TARGET=$DBT_TARGET"

cd "$PROJECT_ROOT"

# Diagnostics
dbt debug --profiles-dir "$PROFILES_DIR" --project-dir "$PROJECT_ROOT"

# Dépendances + build
dbt deps  --profiles-dir "$PROFILES_DIR" --project-dir "$PROJECT_ROOT"
dbt build -f --profiles-dir "$PROFILES_DIR" --project-dir "$PROJECT_ROOT" --target "$DBT_TARGET"
