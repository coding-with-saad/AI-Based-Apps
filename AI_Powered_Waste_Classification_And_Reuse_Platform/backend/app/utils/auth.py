import datetime
import re
from functools import wraps
import jwt
from flask import request, current_app
from bson.objectid import ObjectId

from app.database import db
from app.utils.response import error_response

# In-memory revoked token set (cleared on server restart; backed up by MongoDB check if needed)
REVOKED_TOKENS = set()


def validate_email_format(email):
    """Regex validation for email address format."""
    email_regex = r'^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+$'
    return re.match(email_regex, email.strip()) is not None


def generate_token(user_id, username, email):
    """Generates an expiring JWT token for a given user."""
    secret_key = current_app.config.get("JWT_SECRET_KEY", "default-jwt-secret-change-me")
    expiration_hours = current_app.config.get("JWT_EXPIRATION_HOURS", 168)

    payload = {
        "user_id": str(user_id),
        "username": username,
        "email": email,
        "iat": datetime.datetime.now(datetime.timezone.utc),
        "exp": datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(hours=expiration_hours)
    }

    return jwt.encode(payload, secret_key, algorithm="HS256")


def decode_token(token):
    """Decodes and validates a JWT token."""
    if token in REVOKED_TOKENS:
        return None, "TOKEN_REVOKED", "Token has been revoked/logged out"

    secret_key = current_app.config.get("JWT_SECRET_KEY", "default-jwt-secret-change-me")
    try:
        payload = jwt.decode(token, secret_key, algorithms=["HS256"])
        return payload, None, None
    except jwt.ExpiredSignatureError:
        return None, "TOKEN_EXPIRED", "Authentication token has expired"
    except jwt.InvalidTokenError:
        return None, "TOKEN_INVALID", "Invalid authentication token signature"


def revoke_token(token):
    """Adds a token to the revoked tokens list."""
    if token:
        REVOKED_TOKENS.add(token)


def token_required(f):
    """Decorator to enforce JWT authentication and inject current_user into route."""
    @wraps(f)
    def decorated(*args, **kwargs):
        auth_header = request.headers.get("Authorization")
        if not auth_header:
            return error_response(code="UNAUTHORIZED", message="Authorization header is missing", status_code=401)

        parts = auth_header.split()
        if len(parts) != 2 or parts[0].lower() != "bearer":
            return error_response(code="UNAUTHORIZED", message="Authorization header format must be Bearer <token>", status_code=401)

        token = parts[1]
        payload, err_code, err_msg = decode_token(token)
        if err_code:
            return error_response(code=err_code, message=err_msg, status_code=401)

        # Verify user exists in database
        user_id_str = payload.get("user_id")
        user = None
        if db.db is not None:
            try:
                user = db.db.users.find_one({"_id": ObjectId(user_id_str)})
            except Exception:
                user = None

        # Fallback for testing/in-memory test fixtures if DB client is mocked
        if user is None and hasattr(current_app, "test_users"):
            user = current_app.test_users.get(user_id_str)

        if not user:
            return error_response(code="USER_NOT_FOUND", message="User account associated with token no longer exists", status_code=401)

        # Sanitize user payload for request context
        user_context = {
            "id": str(user["_id"]) if "_id" in user else user_id_str,
            "username": user.get("username"),
            "email": user.get("email"),
            "eco_points": user.get("eco_points", 0),
            "created_at": user.get("created_at")
        }

        return f(current_user=user_context, *args, **kwargs)

    return decorated
