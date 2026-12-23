import os
from datetime import datetime, timezone

import psycopg

from fastapi import FastAPI, Request
from fastapi.responses import HTMLResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates


# ==========================================
# KENYA SECURE - ICCI
# Integrated Command, Control and Intelligence
# ==========================================

app = FastAPI(
    title="KENYA SECURE ICCI",
    description="Integrated Command, Control and Intelligence System",
    version="1.1.0"
)

# Static files and templates
app.mount(
    "/static",
    StaticFiles(directory="app/static"),
    name="static"
)

templates = Jinja2Templates(directory="app/templates")


# ==========================================
# DATABASE CONNECTION
# ==========================================

def get_database_connection():
    database_url = os.environ.get("DATABASE_URL")

    if not database_url:
        raise RuntimeError("DATABASE_URL is not configured")

    return psycopg.connect(
        database_url,
        sslmode="require",
        connect_timeout=10
    )


def get_database_status():
    try:
        with get_database_connection() as conn:

            postgis = conn.execute(
                "SELECT PostGIS_Version()"
            ).fetchone()[0]

            tables = conn.execute("""
                SELECT COUNT(*)
                FROM information_schema.tables
                WHERE table_schema = 'public'
                AND table_type = 'BASE TABLE'
            """).fetchone()[0]

            return {
                "status": "ONLINE",
                "postgis": postgis,
                "tables": tables
            }

    except Exception as error:
        return {
            "status": "OFFLINE",
            "message": str(error)
        }


# ==========================================
# MAIN DASHBOARD
# ==========================================

@app.get("/", response_class=HTMLResponse)
async def dashboard(request: Request):

    return templates.TemplateResponse(
        request=request,
        name="index.html",
        context={
            "system_name": "KENYA SECURE ICCI"
        }
    )


# ==========================================
# HEALTH CHECK
# ==========================================

@app.get("/api/health")
async def health():

    return {
        "status": "healthy",
        "system": "KENYA SECURE ICCI",
        "version": app.version
    }


# ==========================================
# SYSTEM STATUS
# ==========================================

@app.get("/api/status")
async def system_status():

    database = get_database_status()

    return {
        "system": "KENYA SECURE ICCI",
        "version": app.version,
        "status": "OPERATIONAL" if database["status"] == "ONLINE"
                  else "DEGRADED",

        "server_time": datetime.now(
            timezone.utc
        ).isoformat(),

        "database": database,

        "modules": {
            "command_centre": "ONLINE",
            "personnel": "READY",
            "vehicles": "READY",
            "gps_tracking": "AWAITING_CONFIGURATION",
            "incidents": "READY"
        }
    }


# ==========================================
# DATABASE STATUS
# ==========================================

@app.get("/api/database/status")
async def database_status():

    return get_database_status()


# ==========================================
# PERSONNEL MODULE
# ==========================================

@app.get("/api/personnel")
async def personnel():

    try:
        with get_database_connection() as conn:

            rows = conn.execute("""
                SELECT
                    id,
                    personnel_number,
                    full_name,
                    department,
                    phone,
                    status,
                    created_at
                FROM personnel
                ORDER BY created_at DESC
                LIMIT 100
            """).fetchall()

            return {
                "status": "ONLINE",
                "total": len(rows),
                "personnel": [
                    {
                        "id": str(row[0]),
                        "personnel_number": row[1],
                        "full_name": row[2],
                        "department": row[3],
                        "phone": row[4],
                        "status": row[5],
                        "created_at": row[6].isoformat()
                    }
                    for row in rows
                ]
            }

    except Exception as error:

        return {
            "status": "ERROR",
            "message": str(error)
        }


# ==========================================
# VEHICLES MODULE
# ==========================================

@app.get("/api/vehicles")
async def vehicles():

    try:
        with get_database_connection() as conn:

            rows = conn.execute("""
                SELECT
                    id,
                    registration_number,
                    vehicle_type,
                    status,
                    created_at
                FROM vehicles
                ORDER BY created_at DESC
                LIMIT 100
            """).fetchall()

            return {
                "status": "ONLINE",
                "total": len(rows),
                "vehicles": [
                    {
                        "id": str(row[0]),
                        "registration_number": row[1],
                        "vehicle_type": row[2],
                        "status": row[3],
                        "created_at": row[4].isoformat()
                    }
                    for row in rows
                ]
            }

    except Exception as error:

        return {
            "status": "ERROR",
            "message": str(error)
        }


# ==========================================
# INCIDENTS MODULE
# ==========================================

@app.get("/api/incidents")
async def incidents():

    try:
        with get_database_connection() as conn:

            rows = conn.execute("""
                SELECT
                    id,
                    incident_type,
                    description,
                    status,
                    created_at
                FROM incidents
                ORDER BY created_at DESC
                LIMIT 100
            """).fetchall()

            return {
                "status": "ONLINE",
                "total": len(rows),
                "incidents": [
                    {
                        "id": str(row[0]),
                        "incident_type": row[1],
                        "description": row[2],
                        "status": row[3],
                        "created_at": row[4].isoformat()
                    }
                    for row in rows
                ]
            }

    except Exception as error:

        return {
            "status": "ERROR",
            "message": str(error)
        }


# ==========================================
# GPS TRACKING STATUS
# ==========================================

@app.get("/api/gps/status")
async def gps_status():

    return {
        "status": "AWAITING_CONFIGURATION",
        "message": "GPS device integration is pending.",
        "tracking": False
    }


# ==========================================
# SYSTEM INFORMATION
# ==========================================

@app.get("/api/system")
async def system_information():

    return {
        "name": "KENYA SECURE ICCI",
        "full_name": "Integrated Command, Control and Intelligence System",
        "version": app.version,
        "environment": "DEVELOPMENT",
        "server_time": datetime.now(
            timezone.utc
        ).isoformat()
    }
