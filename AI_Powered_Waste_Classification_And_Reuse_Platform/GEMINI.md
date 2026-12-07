# GreenGuardian AI — Master Instructions for Android Studio Gemini Agent

## 1. Fixed workspace paths
Project root:
`D:\Andriod Project\AI-Powered Waste Classification & Reuse Platform`

Original extracted dataset:
`D:\Andriod Project\AI-Powered Waste Classification & Reuse Platform\garbage_classification`

The dataset directory is READ-ONLY. Never rename, move, delete, overwrite, re-extract over, reorganize, or bulk-edit any original dataset file. Do not copy the dataset into Git. All generated code, scripts, reports, notebooks, model artifacts and documentation must remain under the project root unless the user explicitly approves otherwise.

## 2. Product goal
Build GreenGuardian AI as a complete, demonstrable university App Lab project—not a static UI prototype. It must have a polished Flutter Android app, working Flask backend, MongoDB persistence, an independently trained custom waste classifier, on-device TensorFlow Lite inference, and working end-to-end user flows.

Prioritize a stable, testable core before optional integrations. Never claim a feature is complete unless it is implemented and tested.

## 3. Fixed technology decisions
- Mobile: Flutter + Dart; develop and test on Android in Android Studio. Keep app code cross-platform for future iOS.
- Backend: Python + Flask REST API.
- Database: MongoDB using PyMongo. Flutter must NEVER connect directly to MongoDB.
- Auth: password hashing, expiring JWT, protected routes, input validation and per-user ownership checks.
- Waste AI: custom CNN trained from random initialization. NO pretrained weights, NO transfer learning, NO LLM API for image classification.
- Inference: TensorFlow Lite on device.
- Training: reproducible Python scripts plus a Google Colab notebook. Prefer Colab GPU. Do not assume the Windows laptop's NVIDIA 940MX supports the selected TensorFlow CUDA stack. Never start lengthy training without user approval.
- External search/YouTube/location integrations are optional and must be called through backend services. Secrets remain server-side.
- No fabricated search results, recycling locations, opening hours, accepted materials, environmental savings or model metrics.

## 4. Dataset and label policy
Audit actual directory names and counts before mapping. Planned 10 app labels:
1. Paper
2. Cardboard
3. Organic
4. Metal
5. Plastic
6. Glass
7. Clothes
8. Shoes
9. Batteries
10. Mixed Trash

Map actual source folders explicitly. Merge glass variants only in preprocessing metadata/mapping; never alter source folders. Detect corrupt images, duplicates, class imbalance, image dimensions and potential split leakage. Suggested stratified split: 70/15/15, fixed seed, duplicate-aware. Never invent a missing class or image count. If a target category is not represented adequately, stop and present options; do not silently fabricate training data. Inspect dataset license and avoid redistributing raw images.

## 5. Required product scope
- Splash/onboarding, signup, login, logout, profile
- Home dashboard and bottom navigation: Home, Scan, Explore, Projects, Profile
- Camera/gallery image selection, preview and validation
- On-device CNN/TFLite prediction with confidence and uncertain/unsupported state
- Scan result detail and scan history
- Curated material-compatible reuse ideas
- Explainable Reuse Match Score (distinct from CNN confidence)
- DIY guides with safety warnings
- Personal projects CRUD
- Eco progress/challenges based only on real user actions
- AI model feedback/correction with human review; never auto-retrain from unverified labels
- Before/After community showcase, reporting and moderation
- Educational Eco Shopping Assistant (not checkout/payment)
- Safety guidance for batteries, broken glass, sharp objects, chemicals, e-waste and unknown waste
- Optional web search, YouTube discovery and recycling locator only after core features are stable

## 6. UI/UX quality bar
Create a coherent, premium-feeling, modern environmental product—not a generic template.
- Visual direction: calm forest/emerald green with warm off-white surfaces, restrained accent colors, strong typography, generous spacing, consistent rounded cards and clear hierarchy.
- English UI. Professional, clean, friendly and credible; avoid excessive gradients, neon green, random icons, clutter and oversized empty cards.
- Establish design tokens: colors, typography scale, spacing scale, radii, elevation, icon sizing and component states.
- Responsive layouts for common Android phone sizes; respect SafeArea, keyboard, system bars and accessibility text scaling.
- Every screen needs meaningful loading, empty, error, success and disabled states where applicable.
- Consistent components: buttons, fields, cards, chips, app bars, bottom navigation, dialogs, snackbars, skeleton/loading indicators.
- Do not use fake metrics, fake user names, fake AI outputs or decorative controls that do nothing.
- Before finalizing a screen, run it on emulator or physical device, inspect screenshot, identify visual defects and refine it.

## 7. API and data integrity
- Define API contracts before independently implementing client and server.
- Use a consistent JSON envelope/error format and versioned `/api/v1` routes.
- Configure backend base URL per environment. Never hardcode localhost for a physical phone. Document Android emulator host mapping and LAN IP configuration for a real phone.
- Add timeouts, safe retries only where appropriate, pagination for feeds/history, and useful user-facing errors.
- Validate all input on backend even if Flutter validates too.
- Enforce authentication and ownership server-side.
- Use indexes and appropriate MongoDB document sizes. Store uploaded images in a suitable file/object storage strategy, not large binary blobs in MongoDB documents.

## 8. Security and privacy
- Keep secrets out of source code, Flutter assets and Git. Provide `.env.example` with placeholders only.
- Never log passwords, JWTs, API keys or private image URLs.
- Limit upload size and validate MIME/content, not filename alone.
- Apply safe CORS, rate limits to sensitive endpoints and secure password/token handling.
- Ask location permission only when user invokes the locator; provide manual area search.
- Do not expose private contact details or exact location in public community posts by default.

## 9. Agent workflow — mandatory
1. Read this file before every phase.
2. Inspect current files before editing; preserve existing work.
3. Work on ONLY the numbered prompt currently supplied.
4. Before changes, state a short plan, files to change, assumptions and risks.
5. Use the IDE terminal and Android Studio tools when useful, but ask before destructive commands, global environment changes, paid services, cloud resource creation or long training.
6. Never run broad delete/clean commands without explicit approval.
7. Never overwrite a user file without inspecting it and explaining why.
8. Implement the smallest complete vertical slice; avoid placeholder-only work.
9. Run relevant formatter, analyzer, tests and build. Report exact commands and actual results.
10. If a test cannot run, say NOT RUN and explain why; never report it as passed.
11. After each phase, summarize changed files, commands, test outcomes, blockers and next prompt. Then STOP and wait.
12. If blocked by missing credentials, device, dataset category or service, implement a clean interface and setup guide; do not fake success.
13. Explain important decisions in simple, beginner-friendly language.

## 10. Definition of done
A feature is complete only when:
- UI is connected to the real service or clearly documented offline source.
- Backend validation/auth/ownership is implemented where applicable.
- Loading, empty, error and success states exist.
- At least relevant automated tests pass.
- It runs on Android without a known blocking error.
- Setup and limitations are documented.
