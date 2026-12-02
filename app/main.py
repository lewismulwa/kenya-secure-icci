from datetime import datetime, timezone

from fastapi import FastAPI
from fastapi.responses import HTMLResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates
from fastapi import Request

app = FastAPI(
    title="KENYA SECURE ICCI",
    description="Integrated Command, Control and Intelligence System",
    version="1.0.0"
)

app.mount("/static", StaticFiles(directory="app/static"), name="static")
templates = Jinja2Templates(directory="app/templates")


@app.get("/", response_class=HTMLResponse)
async def dashboard(request: Request):
    return templates.TemplateResponse(
        request=request,
        name="index.html",
        context={"system_name": "KENYA SECURE ICCI"}
    )


@app.get("/api/health")
async def health():
    return {"status": "healthy"}


@app.get("/api/status")
async def system_status():
    return {
        "system": "KENYA SECURE ICCI",
        "status": "DEVELOPMENT",
        "server_time": datetime.now(timezone.utc).isoformat(),
        "modules": {
            "command_centre": "ONLINE",
            "personnel": "PENDING",
            "vehicles": "PENDING",
            "gps_tracking": "PENDING",
            "incidents": "PENDING"
        }
    }


@app.get("/api/database/status")
async def database_status():
    return {
        "status": "NOT_CONFIGURED",
        "message": "Database connection has not yet been configured."
    }
