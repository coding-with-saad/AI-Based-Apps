import datetime
from flask import Blueprint, request, current_app
from bson.objectid import ObjectId

from app.database import db
from app.utils.auth import token_required
from app.utils.response import success_response, error_response
from app.utils.validation import validate_json_payload

feedback_bp = Blueprint("feedback", __name__, url_prefix="/api/v1/model-feedback")

VALID_LABELS = {
    "Paper", "Cardboard", "Organic", "Metal", "Plastic",
    "Glass", "Clothes", "Shoes", "Batteries", "Mixed Trash"
}

# Basic in-memory rate limiting tracker for feedback spam prevention
FEEDBACK_SUBMISSIONS = {}


def is_feedback_rate_limited(user_id, max_submissions=5, window_seconds=600):
    now = datetime.datetime.now(datetime.timezone.utc).timestamp()
    submissions = FEEDBACK_SUBMISSIONS.get(user_id, [])
    submissions = [t for t in submissions if now - t < window_seconds]
    if len(submissions) >= max_submissions:
        return True
    submissions.append(now)
    FEEDBACK_SUBMISSIONS[user_id] = submissions
    return False


@feedback_bp.route("", methods=["POST"])
@token_required
def submit_feedback(current_user):
    """POST /api/v1/model-feedback - Submit user feedback on AI classification."""
    user_id = current_user["id"]
    if is_feedback_rate_limited(user_id):
        return error_response(code="TOO_MANY_REQUESTS", message="Rate limit exceeded for feedback submissions. Please try again later.", status_code=429)

    data, err = validate_json_payload(["scan_id", "predicted_category", "corrected_category"])
    if err:
        return err

    predicted_category = data["predicted_category"].strip()
    corrected_category = data["corrected_category"].strip()
    scan_id = data["scan_id"]
    model_version = data.get("model_version", "1.0.0")
    notes = data.get("notes", "").strip()

    # Validate label is within approved 10 app categories
    if corrected_category not in VALID_LABELS:
        return error_response(code="INVALID_LABEL", message=f"Corrected label must be one of approved categories: {', '.join(VALID_LABELS)}", status_code=400)

    submitted_at = datetime.datetime.now(datetime.timezone.utc).isoformat()

    feedback_doc = {
        "user_id": user_id,
        "username": current_user["username"],
        "scan_id": scan_id,
        "predicted_category": predicted_category,
        "corrected_category": corrected_category,
        "model_version": model_version,
        "notes": notes,
        "status": "pending_review",
        "submitted_at": submitted_at,
        "reviewer_id": None,
        "reviewed_at": None,
        "audit_note": "Awaiting human reviewer verification before potential future dataset candidate inclusion."
    }

    feedback_id = None
    if db.db is not None:
        res = db.db.model_feedback.insert_one(feedback_doc)
        feedback_id = str(res.inserted_id)
        feedback_doc["_id"] = feedback_id
    elif hasattr(current_app, "test_feedback"):
        feedback_id = f"test_fb_{len(current_app.test_feedback) + 1}"
        feedback_doc["_id"] = feedback_id
        current_app.test_feedback[feedback_id] = feedback_doc

    return success_response(
        data={**feedback_doc, "id": feedback_id},
        message="Model prediction feedback submitted for human review",
        status_code=201
    )


@feedback_bp.route("", methods=["GET"])
@token_required
def get_user_feedback(current_user):
    """GET /api/v1/model-feedback - Get logged-in user's submitted feedback."""
    feedback_list = []
    if db.db is not None:
        cursor = db.db.model_feedback.find({"user_id": current_user["id"]}).sort("submitted_at", -1)
        feedback_list = [{**doc, "_id": str(doc["_id"])} for doc in cursor]
    elif hasattr(current_app, "test_feedback"):
        for fb in current_app.test_feedback.values():
            if fb.get("user_id") == current_user["id"]:
                feedback_list.append(fb)

    return success_response(data=feedback_list, message="User feedback history retrieved")


@feedback_bp.route("/<feedback_id>/review", methods=["PUT"])
@token_required
def review_feedback(current_user, feedback_id):
    """
    PUT /api/v1/model-feedback/<feedback_id>/review
    Reviewer/Admin endpoint to approve or reject feedback.
    Approved feedback is marked as a candidate for future offline dataset releases.
    NEVER auto-retrains directly from user feedback.
    """
    data, err = validate_json_payload(["action"])
    if err:
        return err

    action = data["action"].lower()
    if action not in ("approve", "reject"):
        return error_response(code="INVALID_INPUT", message="Action must be 'approve' or 'reject'", status_code=400)

    feedback = None
    if db.db is not None:
        try:
            feedback = db.db.model_feedback.find_one({"_id": ObjectId(feedback_id)})
            if feedback:
                feedback["_id"] = str(feedback["_id"])
        except Exception:
            return error_response(code="NOT_FOUND", message="Feedback record not found", status_code=404)
    elif hasattr(current_app, "test_feedback"):
        feedback = current_app.test_feedback.get(feedback_id)

    if not feedback:
        return error_response(code="NOT_FOUND", message="Feedback record not found", status_code=404)

    reviewed_at = datetime.datetime.now(datetime.timezone.utc).isoformat()
    new_status = "approved" if action == "approve" else "rejected"
    audit_note = (
        "Human reviewer verified correction. Added to candidate pool for offline dataset curation."
        if action == "approve" else
        "Human reviewer rejected correction. Excluded from dataset candidate pool."
    )

    updates = {
        "status": new_status,
        "reviewer_id": current_user["id"],
        "reviewed_at": reviewed_at,
        "audit_note": audit_note
    }

    if db.db is not None:
        db.db.model_feedback.update_one({"_id": ObjectId(feedback_id)}, {"$set": updates})
    elif hasattr(current_app, "test_feedback"):
        current_app.test_feedback[feedback_id].update(updates)

    return success_response(
        data={**feedback, **updates, "id": feedback_id},
        message=f"Feedback record successfully {new_status}"
    )
