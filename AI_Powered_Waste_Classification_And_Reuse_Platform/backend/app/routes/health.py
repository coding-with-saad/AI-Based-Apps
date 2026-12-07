import os
import time
from flask import Blueprint, current_app
from app.database import db
from app.utils.response import success_response

health_bp = Blueprint("health", __name__, url_prefix="/api/v1")
start_time = time.time()

@health_bp.route("/health", methods=["GET"])
def health_check():
    """
    GET /api/v1/health
    Returns system health status, uptime, MongoDB connectivity, and upload directory checks.
    """
    mongo_status = db.check_connection()
    uptime_seconds = int(time.time() - start_time)

    upload_folder = current_app.config.get("UPLOAD_FOLDER")
    upload_dir_ok = os.path.exists(upload_folder) if upload_folder else False

    data = {
        "status": "healthy" if mongo_status["connected"] else "degraded",
        "app_name": "GreenGuardian AI Backend",
        "version": "1.0.0",
        "uptime_seconds": uptime_seconds,
        "database": mongo_status,
        "upload_directory": {
            "path": upload_folder,
            "exists": upload_dir_ok
        },
        "setup_guidance": (
            None if mongo_status["connected"] else
            "MongoDB is currently disconnected. Ensure MongoDB service is running on your host (e.g., net start MongoDB or mongod) and MONGO_URI in .env is correct."
        )
    }

    status_code = 200 if mongo_status["connected"] else 503
    return success_response(
        data=data,
        message="System health check completed",
        status_code=status_code
    )
