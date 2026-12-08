import json

def get_auth_token(client, username="ext_user", email="ext@example.com"):
    res = client.post("/api/v1/auth/signup", json={
        "username": username,
        "email": email,
        "password": "Password123!"
    })
    return json.loads(res.data)["data"]["token"]


def test_external_services_unconfigured_guidance(client):
    """Test external proxies return clean setup guidance when keys are unconfigured (no fake results)."""
    token = get_auth_token(client)
    headers = {"Authorization": f"Bearer {token}"}

    # 1. Web Search
    search_res = client.get("/api/v1/external/search?q=recycling", headers=headers)
    assert search_res.status_code == 200
    search_data = json.loads(search_res.data)["data"]
    assert search_data["is_configured"] is False
    assert "setup_guidance" in search_data

    # 2. YouTube Search
    yt_res = client.get("/api/v1/external/youtube?q=upcycling", headers=headers)
    assert yt_res.status_code == 200
    yt_data = json.loads(yt_res.data)["data"]
    assert yt_data["is_configured"] is False
    assert "setup_guidance" in yt_data

    # 3. Recycling Locator
    loc_res = client.get("/api/v1/external/recycling-locator?query=city", headers=headers)
    assert loc_res.status_code == 200
    loc_data = json.loads(loc_res.data)["data"]
    assert loc_data["is_configured"] is False
    assert "setup_guidance" in loc_data
