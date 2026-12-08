import json

def get_auth_token(client, username="comm_user", email="comm@example.com"):
    res = client.post("/api/v1/auth/signup", json={
        "username": username,
        "email": email,
        "password": "Password123!"
    })
    return json.loads(res.data)["data"]["token"]


def test_community_post_moderation_and_feed(client):
    """Test community post creation (pending moderation), moderation approval, and public feed filtering."""
    token = get_auth_token(client)
    headers = {"Authorization": f"Bearer {token}"}

    # 1. Create post -> status 'pending_moderation'
    create_res = client.post(
        "/api/v1/community/posts",
        json={
            "title": "Plastic Bottle Planter Showcase",
            "description": "Here is my completed self-watering planter made from a soda bottle!",
            "category": "Plastic"
        },
        headers=headers
    )
    assert create_res.status_code == 201
    post_data = json.loads(create_res.data)["data"]
    assert post_data["status"] == "pending_moderation"
    post_id = post_data["id"]

    # 2. Public feed before moderation -> Should be empty
    feed_res = client.get("/api/v1/community/posts")
    assert feed_res.status_code == 200
    assert len(json.loads(feed_res.data)["data"]) == 0

    # 3. Moderator approves post -> status 'approved'
    mod_res = client.put(
        f"/api/v1/community/posts/{post_id}/moderate",
        json={"action": "approve"},
        headers=headers
    )
    assert mod_res.status_code == 200
    assert json.loads(mod_res.data)["data"]["status"] == "approved"

    # 4. Public feed after moderation -> Should return 1 approved post
    feed_after_res = client.get("/api/v1/community/posts")
    assert feed_after_res.status_code == 200
    assert len(json.loads(feed_after_res.data)["data"]) == 1


def test_community_report_and_ownership_delete(client):
    """Test reporting a post and cross-user deletion denial."""
    token_a = get_auth_token(client, "user_a", "usera@example.com")
    token_b = get_auth_token(client, "user_b", "userb@example.com")

    headers_a = {"Authorization": f"Bearer {token_a}"}
    headers_b = {"Authorization": f"Bearer {token_b}"}

    # User A creates post
    create_res = client.post(
        "/api/v1/community/posts",
        json={
            "title": "Desk Organizer Box",
            "description": "Upcycled shipping box into a nice desk organizer.",
            "category": "Cardboard"
        },
        headers=headers_a
    )
    post_id = json.loads(create_res.data)["data"]["id"]

    # User B reports post
    report_res = client.post(
        f"/api/v1/community/posts/{post_id}/report",
        json={"reason": "Inappropriate content"},
        headers=headers_b
    )
    assert report_res.status_code == 200

    # User B tries to delete User A's post -> 403 Forbidden
    del_b_res = client.delete(f"/api/v1/community/posts/{post_id}", headers=headers_b)
    assert del_b_res.status_code == 403

    # User A deletes own post -> 200 OK
    del_a_res = client.delete(f"/api/v1/community/posts/{post_id}", headers=headers_a)
    assert del_a_res.status_code == 200
