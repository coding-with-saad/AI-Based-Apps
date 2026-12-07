import json

def test_get_reuse_ideas(client):
    """Test fetching reuse ideas catalogue."""
    res = client.get("/api/v1/reuse-ideas?category=Plastic")
    assert res.status_code == 200
    data = json.loads(res.data)
    assert data["success"] is True
    assert isinstance(data["data"], list)
    assert len(data["data"]) > 0
    assert data["data"][0]["category"] == "Plastic"


def test_calculate_match_score(client):
    """Test transparent deterministic Reuse Match Score calculation."""
    payload = {
        "category": "Plastic",
        "user_tools": ["Scissors", "Ruler"],
        "skill_level": "Beginner"
    }
    res = client.post("/api/v1/reuse-ideas/match-score", json=payload)
    assert res.status_code == 200
    data = json.loads(res.data)
    assert data["success"] is True
    assert "scored_ideas" in data["data"]
    assert len(data["data"]["scored_ideas"]) > 0

    score_item = data["data"]["scored_ideas"][0]
    assert "reuse_match_score" in score_item
    assert "explanation_factors" in score_item
    assert "material_compatibility" in score_item["explanation_factors"]
