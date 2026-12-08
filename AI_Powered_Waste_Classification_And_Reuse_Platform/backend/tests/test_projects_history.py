import json

def get_auth_token(client, username="user_a", email="user_a@example.com"):
    res = client.post("/api/v1/auth/signup", json={
        "username": username,
        "email": email,
        "password": "Password123!"
    })
    return json.loads(res.data)["data"]["token"]


def test_project_crud_and_cross_user_denial(client):
    """Test project CRUD and verify server-side 403 Forbidden for cross-user operations."""
    token_a = get_auth_token(client, "user_a", "usera@example.com")
    token_b = get_auth_token(client, "user_b", "userb@example.com")

    headers_a = {"Authorization": f"Bearer {token_a}"}
    headers_b = {"Authorization": f"Bearer {token_b}"}

    # 1. User A creates project
    create_res = client.post(
        "/api/v1/projects",
        json={"title": "Bottle Planter", "category": "Plastic"},
        headers=headers_a
    )
    assert create_res.status_code == 201
    proj_id = json.loads(create_res.data)["data"]["id"]

    # 2. User B tries to update User A's project -> 403 Forbidden
    update_b_res = client.put(
        f"/api/v1/projects/{proj_id}",
        json={"notes": "Hacked notes"},
        headers=headers_b
    )
    assert update_b_res.status_code == 403
    assert json.loads(update_b_res.data)["error"]["code"] == "FORBIDDEN"

    # 3. User B tries to delete User A's project -> 403 Forbidden
    del_b_res = client.delete(f"/api/v1/projects/{proj_id}", headers=headers_b)
    assert del_b_res.status_code == 403

    # 4. User A updates own project -> 200 OK
    update_a_res = client.put(
        f"/api/v1/projects/{proj_id}",
        json={"status": "completed", "notes": "Finished!"},
        headers=headers_a
    )
    assert update_a_res.status_code == 200
    assert json.loads(update_a_res.data)["data"]["status"] == "completed"

    # 5. User A deletes own project -> 200 OK
    del_a_res = client.delete(f"/api/v1/projects/{proj_id}", headers=headers_a)
    assert del_a_res.status_code == 200


def test_scan_history_and_eco_progress(client):
    """Test recording scans and calculating actual eco progress."""
    token_a = get_auth_token(client, "user_a", "usera@example.com")
    headers_a = {"Authorization": f"Bearer {token_a}"}

    # Create scan
    scan_res = client.post(
        "/api/v1/scans",
        json={"category": "Plastic", "confidence": 0.94},
        headers=headers_a
    )
    assert scan_res.status_code == 201

    # Fetch scan history
    hist_res = client.get("/api/v1/scans", headers=headers_a)
    assert hist_res.status_code == 200
    scans_data = json.loads(hist_res.data)["data"]
    assert len(scans_data) == 1
    assert scans_data[0]["category"] == "Plastic"

    # Fetch eco progress
    progress_res = client.get("/api/v1/eco-progress", headers=headers_a)
    assert progress_res.status_code == 200
    prog_data = json.loads(progress_res.data)["data"]
    assert prog_data["total_scans"] == 1
    assert "First Scan" in prog_data["unlocked_badges"]
