# app.py
import os, subprocess
from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import PlainTextResponse

app = FastAPI()
EXPECTED = os.getenv("WEBHOOK_TOKEN", "")  # défini dans l'env/Dokploy
CMD = os.getenv("DBT_CMD", "bash runner.sh")
FULL_CMD = os.getenv("DBT_FULL_CMD", "bash runner-full.sh")

def run_cmd(cmd: str) -> tuple[int, str]:
    p = subprocess.Popen(cmd, shell=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    out, _ = p.communicate()
    return p.returncode, out

@app.post("/run", response_class=PlainTextResponse)
async def run(request: Request):
    # 1) token en query
    provided = request.query_params.get("token")

    # 2) fallback: header (utile si tu préfères ne pas mettre le token dans l'URL)
    if not provided:
        provided = request.headers.get("X-Webhook-Token")

    if not EXPECTED or provided != EXPECTED:
        raise HTTPException(status_code=401, detail="Invalid token")

    code, out = run_cmd(CMD)
    if code != 0:
        raise HTTPException(status_code=500, detail=out[-4000:])
    return out[-4000:]

@app.post("/full", response_class=PlainTextResponse)
async def run_full(request: Request):
    # 1) token en query
    provided = request.query_params.get("token")

    # 2) fallback: header (utile si tu préfères ne pas mettre le token dans l'URL)
    if not provided:
        provided = request.headers.get("X-Webhook-Token")

    if not EXPECTED or provided != EXPECTED:
        raise HTTPException(status_code=401, detail="Invalid token")

    code, out = run_cmd(FULL_CMD)
    if code != 0:
        raise HTTPException(status_code=500, detail=out[-4000:])
    return out[-4000:]
