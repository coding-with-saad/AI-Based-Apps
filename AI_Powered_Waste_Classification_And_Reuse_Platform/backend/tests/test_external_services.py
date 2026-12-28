import json

def get_auth_token(client, username="ext_user", email="ext@example.com"):
    res = client.post("/api/v1/auth/signup", json={
        "username": username,
        "email": email,
        "password": "Password123!"
    })
    return json.loads(res.data)["data"]["token"]


def test_external_services_unconfigured_guidance(client, monkeypatch):
    """Test external proxies return clean setup guidance when keys are unconfigured (no fake results)."""
    monkeypatch.delenv("TAVILY_API_KEY", raising=False)
    monkeypatch.delenv("YOUTUBE_API_KEY", raising=False)

    token = get_auth_token(client)
    headers = {"Authorization": f"Bearer {token}"}

    # 1. Tavily Web Search
    search_res = client.get("/api/v1/external/search?q=recycling", headers=headers)
    assert search_res.status_code == 200
    search_data = json.loads(search_res.data)["data"]
    assert search_data["is_configured"] is False
    assert search_data["provider"] == "GreenGuardian Curated Fallback"
    assert "TAVILY_API_KEY" in search_data["setup_guidance"]

    # 2. YouTube Search
    yt_res = client.get("/api/v1/external/youtube?q=upcycling", headers=headers)
    assert yt_res.status_code == 200
    yt_data = json.loads(yt_res.data)["data"]
    assert yt_data["is_configured"] is False
    assert yt_data["provider"] == "GreenGuardian Curated Video Fallback"

    # 3. OpenStreetMap Recycling Locator
    loc_res = client.get("/api/v1/external/recycling-locator?query=city", headers=headers)
    assert loc_res.status_code == 200
    loc_data = json.loads(loc_res.data)["data"]
    assert loc_data["is_configured"] is True
    assert loc_data["provider"] == "OpenStreetMap Overpass API"
    assert "OpenStreetMap" in loc_data["attribution"]
