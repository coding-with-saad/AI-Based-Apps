import json

def test_get_eco_shopping_items(client):
    """Test retrieving educational eco shopping alternatives."""
    res = client.get("/api/v1/eco-shopping/items")
    assert res.status_code == 200
    data = json.loads(res.data)
    assert data["success"] is True
    assert isinstance(data["data"], list)
    assert len(data["data"]) > 0
    item = data["data"][0]
    assert "benefits" in item
    assert "limitations" in item
    assert "durability_maintenance" in item
    assert "end_of_life" in item


def test_get_safety_guidelines(client):
    """Test retrieving conservative safety guidelines for hazardous materials."""
    res = client.get("/api/v1/safety/guidelines")
    assert res.status_code == 200
    data = json.loads(res.data)
    assert data["success"] is True
    assert isinstance(data["data"], list)
    categories = [g["category"] for g in data["data"]]
    assert "Batteries" in categories
    assert "Broken Glass" in categories
    assert "Sharp Metals" in categories
    assert "E-Waste" in categories
