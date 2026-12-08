# Optional External Services Setup & Provider Specifications

GreenGuardian AI provides optional proxy endpoints for **Web Search**, **YouTube Tutorial Discovery**, and **Recycling Locator**.

---

## 1. Provider Configurations & Environment Keys (`backend/.env`)

All API keys remain strictly **server-side** in `backend/.env`.

```env
# Web Search Provider: Brave Search API (Replaces deprecated Google Custom Search)
BRAVE_SEARCH_API_KEY=your_brave_search_api_key_here

# Video Tutorials Provider: YouTube Data API v3
YOUTUBE_API_KEY=your_youtube_data_api_v3_key_here
```

---

## 2. Service Provider Details & Attribution

### A. Web Search (Brave Search API)
- **Provider**: Brave Software (`https://api.search.brave.com`)
- **Key Name**: `BRAVE_SEARCH_API_KEY`
- **Header**: `X-Subscription-Token`
- **Policy**: Selected because Google Custom Search JSON API is closed to new customers. If key is missing, endpoint returns setup guidance (`"is_configured": false`).

### B. Video Tutorials (YouTube Data API v3)
- **Provider**: Google Cloud Console (`https://console.cloud.google.com`)
- **Key Name**: `YOUTUBE_API_KEY`
- **Policy**: Serves upcycling DIY tutorial video links, titles, and thumbnails.

### C. Recycling Locator (OpenStreetMap Overpass API)
- **Provider**: OpenStreetMap Overpass API (`https://overpass-api.de/api/interpreter`)
- **API Key**: **None Required** (Free public geographic data service).
- **Usage Limits**: Max 2 requests per second; polite caching required.
- **Attribution Requirement**: Mandatory display of **`Data © OpenStreetMap contributors`** on map/location views.

---

## 3. Privacy & Zero-Fabrication Enforcement
- **Location Privacy**: Location permissions are requested only when the user explicitly opens the locator feature. Manual area text search is always supported.
- **Zero Fabrication**: If API keys are unconfigured, endpoints return explicit setup instructions rather than fabricating fake search results or fake opening hours.
