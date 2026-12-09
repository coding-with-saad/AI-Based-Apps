# GreenGuardian AI — Security & Performance Review

This document contains the security vulnerability assessment, performance optimization review, and risk mitigation summary for the GreenGuardian AI platform.

---

## 🔒 1. Security Audit Findings

### A. Secret Leakage & Environment Security
- **`.env` Exclusion**: `.env` and local key files are strictly listed in [`.gitignore`](../.gitignore). No production secrets, JWT keys, or database credentials are committed to version control.
- **Environment Placeholders**: Placeholder configuration template provided in [`.env.example`](../.env.example).
- **Backend-Only Key Isolation**: All external API keys (`BRAVE_SEARCH_API_KEY`, `YOUTUBE_API_KEY`) reside exclusively in server-side environment variables and are never exposed to Flutter client bundles.

### B. Authentication & Password Security
- **Password Hashing**: Passwords hashed using Werkzeug's `pbkdf2:sha256` hashing algorithm. Password hashes are excluded from profile API responses and user serialization.
- **JWT Expiration & Revocation**: Tokens signed using `HS256` with expiration enforced via `JWT_EXPIRATION_HOURS`. Token revocation (`logout`) invalidates active JWTs upon explicit user sign-out.

### C. Authorization & Ownership Checks
- **Resource Access Control**: Protected endpoints (`DELETE /api/v1/scans/<id>`, `PUT /api/v1/projects/<id>`, `DELETE /api/v1/projects/<id>`, `DELETE /api/v1/community/posts/<id>`) enforce strict server-side ownership (`403 Forbidden` returned if `user_id != token.user_id`).
- **Verified Unit Tests**: Covered in `backend/tests/test_projects_history.py` and `test_community.py`.

### D. Upload Security & Path Traversal Guard
- **Size Limit**: Enforced max content length of **5 MB** (`MAX_CONTENT_LENGTH = 5242880`).
- **Extension & MIME Validation**: Strict whitelist validation (`png`, `jpg`, `jpeg`, `webp`).
- **Filename Sanitization**: Uploaded files renamed to collision-proof `<timestamp>_<hash>.<ext>` paths, preventing directory traversal attacks (e.g. `../../etc/passwd`).

### E. Rate Limiting & DoS Protection
- **Login Rate Limiter**: IP-based sliding window rate limiter (`is_rate_limited`) restricts excessive failed authentication attempts (`429 Too Many Requests`).
- **Feedback Rate Limiter**: User-based window rate limiter prevents submission spam on model feedback endpoints.

---

## ⚡ 2. Performance Audit Findings

### A. Database Indexing & Payload Optimization
- **MongoDB Indexing**: Indexes created on `users` (`username`, `email`), `scans` (`user_id`, `scanned_at`), `projects` (`user_id`, `status`), `eco_progress` (`user_id`), `community_posts` (`created_at`).
- **BLOB Exclusion**: Uploaded user images are stored on disk in `backend/uploads/` rather than binary BLOBs inside MongoDB documents, keeping query payloads lightweight.

### B. Network & Timeout Resilience
- **Flutter Request Timeout**: 10-second request timeout (`EnvConfig.requestTimeout`) prevents infinite UI hangs during poor network connectivity.
- **PyMongo Server Selection Timeout**: 2-second timeout (`serverSelectionTimeoutMS=2000`) ensures non-blocking app startup and health checks if MongoDB is offline.

---

## 🛡️ 3. Residual Risks & Recommendations
1. **JWT Revocation Storage**: Active revoked tokens are currently stored in server memory (`REVOKED_TOKENS`). For multi-instance production deployment, transition token blacklist to Redis or MongoDB index with TTL expiration.
2. **Production CORS**: Development CORS currently allows `*` origins. In production deployment, restrict allowed CORS origins to specific mobile app domains/schemes.
