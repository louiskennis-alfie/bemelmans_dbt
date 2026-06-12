FROM python:3.11-slim

# --- ENV de base ---
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

# --- OS deps (dbt + postgres + uvicorn propres) ---
RUN apt-get update && apt-get install -y --no-install-recommends \
    git ca-certificates curl tini build-essential libpq-dev \
  && rm -rf /var/lib/apt/lists/*

# --- User non-root ---
ARG APP_USER=app
RUN useradd -m -u 10001 -s /bin/bash "$APP_USER"

# --- Répertoire applicatif ---
WORKDIR /app

# --- Dépendances Python ---
# Astuce layer-cache : copie requirements en premier
COPY deploy/requirements.txt /tmp/requirements.txt
RUN pip install --no-cache-dir -r /tmp/requirements.txt \
  && rm -f /tmp/requirements.txt

# --- Code appli + scripts ---
# On copie TOUT le repo (dbt_project.yml, models/, deploy/, etc.)
COPY . /app

# Scripts : on les installe en dehors de /app pour éviter d’être masqués par d’éventuels mounts
COPY deploy/entrypoint.sh /usr/local/bin/dbt-entrypoint
COPY deploy/runner.sh    /usr/local/bin/dbt-runner
COPY deploy/runner-full.sh /usr/local/bin/dbt-runner-full
RUN chmod +x /usr/local/bin/dbt-entrypoint /usr/local/bin/dbt-runner /usr/local/bin/dbt-runner-full

# --- ENV appli ---
ENV PYTHONPATH=/app/deploy \
    DBT_CMD="bash /usr/local/bin/dbt-runner" \
    DBT_FULL_CMD="bash /usr/local/bin/dbt-runner-full"

# --- Santé (optionnel : ajoute /health à FastAPI) ---
HEALTHCHECK --interval=30s --timeout=5s --retries=5 \
  CMD curl -fsS http://127.0.0.1:8080/health || exit 1

# --- Droits ---
RUN chown -R $APP_USER:$APP_USER /app
USER $APP_USER

# --- PID 1 propre + lancement API ---
ENTRYPOINT ["/usr/bin/tini","--","/usr/local/bin/dbt-entrypoint"]
CMD ["python","-m","uvicorn","--app-dir","/app/deploy","app:app","--host","0.0.0.0","--port","8080"]
