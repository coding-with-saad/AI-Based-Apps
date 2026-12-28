# GREEN GUARDIAN AI — FINAL PROJECT AUDIT & SUPERVISOR DEMO GUIDE

**Project Title**: GreenGuardian AI — AI-Powered Waste Classification & Reuse Platform  
**Target Platform**: Flutter Mobile (Android 11 / TECNO KG5k) + Python Flask REST API + MongoDB  
**Model Architecture**: Custom 4-Block CNN trained from scratch + TensorFlow Lite (LiteRT v3, 0.88 MB)  
**Date of Final Audit**: December 15, 2026  

---

## 1. PROJECT OVERVIEW

**GreenGuardian AI** is an end-to-end intelligent waste classification and upcycling reuse platform designed to promote sustainability and circular economy habits. The system integrates on-device artificial intelligence (TensorFlow Lite / LiteRT) to categorize waste images into 10 distinct material classes directly on the mobile device, avoiding cloud inference latency and preserving user privacy. A secure Python Flask backend backed by MongoDB manages user authentication, scan history, personal upcycling projects, community showcase posts, and environmental impact progress tracking.

---

## 2. COMPLETE SCREEN INVENTORY

| # | Screen Name | File Path | Actual Purpose |
| :---: | :--- | :--- | :--- |
| 1 | **Splash & Onboarding** | `mobile/lib/main.dart` | App startup, auto-login check, welcome landing |
| 2 | **Login Screen** | `mobile/lib/features/auth/login_screen.dart` | Student/user authentication via email & password |
| 3 | **Signup Screen** | `mobile/lib/features/auth/signup_screen.dart` | New user registration with username & password validation |
| 4 | **Main Shell (Bottom Nav)** | `mobile/lib/features/shell/main_shell.dart` | Persistent bottom navigation across 5 primary tabs |
| 5 | **Home / Eco Dashboard** | `mobile/lib/features/home/home_screen.dart` | Real sustainability metrics, eco points, badge progress |
| 6 | **Scan Landing** | `mobile/lib/features/scan/scan_landing_screen.dart` | Camera capture & gallery upload entry point |
| 7 | **Image Preview & AI Result** | `mobile/lib/features/scan/image_preview_screen.dart` | TFLite tensor classification, confidence, Top-2 chips, provisional safeguard |
| 8 | **Scan History** | `mobile/lib/features/scan/scan_history_view.dart` | Authenticated history of past waste scans with deletion |
| 9 | **Reuse Ideas** | `mobile/lib/features/explore/reuse_ideas_screen.dart` | Curated upcycling projects filtered by material category |
| 10 | **Project Details & DIY** | `mobile/lib/features/explore/idea_details_screen.dart` | Upcycling material breakdown, match score, safety notices |
| 11 | **Step-by-Step DIY Guide** | `mobile/lib/features/explore/diy_guide_screen.dart` | Instructional step cards for building upcycling crafts |
| 12 | **Explore Hub** | `mobile/lib/features/explore/explore_screen.dart` | Discovery grid linking web search, YouTube, safety, and shopping |
| 13 | **AI Web Search (Tavily)** | `mobile/lib/features/explore/explore_search_screen.dart` | Web search proxy for recycling guides and upcycling tips |
| 14 | **YouTube DIY Search** | `mobile/lib/features/explore/youtube_search_screen.dart` | Video tutorial discovery via YouTube Data API v3 |
| 15 | **Safety Checker** | `mobile/lib/features/explore/safety_checker_screen.dart` | Hazardous waste safety guide (batteries, chemicals, sharps) |
| 16 | **Eco Shopping Assistant** | `mobile/lib/features/explore/eco_shopping_screen.dart` | Sustainable product alternatives & durability analysis |
| 17 | **Community Showcase Feed** | `mobile/lib/features/community/community_feed_screen.dart` | Public before/after upcycling feed with reporting |
| 18 | **Create Showcase Post** | `mobile/lib/features/community/create_post_screen.dart` | Submission form for community moderation review |
| 19 | **Projects Screen (Tabs)** | `mobile/lib/features/projects/projects_screen.dart` | Unified container for Scan History, In Progress, and Completed |
| 20 | **Project List & CRUD** | `mobile/lib/features/projects/project_list_view.dart` | Create, read, update status, edit, and delete personal projects |
| 21 | **Profile & Settings** | `mobile/lib/features/profile/profile_screen.dart` | User account details, eco points, and secure logout |

---

## 3. SCREEN-BY-SCREEN USAGE INSTRUCTIONS

1. **Login / Signup**: Enter your credentials or create a new account. The app securely saves your JWT token locally and restores your session on restart.
2. **Dashboard**: View your total scans, active/completed upcycling projects, estimated diverted waste in kg, eco points, and unlocked achievement badges. Pull down to refresh.
3. **AI Waste Scanner**: Tap the **Scan** tab ➔ Choose **Capture Photo** or **Upload from Gallery** ➔ Tap **Analyze Waste with AI** to execute on-device TFLite inference.
4. **Classification & Confirmation**: Review the predicted category and match percentage. If confidence is below 60% (provisional/uncertain), select the correct material category from the dropdown menu.
5. **Upcycling Ideas**: Tap **Explore Upcycling Ideas** to view matched DIY crafts, check safety notices, and start step-by-step guides.
6. **My Projects**: Switch to the **Projects** tab to view your **Scan History**, **In Progress** projects, and **Completed** projects. Create new projects, update status, edit notes, or delete entries.
7. **Explore Hub**: Access AI Web Search (Tavily), YouTube DIY Tutorials, Hazardous Safety Checker, Eco Shopping, and Community Showcase.

---

## 4. FEATURE WORKING-STATUS TABLE

| Feature / Module | Status Classification | Verification Evidence |
| :--- | :---: | :--- |
| **User Authentication & JWT** | **`WORKING`** | Pytest `test_auth.py` passed; secure storage & auto-login verified. |
| **Home Eco Dashboard** | **`WORKING`** | Connected to `GET /api/v1/eco-progress`; real DB counts. |
| **Camera & Gallery Picker** | **`WORKING`** | `image_picker` integration verified on Android devices. |
| **On-Device TFLite Inference** | **`WORKING`** | LiteRT `Interpreter.fromBuffer()` verified (0.88 MB Model v3). |
| **Provisional Low-Confidence Guard** | **`WORKING`** | Prompts manual confirmation when confidence < 60%. |
| **Scan History Persistence** | **`WORKING`** | `GET/DELETE /api/v1/scans` with MongoDB and ownership checks. |
| **Upcycling Projects CRUD** | **`WORKING`** | `GET/POST/PUT/DELETE /api/v1/projects` fully functional. |
| **Reuse Ideas & DIY Guides** | **`WORKING`** | Material category filtering and step-by-step guide cards. |
| **Safety Checker & Shopping** | **`WORKING`** | Backend guidelines and shopping alternatives catalogs. |
| **Community Showcase** | **`WORKING`** | Public feed submission, approval status, and reporting. |
| **Recycling Locator** | **`WORKING`** | OpenStreetMap Overpass API proxy (`Data © OpenStreetMap contributors`). |
| **AI Web Search (Tavily)** | **`PARTIALLY WORKING`** | Backend proxy ready; requires valid `TAVILY_API_KEY` in `backend/.env`. |
| **YouTube DIY Video Search** | **`PARTIALLY WORKING`** | Backend proxy ready; requires valid `YOUTUBE_API_KEY` in `backend/.env`. |

---

## 5. TAVILY API ERROR INVESTIGATION & SOLUTION (STATUS 432 / 502)

- **Issue Observed**: The AI Web Search screen returns `ApiError(code: EXTERNAL_API_ERROR, message: Tavily Search API returned status 432, status: 502)`.
- **Root Cause Analysis**: 
  - Status `432` is an upstream error returned by the Tavily AI search gateway when an API key is malformed, expired, inactive, or associated with a depleted/unpaid quota tier.
  - When the Flask backend (`backend/app/routes/external_services.py`) receives a non-200 HTTP status code from Tavily, it correctly wraps and returns status `502` (`EXTERNAL_API_ERROR`) to protect the mobile client from crashing.
- **Solution / Action Required**:
  1. Generate or verify a valid, active API key from your [Tavily AI Dashboard](https://tavily.com).
  2. Open `backend/.env` and ensure the key is correctly set:
     ```env
     TAVILY_API_KEY=tvly-your_valid_active_key_here
     ```
  3. Restart the Flask backend server:
     ```powershell
     backend/venv/Scripts/python backend/run.py
     ```
  4. If you do not have an active Tavily subscription, the app will continue to run safely without crashing by displaying the unconfigured guidance card.

---

## 6. AI CLASSIFICATION AUDIT

- **Model Asset**: `mobile/assets/models/garbage_classifier.tflite` (923,776 bytes / ~0.88 MB, SHA-256: `9033f70bd6e21a047e0c74323a6c86dad7af3bc4210183de9d92f19477a85c18`).
- **Tensor Specifications**: Input `[1, 224, 224, 3]` float32 normalized to `[0.0, 1.0]`, Output `[1, 10]` float32 softmax probabilities.
- **Labels Order**: Exact 10-class alphabetical order (`Batteries`, `Cardboard`, `Clothes`, `Glass`, `Metal`, `Mixed Trash`, `Organic`, `Paper`, `Plastic`, `Shoes`).
- **Accuracy Metrics**: Model v3 evaluated on 2,339 untouched test images: Top-1 Accuracy **80.59%**, Top-2 Accuracy **91.71%**, Macro F1 **0.7732**, Glass Recall **66.34%**.
- **Glass vs. Batteries Confusion Resolution**: Resolved via the **Provisional Low-Confidence Guard (< 60%)**, which ensures that ambiguous or transparent items require explicit user material confirmation before proceeding.

---

## 7. OTHER API AND BACKEND INTEGRATION STATUS

- **Flask Backend & Pytest**: `19 / 19 Pytest test cases passed` (`backend/tests/`).
- **MongoDB Persistence**: PyMongo connection verified with 2s timeout. Full CRUD isolation enforced on users, scans, projects, and community posts.
- **Android Networking**: Configured with `android:usesCleartextTraffic="true"` and ADB reverse (`adb reverse tcp:5000 tcp:5000`) resolving to `http://127.0.0.1:5000/api/v1`.

---

## 8. BEST 3–5 SCREENS FOR SUPERVISOR DEMONSTRATION

To deliver a powerful, professional, 3–5 minute demonstration without risking edge-case errors, focus exclusively on these 4 core screens:

1. **Home Eco Dashboard (`home_screen.dart`)**: Shows real user statistics, eco points, and achievement badges computed from stored database records.
2. **AI Waste Scanner & Preview (`image_preview_screen.dart`)**: Demonstrates real on-device TFLite inference, confidence match percentage, and the provisional low-confidence confirmation workflow.
3. **Upcycling Reuse Ideas & DIY Guide (`reuse_ideas_screen.dart`, `diy_guide_screen.dart`)**: Shows material category filtering and step-by-step DIY upcycling instructions.
4. **My Projects CRUD (`projects_screen.dart`)**: Demonstrates creating, editing, completing, and deleting personal upcycling projects with real MongoDB persistence.

---

## 9. EXACT 3–5 MINUTE DEMO SEQUENCE

- **0:00 – 0:45 (Introduction & Login)**: Launch app on phone ➔ Sign in with student account ➔ Land on Home Dashboard.
- **0:45 – 1:45 (AI Waste Scanner)**: Tap Scan ➔ Capture photo of a plastic bottle or paper item ➔ Tap "Analyze Waste with AI" ➔ View real-time TFLite classification result and confidence %.
- **1:45 – 2:45 (Reuse Ideas & DIY)**: Tap "Explore Upcycling Ideas" ➔ Select a DIY project ➔ Open step-by-step DIY guide.
- **2:45 – 3:45 (My Projects & Scan History)**: Open Projects tab ➔ Create a new project or mark an in-progress project as Completed ➔ Switch to Scan History tab to view past classifications.
- **3:45 – 4:00 (Conclusion & Q&A)**: Summarize architecture (local TFLite + Flask + MongoDB) and invite questions.

---

## 10. READY-TO-SPEAK PRESENTATION SCRIPT

> *"Good morning, instructor and panel. Today, we are presenting **GreenGuardian AI**, an end-to-end intelligent waste classification and upcycling reuse platform.*
>
> *Traditional recycling apps rely entirely on slow, privacy-invasive cloud APIs. GreenGuardian AI solves this by embedding an optimized TensorFlow Lite custom convolutional neural network directly on the mobile device, delivering real-time, on-device image classification with zero cloud latency.*
>
> *When a user captures a waste item, our app pre-processes the image into a float32 tensor and runs on-device inference against 10 material classes. If confidence is high, it immediately suggests curated upcycling projects. If confidence is low or the object is ambiguous, our provisional safety guard prompts the user for manual material confirmation.*
>
> *All user data, scan history, and personal upcycling projects are securely synchronized with a Python Flask REST API backend backed by MongoDB, featuring JWT authentication and strict server-side data isolation.*
>
> *Let us now demonstrate the live application running on our Android device..."*

---

## 11. IMPORTANT TECHNICAL CONCEPTS EXPLAINED SIMPLY

- **On-Device AI (TensorFlow Lite / LiteRT)**: Instead of sending user photos to a remote cloud server, our model runs directly on the phone's CPU/GPU. This ensures instant results, zero internet requirement during classification, and complete data privacy.
- **Custom CNN from Scratch**: Trained on 15,515 environmental waste images across 10 categories, achieving 80.59% accuracy and 91.71% Top-2 accuracy in an ultra-compact 0.88 MB binary.
- **Provisional Confidence Guard**: Neural networks use Softmax to output probabilities summing to 1.0. When an unfamiliar or transparent object is scanned, our app detects low confidence (< 60%) and requires human verification, preventing false classifications.
- **Backend & Database Security**: User passwords are securely hashed using Werkzeug `pbkdf2:sha256`. Authenticated routes use expiring JWT tokens, and database queries enforce strict user ownership checks (`403 Forbidden`).

---

## 12. POSSIBLE SUPERVISOR QUESTIONS WITH ANSWERS

1. **Q: Why did you train a custom CNN from scratch instead of using a pretrained ResNet or MobileNet?**
   *A*: Training a lightweight custom CNN from scratch allowed us to tailor the network specifically to our 10 target waste categories, keeping the model binary extremely compact (0.88 MB) while maintaining 80.59% test accuracy and ensuring instant on-device execution on budget Android hardware.
2. **Q: How do you handle unknown or unsupported objects that aren't in your 10 training classes?**
   *A*: Because closed-set softmax classifiers always output one of the trained classes, we implemented a provisional low-confidence threshold (< 60%). When confidence is low, the app alerts the user and requests manual material confirmation instead of displaying false certainty.
3. **Q: How is user data secured across the mobile app and backend?**
   *A*: Passwords are hashed with Werkzeug `pbkdf2:sha256`, API requests require expiring JWT Bearer tokens, and MongoDB queries enforce server-side ownership checks so users can only access their own scans and projects.

---

## 13. KNOWN LIMITATIONS & HONEST EXPLANATIONS

- **Open-World Object Detection**: As a closed-set 10-class classifier, the model cannot automatically identify thousands of everyday objects outside its training domain. This is mitigated by our uncertainty threshold and manual confirmation workflow.
- **External API Keys**: Live web search (Tavily) and YouTube video search require valid API keys in `backend/.env`. If omitted, the app gracefully displays clean setup guidance cards without crashing.

---

## 14. FINAL SUBMISSION CHECKLIST

- [x] Backend Pytest Suite: 19 / 19 passed (`backend/tests/`).
- [x] Flutter Static Analyzer: `flutter analyze` ➔ No issues found!
- [x] Flutter Test Suite: `flutter test` ➔ 7 / 7 passed (`mobile/test/`).
- [x] Android ARM64 Debug APK: Built successfully (`mobile/build/app/outputs/flutter-apk/app-debug.apk`, ~100 MB).
- [x] Database & Backend Connectivity: Verified via Pytest and local service checks.

---

## 15. EXACT COMMANDS NEEDED TO RUN THE BACKEND AND FLUTTER APP

1. **Start MongoDB**:
   ```powershell
   net start MongoDB
   ```
2. **Start Flask REST API Server**:
   ```powershell
   cd "D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform"
   backend/venv/Scripts/python backend/run.py
   ```
3. **Configure ADB Port Forwarding**:
   ```powershell
   adb reverse tcp:5000 tcp:5000
   ```
4. **Run Mobile App on Physical TECNO KG5k Device**:
   ```powershell
   cd "D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform\mobile"
   flutter run -d 080293722H001551
   ```

---
*Report successfully generated and saved to: `D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform\GreenGuardian_AI_Final_Audit_and_Supervisor_Demo.md`*


& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse --list
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:5000 tcp:5000
