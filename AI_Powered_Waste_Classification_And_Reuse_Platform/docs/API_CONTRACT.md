# GreenGuardian AI — API Contract Specification

**Version**: `v1`  
**Base URL**: `http://<HOST>:<PORT>/api/v1`  
**Protocol**: REST / HTTP JSON  
**Auth Mechanism**: Bearer JWT (`Authorization: Bearer <token>`)

---

## 1. Response Envelopes

### Success Envelope
```json
{
  "success": true,
  "message": "Operation completed successfully",
  "data": { ... }
}
```

### Paginated Success Envelope
```json
{
  "success": true,
  "message": "Resource list retrieved",
  "data": [ ... ],
  "pagination": {
    "page": 1,
    "limit": 10,
    "total_records": 42,
    "total_pages": 5,
    "has_next": true,
    "has_prev": false
  }
}
```

### Error Envelope
```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "Invalid or expired authentication token",
    "details": null
  }
}
```

---

## 2. Status Codes & Error Codes

- `200 OK`: Request succeeded.
- `201 Created`: Resource successfully created.
- `400 Bad Request` (`INVALID_INPUT`): Invalid JSON body or missing required field.
- `401 Unauthorized` (`UNAUTHORIZED`): Missing, invalid, or expired JWT token.
- `403 Forbidden` (`FORBIDDEN`): User does not own the requested resource.
- `404 Not Found` (`NOT_FOUND`): Resource does not exist.
- `413 Payload Too Large` (`FILE_TOO_LARGE`): Upload exceeds 5MB size limit.
- `422 Unprocessable Entity` (`INVALID_FILE_TYPE`): Upload is not JPEG, PNG, or WEBP.
- `500 Internal Server Error` (`SERVER_ERROR`): Server error.

---

## 3. Image Storage Rules

- Images are stored on disk under `backend/uploads/{scans,projects,community}/`.
- MongoDB stores relative file URL paths (`/uploads/scans/<filename>.jpg`).
- Binary image data is **never** stored inside MongoDB documents.

---

## 4. Endpoints Overview

### Auth (`/api/v1/auth`)
- `POST /api/v1/auth/signup` - Register user
- `POST /api/v1/auth/login` - Authenticate user & issue JWT
- `GET /api/v1/auth/me` - Fetch logged-in user profile

### Scans (`/api/v1/scans`)
- `POST /api/v1/scans` - Create scan record with image upload
- `GET /api/v1/scans` - User scan history (Paginated)
- `DELETE /api/v1/scans/<scan_id>` - Delete scan entry (Owner only)

### Reuse Ideas (`/api/v1/reuse-ideas`)
- `GET /api/v1/reuse-ideas` - List ideas (filter by category, difficulty)
- `GET /api/v1/reuse-ideas/<idea_id>` - Get DIY instructions & safety warnings
- `POST /api/v1/reuse-ideas/match-score` - Calculate explainable match score

### Projects (`/api/v1/projects`)
- `POST /api/v1/projects` - Create personal upcycling project
- `GET /api/v1/projects` - User projects list
- `PUT /api/v1/projects/<project_id>` - Update project status/after image
- `DELETE /api/v1/projects/<project_id>` - Delete project

### Eco Progress (`/api/v1/eco-progress`)
- `GET /api/v1/eco-progress` - User eco metrics, scans, & badges

### Model Feedback (`/api/v1/model-feedback`)
- `POST /api/v1/model-feedback` - Submit AI prediction correction

### Community (`/api/v1/community`)
- `GET /api/v1/community/posts` - Community showcase feed
- `POST /api/v1/community/posts` - Share project to community
- `POST /api/v1/community/posts/<post_id>/report` - Report post for moderation

### Safety & Shopping (`/api/v1/safety` & `/api/v1/eco-shopping`)
- `GET /api/v1/safety/guidelines` - Hazardous waste safety rules
- `GET /api/v1/eco-shopping/items` - Sustainable eco alternative suggestions

### Optional External Services `[OPTIONAL]`
- `GET /api/v1/external/search` - Web search proxy
- `GET /api/v1/external/youtube` - YouTube tutorial discovery proxy
- `GET /api/v1/external/recycling-locator` - Recycling center locator proxy
