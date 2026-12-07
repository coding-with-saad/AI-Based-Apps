# Dataset Handling & Read-Only Policy Notice

**Directory**: `D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform\garbage_classification`

## Critical Rules:
1. **READ-ONLY DATASET**: The `garbage_classification` directory is strictly read-only.
2. **NO IN-PLACE MODIFICATIONS**: Never rename, move, delete, overwrite, re-extract, or bulk-edit any file or folder inside `garbage_classification`.
3. **NO GIT TRACKING OF RAW IMAGES**: Raw image files in `garbage_classification/` must remain untracked by Git.
4. **MAPPING & PREPROCESSING**: Category merging (e.g., merging `brown-glass`, `green-glass`, and `white-glass` into `Glass`) occurs strictly in memory or via Python script metadata during data loading/training.
5. **ARTIFACT OUTPUT**: All generated training scripts, notebooks, metadata splits, logs, and TFLite models are stored under `ai/` or `mobile/assets/`, never inside `garbage_classification/`.
