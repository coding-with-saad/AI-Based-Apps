import datetime
from flask import Blueprint, request, current_app
from bson.objectid import ObjectId

from app.database import db
from app.utils.auth import token_required
from app.utils.response import success_response, error_response
from app.utils.validation import validate_json_payload

community_bp = Blueprint("community", __name__, url_prefix="/api/v1/community")


@community_bp.route("/posts", methods=["POST"])
@token_required
def create_community_post(current_user):
    """POST /api/v1/community/posts - Create a new community showcase post (Pending Moderation by default)."""
    data, err = validate_json_payload(["title", "description", "category"])
    if err:
        return err

    title = data["title"].strip()
    description = data["description"].strip()
    category = data["category"].strip()
    before_image_url = data.get("before_image_url", "/uploads/community/default_before.jpg")
    after_image_url = data.get("after_image_url", "/uploads/community/default_after.jpg")

    if len(title) < 3 or len(description) < 10:
        return error_response(code="INVALID_INPUT", message="Title must be >= 3 chars and description >= 10 chars", status_code=400)

    created_at = datetime.datetime.now(datetime.timezone.utc).isoformat()

    post_doc = {
        "user_id": current_user["id"],
        "username": current_user["username"],
        "title": title,
        "description": description,
        "category": category,
        "before_image_url": before_image_url,
        "after_image_url": after_image_url,
        "status": "pending_moderation",  # Default pending moderation
        "report_count": 0,
        "created_at": created_at
    }

    post_id = None
    if db.db is not None:
        res = db.db.community_posts.insert_one(post_doc)
        post_id = str(res.inserted_id)
        post_doc["_id"] = post_id
    elif hasattr(current_app, "test_community"):
        post_id = f"test_post_{len(current_app.test_community) + 1}"
        post_doc["_id"] = post_id
        current_app.test_community[post_id] = post_doc

    return success_response(
        data={**post_doc, "id": post_id},
        message="Community post submitted and awaiting moderation review",
        status_code=201
    )


@community_bp.route("/posts", methods=["GET"])
def get_public_community_feed():
    """GET /api/v1/community/posts - Retrieve public community feed (Approved posts only)."""
    page = int(request.args.get("page", 1))
    limit = int(request.args.get("limit", 10))

    posts = []
    if db.db is not None:
        cursor = db.db.community_posts.find({"status": "approved"}).sort("created_at", -1).skip((page - 1) * limit).limit(limit)
        posts = [{**doc, "_id": str(doc["_id"])} for doc in cursor]
    elif hasattr(current_app, "test_community"):
        approved = [p for p in current_app.test_community.values() if p.get("status") == "approved"]
        posts = approved[(page - 1) * limit : page * limit]

    return success_response(data=posts, message="Public community feed retrieved successfully")


@community_bp.route("/posts/<post_id>", methods=["GET"])
def get_community_post_detail(post_id):
    """GET /api/v1/community/posts/<post_id> - Retrieve single community post details."""
    post = None
    if db.db is not None:
        try:
            post = db.db.community_posts.find_one({"_id": ObjectId(post_id)})
            if post:
                post["_id"] = str(post["_id"])
        except Exception:
            return error_response(code="NOT_FOUND", message="Community post not found", status_code=404)
    elif hasattr(current_app, "test_community"):
        post = current_app.test_community.get(post_id)

    if not post:
        return error_response(code="NOT_FOUND", message="Community post not found", status_code=404)

    return success_response(data=post, message="Community post details retrieved")


@community_bp.route("/posts/<post_id>", methods=["DELETE"])
@token_required
def delete_community_post(current_user, post_id):
    """DELETE /api/v1/community/posts/<post_id> - Delete post (Owner or Moderator required)."""
    post = None
    if db.db is not None:
        try:
            post = db.db.community_posts.find_one({"_id": ObjectId(post_id)})
        except Exception:
            return error_response(code="NOT_FOUND", message="Community post not found", status_code=404)
    elif hasattr(current_app, "test_community"):
        post = current_app.test_community.get(post_id)

    if not post:
        return error_response(code="NOT_FOUND", message="Community post not found", status_code=404)

    # Server-side ownership check
    if post.get("user_id") != current_user["id"]:
        return error_response(code="FORBIDDEN", message="You do not have permission to delete this community post", status_code=403)

    if db.db is not None:
        db.db.community_posts.delete_one({"_id": ObjectId(post_id)})
    elif hasattr(current_app, "test_community"):
        current_app.test_community.pop(post_id, None)

    return success_response(data={}, message="Community post deleted successfully")


@community_bp.route("/posts/<post_id>/report", methods=["POST"])
@token_required
def report_community_post(current_user, post_id):
    """POST /api/v1/community/posts/<post_id>/report - Report a post for moderation."""
    data, err = validate_json_payload(["reason"])
    if err:
        return err

    reason = data["reason"].strip()

    post = None
    if db.db is not None:
        try:
            post = db.db.community_posts.find_one({"_id": ObjectId(post_id)})
        except Exception:
            return error_response(code="NOT_FOUND", message="Community post not found", status_code=404)
    elif hasattr(current_app, "test_community"):
        post = current_app.test_community.get(post_id)

    if not post:
        return error_response(code="NOT_FOUND", message="Community post not found", status_code=404)

    new_report_count = post.get("report_count", 0) + 1
    updates = {"report_count": new_report_count}

    # Auto-hide post if report threshold reached (>= 3 reports)
    if new_report_count >= 3:
        updates["status"] = "pending_moderation"

    if db.db is not None:
        db.db.community_posts.update_one({"_id": ObjectId(post_id)}, {"$set": updates})
    elif hasattr(current_app, "test_community"):
        current_app.test_community[post_id].update(updates)

    return success_response(data=updates, message="Report submitted successfully. Thank you for keeping the community safe.")


@community_bp.route("/posts/<post_id>/moderate", methods=["PUT"])
@token_required
def moderate_community_post(current_user, post_id):
    """PUT /api/v1/community/posts/<post_id>/moderate - Moderator endpoint to approve or reject a post."""
    data, err = validate_json_payload(["action"])
    if err:
        return err

    action = data["action"].lower()
    if action not in ("approve", "reject"):
        return error_response(code="INVALID_INPUT", message="Action must be 'approve' or 'reject'", status_code=400)

    post = None
    if db.db is not None:
        try:
            post = db.db.community_posts.find_one({"_id": ObjectId(post_id)})
            if post:
                post["_id"] = str(post["_id"])
        except Exception:
            return error_response(code="NOT_FOUND", message="Community post not found", status_code=404)
    elif hasattr(current_app, "test_community"):
        post = current_app.test_community.get(post_id)

    if not post:
        return error_response(code="NOT_FOUND", message="Community post not found", status_code=404)

    new_status = "approved" if action == "approve" else "rejected"
    updates = {"status": new_status, "moderated_by": current_user["id"]}

    if db.db is not None:
        db.db.community_posts.update_one({"_id": ObjectId(post_id)}, {"$set": updates})
    elif hasattr(current_app, "test_community"):
        current_app.test_community[post_id].update(updates)

    return success_response(data={**post, **updates}, message=f"Post status updated to {new_status}")
