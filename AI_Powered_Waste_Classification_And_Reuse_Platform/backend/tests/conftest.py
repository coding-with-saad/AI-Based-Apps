import pytest
from app import create_app
from app.database import db

@pytest.fixture
def app():
    app = create_app("testing")
    app.test_users = {}

    # Clean test database collection before each test if connected to MongoDB
    with app.app_context():
        if db.db is not None:
            try:
                db.db.users.delete_many({})
            except Exception:
                pass

    yield app

    # Cleanup after test
    with app.app_context():
        if db.db is not None:
            try:
                db.db.users.delete_many({})
            except Exception:
                pass

@pytest.fixture
def client(app):
    return app.test_client()
