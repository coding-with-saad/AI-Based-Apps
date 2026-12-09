# 🌱 GreenGuardian AI
### AI-Powered Waste Classification & Upcycling Reuse Platform

**GreenGuardian AI** is a university App Lab environmental mobile application engineered using **Flutter (Dart)**, a **Python Flask REST API**, **MongoDB**, and a **custom-trained TensorFlow Lite Convolutional Neural Network (CNN)** for on-device waste classification and upcycling project discovery.

---

## 📁 Repository Structure

```
D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform\
├── .env.example              # Environment variables template (placeholders only)
├── .gitignore                # Git ignore rules (secrets, venvs, checkpoints, uploads)
├── GEMINI.md                 # Master instructions & project policy
├── readme.md                 # Project overview & university setup guide
├── ai/                       # AI Pipeline & Model Training Directory
│   ├── audit_dataset.py      # Dataset auditing & MD5 duplicate detection script
│   ├── create_manifests.py   # Stratified 70/15/15 dataset split manifest generator
│   ├── train_cnn.py          # Custom Keras CNN training pipeline (no transfer learning)
│   ├── export_tflite.py      # Float32 TFLite export & tensor validation script
│   ├── COLAB_INSTRUCTIONS.md # Google Colab GPU training & model transfer guide
│   └── reports/              # [Ignored] Audited dataset JSON manifests & reports
├── backend/                  # Flask REST API Server & MongoDB Models
│   ├── app/                  # Application factory, routes, models, middleware
│   │   ├── config.py         # Config loader (.env handling)
│   │   ├── database.py       # PyMongo connection manager & 2s health ping
│   │   ├── routes/           # Auth, Scans, Projects, Reuse, Community, Safety, Shopping, External
│   │   └── utils/            # Standard JSON envelopes, validation, log secret redactor
│   ├── uploads/              # Local server disk storage for user uploads
│   ├── tests/                # Pytest automated test suite (19 test cases)
│   ├── requirements.txt      # Python dependencies
│   └── run.py                # Flask server entry point
├── mobile/                   # Flutter Mobile Application (Android Target)
│   ├── lib/                  # Application source code
│   │   ├── core/             # Config, theme tokens, ApiClient, TfliteService, widgets
│   │   ├── features/         # Auth, Home, Scan, Explore, Projects, Profile, Community
│   │   └── providers/        # AuthProvider, ThemeProvider
│   ├── test/                 # Flutter unit & widget tests (6 test cases)
│   ├── android/              # Native Android wrapper configuration (SDK 36)
│   └── pubspec.yaml          # Flutter package configuration
├── docs/                     # Documentation Directory
│   ├── API_CONTRACT.md       # REST API specification
│   ├── DATASET_NOTICE.md     # Read-only dataset policy notice
│   ├── SCREEN_UX_SPECIFICATIONS.md # Complete UI/UX screen specifications
│   ├── SECURITY_PERFORMANCE_REVIEW.md # Security audit & performance findings
│   ├── EXTERNAL_SERVICES_SETUP.md # Brave Search & YouTube API setup guide
│   ├── NETWORK_DEVICE_SETUP.md    # Device networking & Firewall setup
│   ├── FEEDBACK_REVIEW_POLICY.md  # Human feedback review policy
│   ├── FINAL_ACCEPTANCE_CHECKLIST.md # Final acceptance matrix
│   └── DEMO_HANDOFF_GUIDE.md # 5-8 minute presentation demo script
└── garbage_classification/   # [READ-ONLY] Raw waste dataset (15,515 images)
```

---

## 🛠️ Technology Stack

- **Mobile Application**: Flutter 3.50.1 (Dart 3.14.0)
- **Backend API**: Python 3.13 + Flask REST API (`/api/v1`)
- **Database**: MongoDB v8.3.1 (via PyMongo)
- **AI Classification**: Custom CNN (Keras/TensorFlow) trained from scratch & exported to on-device TFLite (`garbage_classifier.tflite`)
- **Authentication**: JWT (JSON Web Tokens) with Werkzeug password hashing
- **Test Frameworks**: Pytest (Backend) & Flutter Test (Mobile)

---

## ⚡ Setup & Run Instructions (Windows Environment)

### 1. MongoDB Setup
Ensure MongoDB service is running on your machine:
```powershell
net start MongoDB
```

### 2. Backend Flask API Setup
1. Navigate to the project root and set up the Python virtual environment:
   ```powershell
   cd "D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform"
   python -m venv backend/venv
   .\backend\venv\Scripts\pip install -r backend/requirements.txt
   ```
2. Copy `.env.example` to `.env` in the backend or project root:
   ```powershell
   cp .env.example .env
   ```
3. Run the Flask REST API server:
   ```powershell
   .\backend\venv\Scripts\python backend/run.py
   ```
   *Server starts at `http://0.0.0.0:5000/api/v1`*

4. Run Backend Tests:
   ```powershell
   .\backend\venv\Scripts\pytest backend/tests
   ```

### 3. Flutter Mobile Application Setup
1. Navigate to the `mobile/` directory:
   ```powershell
   cd "D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform\mobile"
   flutter pub get
   ```
2. Run Flutter Static Analyzer & Tests:
   ```powershell
   flutter analyze
   flutter test
   ```
3. Run App on Connected Android Device or Emulator:
   ```powershell
   flutter run
   ```

---

## 🔒 Security & Privacy Features

- **Secret Protection**: Zero API keys or secrets committed to Git repository.
- **Server-Side Ownership Checks**: `403 Forbidden` enforced when users attempt to edit/delete other users' projects, scans, or posts.
- **Log Secret Redactor**: Password hashes and Bearer JWTs automatically redacted from server logs.
- **Safe Upload Handling**: File size limited to 5 MB, filename sanitization prevents path traversal, and image binaries stored on disk rather than inside MongoDB.

---

## 🎬 5–8 Minute University Presentation Demo Sequence

1. **Intro & Value Proposition (1 min)**:
   - Introduce GreenGuardian AI: Solving waste confusion through custom AI classification, upcycling recommendations, and community project sharing.
2. **User Registration & Auth (1 min)**:
   - Launch app, navigate to Signup, demonstrate real validation rules, password hashing, and JWT issuance.
3. **AI Waste Classification (1.5 min)**:
   - Navigate to Scan tab, select a sample waste image (e.g. plastic bottle), showcase TFLite inference result with confidence percentage.
4. **Smart Reuse Recommendations & Match Score (1.5 min)**:
   - View recommended upcycling projects for detected category. Showcase transparent Reuse Match Score breakdown (materials, tools, difficulty).
   - Demonstrate safety notice for hazardous waste (batteries).
5. **Project CRUD & Community Showcase (1.5 min)**:
   - Create upcycling project, update status to Completed, share to Community Showcase, and demonstrate moderator approval pipeline.
6. **Wrap Up & Q&A (0.5 min)**:
   - Summarize test coverage (**19 backend pytest cases**, **6 Flutter tests**, **0 analyzer issues**).
