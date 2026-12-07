from flask import request
from app.utils.response import error_response

def validate_json_payload(required_fields):
    """
    Decorator / Helper to validate incoming JSON payload against required fields.
    Returns payload dictionary if valid, or error_response tuple if invalid.
    """
    if not request.is_json:
        return None, error_response(
            code="INVALID_INPUT",
            message="Request content-type must be application/json",
            status_code=400
        )

    data = request.get_json()
    if not data:
        return None, error_response(
            code="INVALID_INPUT",
            message="JSON request body cannot be empty",
            status_code=400
        )

    missing_fields = [field for field in required_fields if field not in data or data[field] is None or data[field] == ""]
    if missing_fields:
        return None, error_response(
            code="MISSING_FIELDS",
            message=f"Missing required fields: {', '.join(missing_fields)}",
            details={"missing_fields": missing_fields},
            status_code=400
        )

    return data, None
