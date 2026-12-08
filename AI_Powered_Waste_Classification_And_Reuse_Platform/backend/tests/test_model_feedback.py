import json

def get_auth_token(client, username="user_fb", email="user_fb@example.com"):
    res = client.post("/api/v1/auth/signup", json={
        "username": username,
        "email": email,
        "password": "Password123!"
    })
    return json.loads(res.data)["data"]["token"]


def test_submit_and_review_feedback(client):
    """Test model feedback submission, label validation, and reviewer approval workflow."""
    token = get_auth_token(client)
    headers = {"Authorization": f"Bearer {token}"}

    # 1. Invalid Label Submission -> 400 Bad Request
    invalid_res = client.post(
        "/api/v1/model-feedback",
        json={
            "scan_id": "scan_123",
            "predicted_category": "Plastic",
            "corrected_category": "InvalidCategoryName"
        },
        headers=headers
    )
    assert invalid_res.status_code == 400
    assert json.loads(invalid_res.data)["error"]["code"] == "INVALID_LABEL"

    # 2. Valid Feedback Submission -> 201 Created ("pending_review")
    valid_res = client.post(
        "/api/v1/model-feedback",
        json={
            "scan_id": "scan_123",
            "predicted_category": "Plastic",
            "corrected_category": "Glass",
            "notes": "It was a clear glass bottle, not plastic."
        },
        headers=headers
    )
    assert valid_res.status_code == 201
    fb_data = json.loads(valid_res.data)["data"]
    assert fb_data["status"] == "pending_review"
    fb_id = fb_data["id"]

    # 3. User views own feedback
    list_res = client.get("/api/v1/model-feedback", headers=headers)
    assert list_res.status_code == 200
    assert len(json.loads(list_res.data)["data"]) == 1

    # 4. Reviewer approves feedback -> 200 OK
    review_res = client.put(
        f"/api/v1/model-feedback/{fb_id}/review",
        json={"action": "approve"},
        headers=headers
    )
    assert review_res.status_code == 200
    review_data = json.loads(review_res.data)["data"]
    assert review_data["status"] == "approved"
    assert "candidate pool for offline dataset curation" in review_data["audit_note"]
