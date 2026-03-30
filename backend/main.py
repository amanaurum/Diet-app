"""
Thali App — FastAPI backend
Run:  uvicorn main:app --reload --port 8000
"""

from contextlib import asynccontextmanager

from dotenv import load_dotenv
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

load_dotenv()

from routers import meals, plans, scan, users, water  # noqa: E402 (after load_dotenv)
from routers import coach, exercise, fasting, lab_reports, recipes, barcode, nudges  # noqa: E402
from routers import whatsapp, nlp, body_measurements  # noqa: E402
from routers import cgm  # noqa: E402  Phase 4
from routers import community, wearables, marketplace  # noqa: E402  Phase 5
from routers import body_scan, gym_scan  # noqa: E402  Phase 6
from routers import gamification  # noqa: E402  Gamification
from routers import social  # noqa: E402  Social


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Startup: nothing async needed yet (Supabase client is sync)
    yield
    # Shutdown


app = FastAPI(
    title="Thali API",
    description="AI-powered Indian diet tracking backend",
    version="1.0.0",
    lifespan=lifespan,
)

# ── CORS ──────────────────────────────────────────────────────────────────────
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],       # tighten in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Routers ───────────────────────────────────────────────────────────────────
app.include_router(users.router,  prefix="/users",  tags=["users"])
app.include_router(meals.router,  prefix="/meals",  tags=["meals"])
app.include_router(water.router,  prefix="/water",  tags=["water"])
app.include_router(scan.router,   prefix="/scan",   tags=["scan"])
app.include_router(plans.router,  prefix="/plans",  tags=["plans"])
app.include_router(coach.router,       prefix="/coach",       tags=["coach"])
app.include_router(exercise.router,    prefix="/exercise",    tags=["exercise"])
app.include_router(fasting.router,     prefix="/fasting",     tags=["fasting"])
app.include_router(lab_reports.router, prefix="/lab-reports", tags=["lab-reports"])
app.include_router(recipes.router,     prefix="/recipes",     tags=["recipes"])
app.include_router(barcode.router,     prefix="/barcode",     tags=["barcode"])
app.include_router(nudges.router,      prefix="/nudges",      tags=["nudges"])
app.include_router(whatsapp.router,    prefix="/whatsapp",    tags=["whatsapp"])
app.include_router(nlp.router,         prefix="/nlp",         tags=["nlp"])
app.include_router(body_measurements.router, prefix="/body-measurements", tags=["body-measurements"])

# ── Phase 4 ───────────────────────────────────────────────────────────────────
app.include_router(cgm.router,         prefix="/cgm",         tags=["cgm"])

# ── Phase 5 ───────────────────────────────────────────────────────────────────
app.include_router(community.router,   prefix="/community",   tags=["community"])
app.include_router(wearables.router,   prefix="/wearables",   tags=["wearables"])
app.include_router(marketplace.router, prefix="/marketplace", tags=["marketplace"])

# ── Phase 6 ───────────────────────────────────────────────────────────────────
app.include_router(body_scan.router, prefix="/body-scan", tags=["body-scan"])
app.include_router(gym_scan.router,  prefix="/gym-scan",  tags=["gym-scan"])

# ── Gamification ──────────────────────────────────────────────────────────────
app.include_router(gamification.router)
app.include_router(social.router)


@app.get("/health")
async def health_check():
    return {"status": "ok", "service": "thali-api"}
