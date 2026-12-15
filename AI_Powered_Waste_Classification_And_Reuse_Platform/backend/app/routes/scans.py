import datetime
from flask import Blueprint, request, current_app
from bson.objectid import ObjectId

from app.database import db
from app.utils.auth import token_required
from app.utils.response import success_response, error_response
from app.utils.validation import validate_json_payload

scans_bp = Blueprint("scans", __name__, url_prefix="/api/v1/scans")


@scans_bp.route("", methods=["POST"])
@token_required
def create_scan(current_user):
    """POST /api/v1/scans - Record a new waste scan entry."""
    data, err = validate_json_payload(["category", "confidence"])
    if err:
        return err

    category = data["category"]
    confidence = float(data["confidence"])
    original_prediction = data.get("original_prediction", category)
    selected_category = data.get("selected_category", category)
    was_manually_corrected = bool(data.get("was_manually_corrected", False))
    image_url = data.get("image_url", "/uploads/scans/default_scan.jpg")
    scanned_at = datetime.datetime.now(datetime.timezone.utc).isoformat()

    scan_doc = {
        "user_id": current_user["id"],
        "category": selected_category,
        "confidence": confidence,
        "original_prediction": original_prediction,
        "selected_category": selected_category,
        "was_manually_corrected": was_manually_corrected,
        "image_url": image_url,
        "scanned_at": scanned_at
    }

    scan_id = None
    if db.db is not None:
        res = db.db.scans.insert_one(scan_doc)
        scan_id = str(res.inserted_id)
    elif hasattr(current_app, "test_scans"):
        scan_id = f"test_scan_{len(current_app.test_scans) + 1}"
        scan_doc["_id"] = scan_id
        current_app.test_scans[scan_id] = scan_doc

    return success_response(
        data={
            "scan_id": scan_id,
            "category": selected_category,
            "confidence": confidence,
            "original_prediction": original_prediction,
            "selected_category": selected_category,
            "was_manually_corrected": was_manually_corrected,
            "image_url": image_url,
            "scanned_at": scanned_at
        },
        message="Scan recorded successfully",
        status_code=201
    )


@scans_bp.route("", methods=["GET"])
@token_required
def get_user_scans(current_user):
    """GET /api/v1/scans - Get paginated scan history for logged-in user."""
    page = int(request.args.get("page", 1))
    limit = int(request.args.get("limit", 10))

    scans = []
    if db.db is not None:
        cursor = db.db.scans.find({"user_id": current_user["id"]}).sort("scanned_at", -1).skip((page - 1) * limit).limit(limit)
        scans = [{**doc, "_id": str(doc["_id"])} for doc in cursor]
    elif hasattr(current_app, "test_scans"):
        user_scans = [s for s in current_app.test_scans.values() if s.get("user_id") == current_user["id"]]
        scans = user_scans[(page - 1) * limit : page * limit]

    return success_response(data=scans, message="Scan history retrieved successfully")


@scans_bp.route("/<scan_id>", methods=["DELETE"])
@token_required
def delete_scan(current_user, scan_id):
    """DELETE /api/v1/scans/<scan_id> - Delete scan entry (server-side ownership enforced)."""
    scan = None
    if db.db is not None:
        try:
            scan = db.db.scans.find_one({"_id": ObjectId(scan_id)})
        except Exception:
            return error_response(code="NOT_FOUND", message="Scan entry not found", status_code=404)
    elif hasattr(current_app, "test_scans"):
        scan = current_app.test_scans.get(scan_id)

    if not scan:
        return error_response(code="NOT_FOUND", message="Scan entry not found", status_code=404)

    # Server-side ownership check
    if scan.get("user_id") != current_user["id"]:
        return error_response(code="FORBIDDEN", message="You do not have permission to delete this scan entry", status_code=403)

    if db.db is not None:
        db.db.scans.delete_one({"_id": ObjectId(scan_id)})
    elif hasattr(current_app, "test_scans"):
        current_app.test_scans.pop(scan_id, None)

    return success_response(data={}, message="Scan entry deleted successfully")
