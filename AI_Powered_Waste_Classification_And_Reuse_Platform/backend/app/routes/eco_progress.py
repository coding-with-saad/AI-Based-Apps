from flask import Blueprint, current_app
from app.database import db
from app.utils.auth import token_required
from app.utils.response import success_response

progress_bp = Blueprint("progress", __name__, url_prefix="/api/v1/eco-progress")


@progress_bp.route("", methods=["GET"])
@token_required
def get_eco_progress(current_user):
    """
    GET /api/v1/eco-progress
    Retrieves real user eco statistics computed strictly from actual stored scans and projects.
    """
    total_scans = 0
    completed_projects = 0
    in_progress_projects = 0

    if db.db is not None:
        total_scans = db.db.scans.count_documents({"user_id": current_user["id"]})
        completed_projects = db.db.projects.count_documents({"user_id": current_user["id"], "status": "completed"})
        in_progress_projects = db.db.projects.count_documents({"user_id": current_user["id"], "status": "in_progress"})
    elif hasattr(current_app, "test_scans") and hasattr(current_app, "test_projects"):
        total_scans = sum(1 for s in current_app.test_scans.values() if s.get("user_id") == current_user["id"])
        completed_projects = sum(1 for p in current_app.test_projects.values() if p.get("user_id") == current_user["id"] and p.get("status") == "completed")
        in_progress_projects = sum(1 for p in current_app.test_projects.values() if p.get("user_id") == current_user["id"] and p.get("status") == "in_progress")

    total_projects = in_progress_projects + completed_projects
    # Eco points computed deterministically: 10 points per scan, 50 points per completed upcycling project
    eco_points = (total_scans * 10) + (completed_projects * 50)

    # Waste diverted estimation: ~0.3kg per completed upcycling project
    waste_diverted_kg = round(completed_projects * 0.3, 2)

    unlocked_badges = []
    if total_scans >= 1:
        unlocked_badges.append("First Scan")
    if total_scans >= 10:
        unlocked_badges.append("Waste Inspector")
    if completed_projects >= 1:
        unlocked_badges.append("Upcycling Starter")
    if completed_projects >= 5:
        unlocked_badges.append("Eco Master")

    return success_response(
        data={
            "total_scans": total_scans,
            "completed_projects": completed_projects,
            "in_progress_projects": in_progress_projects,
            "total_projects": total_projects,
            "eco_points": eco_points,
            "waste_diverted_kg": waste_diverted_kg,
            "unlocked_badges": unlocked_badges
        },
        message="Eco progress retrieved successfully"
    )
