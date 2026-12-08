# AI Model Feedback & Human Review Policy

**Policy Version**: `1.0.0`

## Core Principles
1. **NO AUTOMATED RETRAINING**: The GreenGuardian AI platform **never** automatically retrains or updates the active TensorFlow Lite model directly from unverified user feedback.
2. **STRICT HUMAN REVIEW**: Every prediction correction submitted by users enters a `pending_review` queue.
3. **CURATED DATASET CANDIDATES**: Only feedback explicitly reviewed and approved by a human verifier is added to the candidate pool for future offline dataset version releases.
4. **AUDIT TRAIL**: Every review action records the reviewer ID, review timestamp, action (`approve`/`reject`), and audit notes for full traceability.
5. **LABEL VALIDATION**: Corrections are restricted exclusively to the 10 approved target application classes (`Paper`, `Cardboard`, `Organic`, `Metal`, `Plastic`, `Glass`, `Clothes`, `Shoes`, `Batteries`, `Mixed Trash`).
