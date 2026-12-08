import os
from flask import Flask
from flask_cors import CORS

from app.config import config_by_name
from app.database import db
from app.utils.logger import setup_logger
from app.utils.response import error_response


def create_app(config_name=None):
    """Flask Application Factory."""
    if config_name is None:
        config_name = os.getenv("FLASK_ENV", "development")

    app = Flask(__name__)
    app.config.from_object(config_by_name.get(config_name, config_by_name["development"]))

    # Setup Logging
    logger = setup_logger()
    logger.info("Initializing GreenGuardian AI Flask App in '%s' mode", config_name)

    # Initialize CORS
    CORS(app, resources={
        r"/api/*": {
            "origins": ["*"],  # Development mode: allow mobile app, web, and emulator origins
            "methods": ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
            "allow_headers": ["Content-Type", "Authorization"]
        }
    })

    # Initialize PyMongo Database Lifecycle
    db.init_app(app)

    # Ensure Upload directories exist
    upload_base = app.config.get("UPLOAD_FOLDER")
    if upload_base:
        for subfolder in ["scans", "projects", "community"]:
            target_dir = os.path.join(upload_base, subfolder)
            os.makedirs(target_dir, exist_ok=True)

    # Register Blueprints
    from app.routes.health import health_bp
    from app.routes.auth import auth_bp
    from app.routes.reuse_ideas import reuse_bp
    from app.routes.scans import scans_bp
    from app.routes.projects import projects_bp
    from app.routes.eco_progress import progress_bp
    from app.routes.model_feedback import feedback_bp
    from app.routes.community import community_bp
    from app.routes.eco_shopping import shopping_bp
    from app.routes.safety import safety_bp
    from app.routes.external_services import external_bp
    app.register_blueprint(health_bp)
    app.register_blueprint(auth_bp)
    app.register_blueprint(reuse_bp)
    app.register_blueprint(scans_bp)
    app.register_blueprint(projects_bp)
    app.register_blueprint(progress_bp)
    app.register_blueprint(feedback_bp)
    app.register_blueprint(community_bp)
    app.register_blueprint(shopping_bp)
    app.register_blueprint(safety_bp)
    app.register_blueprint(external_bp)

    # Register Global JSON Error Handlers
    register_error_handlers(app)

    return app


def register_error_handlers(app):
    """Registers standard JSON error response handlers for common HTTP status codes."""

    @app.errorhandler(400)
    def bad_request(e):
        return error_response(code="BAD_REQUEST", message=str(e.description if hasattr(e, 'description') else "Bad request"), status_code=400)

    @app.errorhandler(401)
    def unauthorized(e):
        return error_response(code="UNAUTHORIZED", message="Authentication credentials missing or invalid", status_code=401)

    @app.errorhandler(403)
    def forbidden(e):
        return error_response(code="FORBIDDEN", message="You do not have permission to access this resource", status_code=403)

    @app.errorhandler(404)
    def not_found(e):
        return error_response(code="NOT_FOUND", message="The requested endpoint or resource was not found", status_code=404)

    @app.errorhandler(405)
    def method_not_allowed(e):
        return error_response(code="METHOD_NOT_ALLOWED", message="HTTP method not allowed for this endpoint", status_code=405)

    @app.errorhandler(413)
    def request_entity_too_large(e):
        return error_response(code="FILE_TOO_LARGE", message="Uploaded file exceeds maximum allowed size limit (5MB)", status_code=413)

    @app.errorhandler(422)
    def unprocessable_entity(e):
        return error_response(code="INVALID_FILE_TYPE", message="Uploaded file format is invalid or unprocessable", status_code=422)

    @app.errorhandler(500)
    def internal_server_error(e):
        return error_response(code="SERVER_ERROR", message="An unexpected internal server error occurred", status_code=500)
