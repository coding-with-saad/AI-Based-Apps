import json

def test_health_check_endpoint(client):
    """Test GET /api/v1/health response envelope and structure."""
    response = client.get("/api/v1/health")
    # Health endpoint returns 200 (if connected) or 503 (if DB offline)
    assert response.status_code in (200, 503)

    data = json.loads(response.data)
    assert "success" in data
    assert "data" in data
    assert "status" in data["data"]
    assert "app_name" in data["data"]
    assert data["data"]["app_name"] == "GreenGuardian AI Backend"
    assert "database" in data["data"]
    assert "upload_directory" in data["data"]

def test_404_error_handler(client):
    """Test global 404 error response envelope."""
    response = client.get("/api/v1/non_existent_route")
    assert response.status_code == 404

    data = json.loads(response.data)
    assert data["success"] is False
    assert "error" in data
    assert data["error"]["code"] == "NOT_FOUND"
    assert "The requested endpoint or resource was not found" in data["error"]["message"]
