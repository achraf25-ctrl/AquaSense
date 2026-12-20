import os
import ssl
import time
from collections import deque
from pathlib import Path

import groq
from dotenv import load_dotenv
from fastapi import FastAPI, Request, HTTPException
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from .schemas import RequestBody
from .system_prompt import PROMPT

load_dotenv(Path(__file__).parents[1] / ".env")
KEY = os.getenv("GROQ_API_KEY", "").strip()
MODEL = os.getenv("GROQ_MODEL") or "openai/gpt-oss-20b"
app = FastAPI(title="AquaBot")
hits = {}
LIMIT = 15


@app.middleware("http")
async def limit(request: Request, call_next):
    if request.url.path == "/api/chat" and request.method == "POST":
        now = time.monotonic()
        for ip in list(hits):
            if hits[ip][-1] <= now - 60:
                del hits[ip]
        queue = hits.setdefault(request.client.host, deque())
        while queue and queue[0] <= now - 60:
            queue.popleft()
        if len(queue) >= LIMIT:
            return JSONResponse({"detail": "Trop de demandes. Patientez une minute."}, 429)
        queue.append(now)
        if request.headers.get("transfer-encoding") or int(request.headers.get("content-length", 0)) > 200000:
            return JSONResponse({"detail": "Requête trop volumineuse."}, 413)
    return await call_next(request)


app.add_middleware(CORSMiddleware, allow_origins=os.getenv(
    "ALLOWED_ORIGINS", "http://localhost:5173,http://127.0.0.1:5173"
).split(","), allow_methods=["POST", "GET"], allow_headers=["Content-Type"])


@app.exception_handler(RequestValidationError)
async def invalid(request, exc):
    return JSONResponse({"detail": "Message, historique ou mesures invalides."}, 422)


@app.get("/health")
async def health():
    return {"status": "ok", "configured": bool(KEY)}


async def complete(body):
    ctx = body.context
    data = ctx.model_dump()
    if ctx.is_soil_dry:
        data["deficit_points"] = ctx.soil_threshold - ctx.soil_humidity
    import json
    messages = [{"role": "system", "content": PROMPT},
                *[turn.model_dump() for turn in body.history],
                {"role": "user", "content": json.dumps(
                    {"context": data, "message": body.message}, default=str, ensure_ascii=False)}]
    # Utiliser aussi les autorités de certification approuvées par Windows.
    transport = groq.DefaultAsyncHttpxClient(verify=ssl.create_default_context())
    async with groq.AsyncGroq(api_key=KEY, timeout=12, max_retries=1,
                             http_client=transport) as client:
        result = await client.chat.completions.create(
            model=MODEL, messages=messages, temperature=0.2, max_completion_tokens=1200)
        return result.choices[0].message.content.strip()


@app.post("/api/chat")
async def chat(body: RequestBody):
    if not KEY:
        raise HTTPException(503, "Clé Groq non configurée sur le serveur.")
    try:
        reply = await complete(body)
        if not reply:
            raise ValueError()
        return {"reply": reply, "model": MODEL, "success": True}
    except groq.AuthenticationError:
        raise HTTPException(502, "Clé Groq refusée.")
    except (groq.NotFoundError, groq.BadRequestError, groq.PermissionDeniedError):
        raise HTTPException(502, "Modèle indisponible ou requête refusée.")
    except groq.RateLimitError:
        raise HTTPException(429, "Limite Groq atteinte. Réessayez plus tard.")
    except (groq.APITimeoutError, TimeoutError):
        raise HTTPException(504, "Délai de réponse dépassé.")
    except Exception:
        raise HTTPException(502, "Service Groq indisponible.")
