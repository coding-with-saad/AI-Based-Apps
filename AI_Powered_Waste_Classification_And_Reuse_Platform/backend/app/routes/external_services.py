import os
import requests
from flask import Blueprint, request, current_app
from app.utils.auth import token_required
from app.utils.response import success_response, error_response

external_bp = Blueprint("external", __name__, url_prefix="/api/v1/external")


@external_bp.route("/search", methods=["GET"])
@token_required
def web_search_proxy(current_user):
    """
    GET /api/v1/external/search?q=<query>
    Web Search Proxy via Flask backend.
    """
    query = request.args.get("q", "").strip()
    if not query:
        return error_response(code="INVALID_INPUT", message="Search query parameter 'q' is required", status_code=400)

    api_key = os.getenv("WEB_SEARCH_API_KEY")
    if not api_key:
        return success_response(
            data={
                "results": [],
                "is_configured": False,
                "setup_guidance": "WEB_SEARCH_API_KEY is not configured in backend .env. Please configure a valid API key to enable live web search results."
            },
            message="Web search service is unconfigured"
        )

    try:
        # Example call to Custom Search API
        url = f"https://www.googleapis.com/customsearch/v1?key={api_key}&q={query}"
        resp = requests.get(url, timeout=5)
        if resp.status_code == 200:
            items = resp.json().get("items", [])
            results = [{
                "title": item.get("title"),
                "snippet": item.get("snippet"),
                "url": item.get("link")
            } for item in items]
            return success_response(data={"results": results, "is_configured": True})
        return error_response(code="EXTERNAL_API_ERROR", message=f"Search provider returned status {resp.status_code}", status_code=502)
    except Exception as e:
        return error_response(code="TIMEOUT", message="Outbound search request timed out", status_code=504)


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
            return success_response(data={"videos": videos, "is_configured": True})
        return error_response(code="EXTERNAL_API_ERROR", message=f"YouTube API returned status {resp.status_code}", status_code=502)
    except Exception:
        return error_response(code="TIMEOUT", message="Outbound YouTube request timed out", status_code=504)


@external_bp.route("/recycling-locator", methods=["GET"])
@token_required
def recycling_locator_proxy(current_user):
    """
    GET /api/v1/external/recycling-locator?query=<area>
    Recycling Facility Locator Proxy.
    """
    area_query = request.args.get("query", "").strip()
    api_key = os.getenv("RECYCLING_LOCATOR_API_KEY")

    if not api_key:
        return success_response(
            data={
                "facilities": [],
                "is_configured": False,
                "setup_guidance": "RECYCLING_LOCATOR_API_KEY is not configured in backend .env. Please configure a provider key to enable live locator results."
            },
            message="Recycling locator provider is unconfigured"
        )

    return success_response(data={"facilities": [], "is_configured": True})
