import json

def test_signup_success(client):
    """Test successful user registration."""
    payload = {
        "username": "eco_user",
        "email": "eco_user@example.com",
        "password": "Password123!"
    }
    res = client.post("/api/v1/auth/signup", json=payload)
    assert res.status_code == 201

    data = json.loads(res.data)
    assert data["success"] is True
    assert "token" in data["data"]
    assert "user" in data["data"]
    assert data["data"]["user"]["username"] == "eco_user"
    assert data["data"]["user"]["email"] == "eco_user@example.com"
    # Never expose password hash in response payload
    assert "password_hash" not in data["data"]["user"]


def test_signup_duplicate_email(client):
    """Test registering an account with an existing email fails."""
    payload = {
        "username": "user1",
        "email": "duplicate@example.com",
        "password": "Password123!"
    }
    client.post("/api/v1/auth/signup", json=payload)

    # Second attempt with same email
    res = client.post("/api/v1/auth/signup", json={
        "username": "user2",
        "email": "duplicate@example.com",
        "password": "Password123!"
    })
    assert res.status_code == 400
    data = json.loads(res.data)
    assert data["success"] is False
    assert data["error"]["code"] == "DUPLICATE_EMAIL"


def test_signup_invalid_input(client):
    """Test signup validation for invalid email and short password."""
    # Invalid Email
    res1 = client.post("/api/v1/auth/signup", json={
        "username": "valid_user",
        "email": "not-an-email",
        "password": "Password123!"
    })
    assert res1.status_code == 400
    assert json.loads(res1.data)["error"]["code"] == "INVALID_INPUT"

    # Short Password
    res2 = client.post("/api/v1/auth/signup", json={
        "username": "valid_user",
        "email": "test@example.com",
        "password": "123"
    })
    assert res2.status_code == 400
    assert json.loads(res2.data)["error"]["code"] == "INVALID_INPUT"


def test_login_success(client):
    """Test authenticating with valid credentials."""
    # Register account first
    client.post("/api/v1/auth/signup", json={
        "username": "login_user",
        "email": "login@example.com",
        "password": "SecretPassword123"
    })

    # Login attempt
    res = client.post("/api/v1/auth/login", json={
        "email": "login@example.com",
        "password": "SecretPassword123"
    })
    assert res.status_code == 200
    data = json.loads(res.data)
    assert data["success"] is True
    assert "token" in data["data"]


def test_login_invalid_credentials(client):
    """Test login with wrong password returns 401 Unauthorized."""
    client.post("/api/v1/auth/signup", json={
        "username": "wrong_pwd_user",
        "email": "wrongpwd@example.com",
        "password": "CorrectPassword123"
    })

    res = client.post("/api/v1/auth/login", json={
        "email": "wrongpwd@example.com",
        "password": "WrongPassword456"
    })
    assert res.status_code == 401
    data = json.loads(res.data)
    assert data["success"] is False
    assert data["error"]["code"] == "INVALID_CREDENTIALS"


def test_get_me_protected_route(client):
    """Test accessing protected profile endpoint with and without JWT token."""
    # 1. Unauthenticated Request
    res_unauth = client.get("/api/v1/auth/me")
    assert res_unauth.status_code == 401
    assert json.loads(res_unauth.data)["error"]["code"] == "UNAUTHORIZED"

    # 2. Authenticated Request
    signup_res = client.post("/api/v1/auth/signup", json={
        "username": "profile_user",
        "email": "profile@example.com",
        "password": "Password123!"
    })
    token = json.loads(signup_res.data)["data"]["token"]

    res_auth = client.get(
        "/api/v1/auth/me",
        headers={"Authorization": f"Bearer {token}"}
    )
    assert res_auth.status_code == 200
    data = json.loads(res_auth.data)
    assert data["data"]["email"] == "profile@example.com"
    assert data["data"]["username"] == "profile_user"
    assert "password_hash" not in data["data"]


def test_update_profile_and_logout(client):
    """Test updating username profile and logging out."""
    signup_res = client.post("/api/v1/auth/signup", json={
        "username": "old_name",
        "email": "update@example.com",
        "password": "Password123!"
    })
    token = json.loads(signup_res.data)["data"]["token"]
    headers = {"Authorization": f"Bearer {token}"}

    # Update Username
    update_res = client.put(
        "/api/v1/auth/me",
        json={"username": "new_name"},
        headers=headers
    )
    assert update_res.status_code == 200
    assert json.loads(update_res.data)["data"]["username"] == "new_name"

    # Logout
    logout_res = client.post("/api/v1/auth/logout", headers=headers)
    assert logout_res.status_code == 200

    # Attempt accessing profile with revoked token should fail
    res_after_logout = client.get("/api/v1/auth/me", headers=headers)
    assert res_after_logout.status_code == 401
    assert json.loads(res_after_logout.data)["error"]["code"] == "TOKEN_REVOKED"
