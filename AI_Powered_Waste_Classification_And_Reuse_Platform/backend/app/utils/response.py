from flask import jsonify

def success_response(data=None, message="Operation completed successfully", status_code=200, pagination=None):
    """Generates standard success response envelope."""
    payload = {
        "success": True,
        "message": message,
        "data": data if data is not None else {}
    }
    if pagination is not None:
        payload["pagination"] = pagination
    return jsonify(payload), status_code


def error_response(code="BAD_REQUEST", message="An error occurred", details=None, status_code=400):
    """Generates standard error response envelope."""
    payload = {
        "success": False,
        "error": {
            "code": code,
            "message": message,
            "details": details
        }
    }
    return jsonify(payload), status_code
