import datetime
from flask import Blueprint, request, current_app
from werkzeug.security import generate_password_hash, check_password_hash
from bson.objectid import ObjectId

from app.database import db
from app.utils.auth import (
    validate_email_format,
    generate_token,
    token_required,
    revoke_token
)
from app.utils.response import success_response, error_response
from app.utils.validation import validate_json_payload

auth_bp = Blueprint("auth", __name__, url_prefix="/api/v1/auth")

# Basic in-memory rate limiting tracker (IP + Endpoint -> timestamp list)
LOGIN_ATTEMPTS = {}


def is_rate_limited(ip_address, max_attempts=5, window_seconds=60):
    """Simple rate-limiting check to prevent brute-force attacks."""
    now = datetime.datetime.now(datetime.timezone.utc).timestamp()
    attempts = LOGIN_ATTEMPTS.get(ip_address, [])
    # Keep attempts within the window
    attempts = [t for t in attempts if now - t < window_seconds]
    if len(attempts) >= max_attempts:
        return True
    attempts.append(now)
    LOGIN_ATTEMPTS[ip_address] = attempts
    return False


@auth_bp.route("/signup", methods=["POST"])
def signup():
    """
    POST /api/v1/auth/signup
    Registers a new user account.
    """
    data, err = validate_json_payload(["username", "email", "password"])
    if err:
        return err

    username = data["username"].strip()
    email = data["email"].strip().lower()
    password = data["password"]

    # Input validations
    if len(username) < 3:
        return error_response(code="INVALID_INPUT", message="Username must be at least 3 characters long", status_code=400)

    if not validate_email_format(email):
        return error_response(code="INVALID_INPUT", message="Invalid email address format", status_code=400)

    if len(password) < 6:
        return error_response(code="INVALID_INPUT", message="Password must be at least 6 characters long", status_code=400)

    # Check database connection or test storage
    if db.db is None and not hasattr(current_app, "test_users"):
        return error_response(code="SERVICE_UNAVAILABLE", message="Database connection unavailable. Cannot perform user registration.", status_code=503)

    # Check for existing user (duplicate account prevention)
    existing_user = None
    if db.db is not None:
        existing_user = db.db.users.find_one({
            "$or": [{"email": email}, {"username": username}]
        })
    elif hasattr(current_app, "test_users"):
        for u in current_app.test_users.values():
            if u.get("email") == email or u.get("username") == username:
                existing_user = u
                break

    if existing_user:
        if existing_user.get("email") == email:
            return error_response(code="DUPLICATE_EMAIL", message="An account with this email address already exists", status_code=400)
        return error_response(code="DUPLICATE_USERNAME", message="Username is already taken by another account", status_code=400)

    # Hash password using Werkzeug's default pbkdf2:sha256
    password_hash = generate_password_hash(password)
    created_at = datetime.datetime.now(datetime.timezone.utc).isoformat()

    user_doc = {
        "username": username,
        "email": email,
        "password_hash": password_hash,
        "eco_points": 0,
        "created_at": created_at
    }

    user_id = None
    if db.db is not None:
        result = db.db.users.insert_one(user_doc)
        user_id = str(result.inserted_id)
    elif hasattr(current_app, "test_users"):
        user_id = f"test_id_{len(current_app.test_users) + 1}"
        user_doc["_id"] = user_id
        current_app.test_users[user_id] = user_doc

    token = generate_token(user_id, username, email)

    return success_response(
        data={
            "token": token,
            "user": {
                "id": user_id,
                "username": username,
                "email": email,
                "eco_points": 0,
                "created_at": created_at
            }
        },
        message="User account created successfully",
        status_code=201
    )


@auth_bp.route("/login", methods=["POST"])
def login():
    """
    POST /api/v1/auth/login
    Authenticates user and issues JWT token.
    """
    ip_addr = request.remote_addr or "127.0.0.1"
    if is_rate_limited(ip_addr):
        return error_response(code="TOO_MANY_REQUESTS", message="Too many failed login attempts. Please try again later.", status_code=429)

    data, err = validate_json_payload(["email", "password"])
    if err:
        return err

    email = data["email"].strip().lower()
    password = data["password"]

    user = None
    if db.db is not None:
        user = db.db.users.find_one({"email": email})
    elif hasattr(current_app, "test_users"):
        for u in current_app.test_users.values():
            if u.get("email") == email:
                user = u
                break

    if not user or not check_password_hash(user["password_hash"], password):
        return error_response(code="INVALID_CREDENTIALS", message="Invalid email or password combination", status_code=401)

    user_id = str(user["_id"]) if "_id" in user else user.get("id")
    token = generate_token(user_id, user["username"], user["email"])

    return success_response(
        data={
            "token": token,
            "user": {
                "id": user_id,
                "username": user["username"],
                "email": user["email"],
                "eco_points": user.get("eco_points", 0)
            }
        },
        message="Login successful",
        status_code=200
    )


@auth_bp.route("/me", methods=["GET"])
@token_required
def get_current_user(current_user):
    """
    GET /api/v1/auth/me
    Retrieves authenticated user profile (never exposing password hash).
    """
    return success_response(
        data=current_user,
        message="User profile retrieved successfully",
        status_code=200
    )


@auth_bp.route("/me", methods=["PUT"])
@token_required
def update_profile(current_user):
    """
    PUT /api/v1/auth/me
    Updates profile info (username). Enforces ownership.
    """
    data, err = validate_json_payload([])
    if err:
        return err

    new_username = data.get("username", "").strip()
    if new_username:
        if len(new_username) < 3:
            return error_response(code="INVALID_INPUT", message="Username must be at least 3 characters long", status_code=400)

        # Check if username is taken by another user
        if db.db is not None:
            existing = db.db.users.find_one({"username": new_username})
            if existing and str(existing["_id"]) != current_user["id"]:
                return error_response(code="DUPLICATE_USERNAME", message="Username is already taken by another account", status_code=400)

            db.db.users.update_one(
                {"_id": ObjectId(current_user["id"])},
                {"$set": {"username": new_username}}
            )
        elif hasattr(current_app, "test_users"):
            for uid, u in current_app.test_users.items():
                if u.get("username") == new_username and uid != current_user["id"]:
                    return error_response(code="DUPLICATE_USERNAME", message="Username is already taken by another account", status_code=400)
            if current_user["id"] in current_app.test_users:
                current_app.test_users[current_user["id"]]["username"] = new_username

        current_user["username"] = new_username

    return success_response(
        data=current_user,
        message="Profile updated successfully",
        status_code=200
    )


@auth_bp.route("/logout", methods=["POST"])
@token_required
def logout(current_user):
    """
    POST /api/v1/auth/logout
    Invalidates current JWT token.
    """
    auth_header = request.headers.get("Authorization")
    if auth_header:
        token = auth_header.split()[1]
        revoke_token(token)

    return success_response(
        data={},
        message="Successfully logged out",
        status_code=200
    )
