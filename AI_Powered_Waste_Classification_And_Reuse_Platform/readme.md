# 🌱 GreenGuardian AI
### AI-Powered Waste Classification & Reuse Platform

GreenGuardian AI is a university App Lab environmental mobile application built using **Flutter**, a **Python Flask REST API**, **MongoDB**, and an **independently trained custom TensorFlow Lite CNN model** for on-device waste classification.

---

## 📁 Repository Structure

```
.
├── garbage_classification/    # [READ-ONLY] Raw waste dataset (13,390 images)
├── backend/                  # Flask REST API server & MongoDB models
│   └── uploads/              # Local disk storage for uploaded user images
├── ai/                       # Custom CNN training scripts & Google Colab notebook
├── docs/                     # Architecture, API Contracts & Documentation
│   ├── API_CONTRACT.md       # Full API contract specification
│   └── DATASET_NOTICE.md     # Read-only dataset policy
├── lib/                      # Flutter mobile app source code
├── android/                  # Native Android wrapper configuration
├── ios/                      # Native iOS wrapper configuration
├── .env.example              # Environment variables template
├── pubspec.yaml              # Flutter dependencies configuration
└── GEMINI.md                 # Project master instructions & guidelines
```

---

## 🛠️ Technology Stack

- **Mobile Application**: Flutter / Dart (Android Target)
- **Backend API**: Python 3.13 + Flask REST API
- **Database**: MongoDB (via PyMongo)
- **AI Classification**: Custom CNN (Keras/TensorFlow) trained from scratch & exported to on-device TFLite
- **Authentication**: JWT (JSON Web Tokens) with Werkzeug password hashing

---

## ⚡ Quick Start & Prerequisites

### 1. Environment Variables Setup
Copy `.env.example` to `.env` inside `backend/` or project root:
```bash
cp .env.example .env
```

### 2. Dataset Policy
The `garbage_classification/` directory is strictly **READ-ONLY**. Do not rename, move, or modify any files in this folder.

### 3. API Contract Documentation
See [`docs/API_CONTRACT.md`](docs/API_CONTRACT.md) for full endpoint specifications, response envelopes, and database indexes.
