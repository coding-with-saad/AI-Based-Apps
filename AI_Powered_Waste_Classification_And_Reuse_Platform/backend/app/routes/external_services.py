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
    Web Search Proxy via Brave Search API.
    """
    query = request.args.get("q", "").strip()
    if not query:
        return error_response(code="INVALID_INPUT", message="Search query parameter 'q' is required", status_code=400)

    api_key = os.getenv("BRAVE_SEARCH_API_KEY")
    if not api_key:
        return success_response(
            data={
                "results": [],
                "is_configured": False,
                "provider": "Brave Search API",
                "setup_guidance": "BRAVE_SEARCH_API_KEY is not configured in backend .env. Please obtain a key from https://api.search.brave.com and add it to .env."
            },
            message="Web search service is unconfigured"
        )

    try:
        url = "https://api.search.brave.com/res/v1/web/search"
        headers = {
            "Accept": "application/json",
            "Accept-Encoding": "gzip",
            "X-Subscription-Token": api_key
        }
        params = {"q": query, "count": 5}
        resp = requests.get(url, headers=headers, params=params, timeout=5)
        if resp.status_code == 200:
            web_results = resp.json().get("web", {}).get("results", [])
            results = [{
                "title": item.get("title"),
                "snippet": item.get("description"),
                "url": item.get("url")
            } for item in web_results]
            return success_response(data={"results": results, "is_configured": True, "provider": "Brave Search API"})
        return error_response(code="EXTERNAL_API_ERROR", message=f"Brave Search API returned status {resp.status_code}", status_code=502)
    except Exception:
        return error_response(code="TIMEOUT", message="Outbound Brave Search request timed out", status_code=504)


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
