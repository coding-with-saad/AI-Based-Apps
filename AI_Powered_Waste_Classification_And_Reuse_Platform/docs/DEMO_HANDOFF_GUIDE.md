# GreenGuardian AI — University Handoff & Demo Guide

**Project Name**: GreenGuardian AI  
**Repository Location**: `D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform`  
**Target Platform**: Android (Flutter) + Python Flask REST API + MongoDB

---

## 🚀 1. Final Handoff Feature Status

### A. Completed Core Features
- **User Authentication**: Signup, Login, Profile, Logout with Werkzeug `pbkdf2:sha256` password hashing, expiring JWTs, and token revocation.
- **On-Device AI Classification**: TensorFlow Lite runner (`TfliteService`) pre-processing images to `224x224 RGB` normalized float32 values.
- **Curated Reuse Ideas & Match Score**: Deterministic Reuse Match Score engine considering material, tools, and skill level (distinct from CNN confidence).
- **Hazardous Waste Safety Guard**: Conservative safety checker forbidding hazardous DIY for batteries, chemicals, e-waste, and broken glass.
- **Personal Projects CRUD**: Full project lifecycle management (`in_progress`, `completed`).
- **Community Before/After Showcase**: Community feed, post submission, post report, and moderator approval workflow (`pending_moderation`).
- **Educational Eco Shopping**: Catalog of sustainable material alternatives with benefits, limitations, and end-of-life considerations.
- **External Proxies**: Server-side proxies for Brave Search API, YouTube Data API v3, and OpenStreetMap Overpass Locator.

---

## 🎬 2. Step-by-Step Live Demo Presentation Script (6 Minutes)

### Step 1: System Health & Server Launch (0:00 - 0:45)
- Open PowerShell, start MongoDB (`net start MongoDB`), and launch Flask REST API (`python backend/run.py`).
- Show `/api/v1/health` JSON response verifying `status: "healthy"` and database connectivity.

### Step 2: Mobile App Auth & Dashboard (0:45 - 2:00)
- Launch Flutter mobile app.
- Demonstrate Signup with validation handling (short password / invalid email).
- Complete user registration, inspect JWT token generation, and view Home dashboard displaying real user eco metrics.

### Step 3: AI Scanner & Image Classification (2:00 - 3:15)
- Open **Scan** tab, select a plastic bottle photo from gallery/camera.
- Preview image, trigger AI analysis, and inspect prediction result (e.g. `Plastic` with confidence score and model version `1.0.0`).

### Step 4: Upcycling Ideas & Deterministic Match Score (3:15 - 4:30)
- Tap **View Reuse Ideas** to view compatible projects (e.g. "Self-Watering Bottle Planter").
- Inspect transparent **Reuse Match Score** breakdown (Material: 40%, Tools: 30%, Skill: 30%).
- Demonstrate safety checker for hazardous items (Batteries / Broken Glass).

### Step 5: Personal Project CRUD & Community Showcase (4:30 - 5:30)
- Add project to **My Projects**, update status to `Completed`.
- Share project to **Community Showcase** (status defaults to `pending_moderation`).
- Demonstrate moderator review endpoint approving post to appear in public feed.

### Step 6: Automated Test Verification & Handoff Wrap-Up (5:30 - 6:00)
- Run `pytest backend/tests` (19 tests passed).
- Run `flutter analyze` (0 issues) and `flutter test` (6 tests passed).
- Conclude presentation.

---

## 📊 3. Automated Test Evidence Summary

- **Backend Pytest**:
  ```text
  ================ 19 passed in 7.06s ================
  ```
- **Flutter Static Analysis**:
  ```text
  Analyzing mobile...
  No issues found! (ran in 6.4s)
  ```
- **Flutter Unit & Widget Tests**:
  ```text
  00:11 +6: All tests passed!
  ```
