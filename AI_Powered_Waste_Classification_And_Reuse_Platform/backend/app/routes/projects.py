import datetime
from flask import Blueprint, request, current_app
from bson.objectid import ObjectId

from app.database import db
from app.utils.auth import token_required
from app.utils.response import success_response, error_response
from app.utils.validation import validate_json_payload

projects_bp = Blueprint("projects", __name__, url_prefix="/api/v1/projects")


@projects_bp.route("", methods=["POST"])
@token_required
def create_project(current_user):
    """POST /api/v1/projects - Create a personal upcycling project."""
    data, err = validate_json_payload(["title", "category"])
    if err:
        return err

    title = data["title"].strip()
    category = data["category"].strip()
    idea_id = data.get("idea_id")
    notes = data.get("notes", "")
    updated_at = datetime.datetime.now(datetime.timezone.utc).isoformat()

    project_doc = {
        "user_id": current_user["id"],
        "title": title,
        "category": category,
        "idea_id": idea_id,
        "status": "in_progress",
        "notes": notes,
        "before_image_url": "/uploads/projects/default_before.jpg",
        "after_image_url": None,
        "created_at": updated_at,
        "updated_at": updated_at
    }

    project_id = None
    if db.db is not None:
        res = db.db.projects.insert_one(project_doc)
        project_id = str(res.inserted_id)
        project_doc["_id"] = project_id
    elif hasattr(current_app, "test_projects"):
        project_id = f"test_proj_{len(current_app.test_projects) + 1}"
        project_doc["_id"] = project_id
        current_app.test_projects[project_id] = project_doc

    return success_response(
        data={**project_doc, "id": project_id},
        message="Upcycling project created successfully",
        status_code=201
    )


@projects_bp.route("", methods=["GET"])
@token_required
def get_user_projects(current_user):
    """GET /api/v1/projects - Get user's projects list (filtered by status)."""
    status_filter = request.args.get("status")

    query = {"user_id": current_user["id"]}
    if status_filter:
        query["status"] = status_filter

    projects = []
    if db.db is not None:
        cursor = db.db.projects.find(query).sort("updated_at", -1)
        projects = [{**doc, "_id": str(doc["_id"])} for doc in cursor]
    elif hasattr(current_app, "test_projects"):
        for p in current_app.test_projects.values():
            if p.get("user_id") == current_user["id"]:
                if not status_filter or p.get("status") == status_filter:
                    projects.append(p)

    return success_response(data=projects, message="Projects retrieved successfully")


@projects_bp.route("/<project_id>", methods=["PUT"])
@token_required
def update_project(current_user, project_id):
    """PUT /api/v1/projects/<project_id> - Update project status/notes (server-side ownership enforced)."""
    data, err = validate_json_payload([])
    if err:
        return err

    project = None
    if db.db is not None:
        try:
            project = db.db.projects.find_one({"_id": ObjectId(project_id)})
            if project:
                project["_id"] = str(project["_id"])
        except Exception:
            return error_response(code="NOT_FOUND", message="Project not found", status_code=404)
    elif hasattr(current_app, "test_projects"):
        project = current_app.test_projects.get(project_id)

    if not project:
        return error_response(code="NOT_FOUND", message="Project not found", status_code=404)

    # Server-side ownership check
    if project.get("user_id") != current_user["id"]:
        return error_response(code="FORBIDDEN", message="You do not have permission to modify this project", status_code=403)

    new_title = data.get("title", project.get("title"))
    new_category = data.get("category", project.get("category"))
    new_status = data.get("status", project.get("status"))
    new_notes = data.get("notes", project.get("notes"))
    updated_at = datetime.datetime.now(datetime.timezone.utc).isoformat()

    updates = {
        "title": new_title,
        "category": new_category,
        "status": new_status,
        "notes": new_notes,
        "updated_at": updated_at
    }

    if db.db is not None:
        db.db.projects.update_one({"_id": ObjectId(project_id)}, {"$set": updates})
    elif hasattr(current_app, "test_projects"):
        current_app.test_projects[project_id].update(updates)

    return success_response(
        data={**project, **updates, "id": project_id},
        message="Project updated successfully"
    )


@projects_bp.route("/<project_id>", methods=["DELETE"])
@token_required
def delete_project(current_user, project_id):
    """DELETE /api/v1/projects/<project_id> - Delete project (server-side ownership enforced)."""
    project = None
    if db.db is not None:
        try:
            project = db.db.projects.find_one({"_id": ObjectId(project_id)})
        except Exception:
            return error_response(code="NOT_FOUND", message="Project not found", status_code=404)
    elif hasattr(current_app, "test_projects"):
        project = current_app.test_projects.get(project_id)

    if not project:
        return error_response(code="NOT_FOUND", message="Project not found", status_code=404)

    # Server-side ownership check
    if project.get("user_id") != current_user["id"]:
        return error_response(code="FORBIDDEN", message="You do not have permission to delete this project", status_code=403)

    if db.db is not None:
        db.db.projects.delete_one({"_id": ObjectId(project_id)})
    elif hasattr(current_app, "test_projects"):
        current_app.test_projects.pop(project_id, None)

    return success_response(data={}, message="Project deleted successfully")
