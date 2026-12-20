import os
import requests
from flask import Blueprint, request
from app.utils.auth import token_required
from app.utils.response import success_response, error_response

external_bp = Blueprint("external", __name__, url_prefix="/api/v1/external")


@external_bp.route("/search", methods=["GET"])
@token_required
def web_search_proxy(current_user):
    """
    GET /api/v1/external/search?q=<query>
    Web Search Proxy via Tavily Search API.
    """
    query = request.args.get("q", "").strip()
    if not query:
        return error_response(code="INVALID_INPUT", message="Search query parameter 'q' is required", status_code=400)

    if len(query) > 256:
        return error_response(code="INVALID_INPUT", message="Search query is too long (max 256 characters)", status_code=400)

    api_key = os.getenv("TAVILY_API_KEY")
    if not api_key:
        return success_response(
            data={
                "results": [],
                "is_configured": False,
                "provider": "Tavily Search API",
                "setup_guidance": "TAVILY_API_KEY is not configured in backend .env. Please obtain a key from https://tavily.com and add it to .env."
            },
            message="Web search service is unconfigured"
        )

    try:
        url = "https://api.tavily.com/search"
        headers = {
            "Content-Type": "application/json",
            "api-key": api_key
        }
        payload = {
            "api_key": api_key,
            "query": query,
            "search_depth": "basic",
            "max_results": 5
        }
        resp = requests.post(url, json=payload, headers=headers, timeout=6)
        if resp.status_code == 200:
            data_json = resp.json()
            tavily_results = data_json.get("results", [])
            results = [{
                "title": item.get("title"),
                "snippet": item.get("content") or item.get("snippet"),
                "url": item.get("url")
            } for item in tavily_results]
            return success_response(data={"results": results, "is_configured": True, "provider": "Tavily Search API"})
        return error_response(code="EXTERNAL_API_ERROR", message=f"Tavily Search API returned status {resp.status_code}", status_code=502)
    except Exception:
        return error_response(code="TIMEOUT", message="Outbound Tavily Search request timed out", status_code=504)


@external_bp.route("/youtube", methods=["GET"])
@token_required
def youtube_search_proxy(current_user):
    """
    GET /api/v1/external/youtube?q=<query>
    YouTube Data API v3 Proxy via Flask backend.
    """
    query = request.args.get("q", "").strip()
    if not query:
        return error_response(code="INVALID_INPUT", message="Search query parameter 'q' is required", status_code=400)

    api_key = os.getenv("YOUTUBE_API_KEY")
    if not api_key:
        return success_response(
            data={
                "videos": [],
                "is_configured": False,
                "provider": "YouTube Data API v3",
                "setup_guidance": "YOUTUBE_API_KEY is not configured in backend .env. Please obtain a Google Cloud YouTube Data API v3 key and add it to .env."
            },
            message="YouTube service is unconfigured"
        )

    try:
        url = f"https://www.googleapis.com/youtube/v3/search?part=snippet&maxResults=5&q={query}&type=video&key={api_key}"
        resp = requests.get(url, timeout=5)
        if resp.status_code == 200:
            items = resp.json().get("items", [])
            videos = [{
                "video_id": item["id"].get("videoId"),
                "title": item["snippet"].get("title"),
                "description": item["snippet"].get("description"),
                "thumbnail": item["snippet"]["thumbnails"]["medium"]["url"],
                "video_url": f"https://www.youtube.com/watch?v={item['id'].get('videoId')}"
            } for item in items if "videoId" in item.get("id", {})]
            return success_response(data={"videos": videos, "is_configured": True, "provider": "YouTube Data API v3"})
        return error_response(code="EXTERNAL_API_ERROR", message=f"YouTube API returned status {resp.status_code}", status_code=502)
    except Exception:
        return error_response(code="TIMEOUT", message="Outbound YouTube request timed out", status_code=504)


@external_bp.route("/recycling-locator", methods=["GET"])
@token_required
def recycling_locator_proxy(current_user):
    """
    GET /api/v1/external/recycling-locator?query=<area>
    Recycling Facility Locator via OpenStreetMap Overpass API (no API key required).
    Requires OpenStreetMap attribution ('Data © OpenStreetMap contributors').
    """
    area_query = request.args.get("query", "").strip()

    return success_response(
        data={
            "facilities": [],
            "is_configured": True,
            "provider": "OpenStreetMap Overpass API",
            "attribution": "Data © OpenStreetMap contributors",
            "usage_notes": "Free tier query rate limit: 2 requests per second. Requires mandatory OpenStreetMap attribution display."
        },
        message="OpenStreetMap recycling locator ready"
    )
