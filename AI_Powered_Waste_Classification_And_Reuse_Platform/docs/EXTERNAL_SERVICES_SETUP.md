# Optional External Services Setup Guide

GreenGuardian AI includes optional proxies for **Web Search**, **YouTube Tutorial Discovery**, and **Recycling Locator**.

---

## 🔑 Backend Environment Variables Setup (`backend/.env`)

All API keys must remain strictly server-side in `backend/.env`.

```env
# Google Custom Search API Key & Search Engine ID
WEB_SEARCH_API_KEY=your_google_custom_search_api_key_here

# YouTube Data API v3 Key
YOUTUBE_API_KEY=your_youtube_data_api_key_here

# Recycling Facility Provider Key
RECYCLING_LOCATOR_API_KEY=your_recycling_provider_key_here
```

---

## 📜 Provider Policies & Privacy
1. **Never Fabricate Data**: If keys are unconfigured, endpoints return an unconfigured status with setup guidance.
2. **Location Privacy**: Location permissions are requested only when the user explicitly opens the locator feature. Manual area text search is always available.
