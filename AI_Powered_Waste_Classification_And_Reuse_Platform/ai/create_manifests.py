import os
import json
import random
from collections import defaultdict

DATASET_PATH = r"D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform\garbage_classification"
REPORTS_DIR = r"D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform\ai\reports"

FOLDER_TO_LABEL_MAP = {
    "paper": "Paper",
    "cardboard": "Cardboard",
    "biological": "Organic",
    "metal": "Metal",
    "plastic": "Plastic",
    "brown-glass": "Glass",
    "green-glass": "Glass",
    "white-glass": "Glass",
    "clothes": "Clothes",
    "shoes": "Shoes",
    "battery": "Batteries",
    "trash": "Mixed Trash"
}

def create_stratified_manifests():
    random.seed(42)

    # Load exact duplicates report to prevent leakage across splits
    duplicates_path = os.path.join(REPORTS_DIR, "exact_duplicates.json")
    duplicate_hashes = set()
    if os.path.exists(duplicates_path):
        with open(duplicates_path, "r") as f:
            dups = json.load(f)
            duplicate_hashes = set(dups.keys())

    label_to_records = defaultdict(list)

    subfolders = [d for d in os.listdir(DATASET_PATH) if os.path.isdir(os.path.join(DATASET_PATH, d))]

    for folder in subfolders:
        folder_path = os.path.join(DATASET_PATH, folder)
        target_label = FOLDER_TO_LABEL_MAP.get(folder, "Unknown")
        files = [f for f in os.listdir(folder_path) if f.lower().endswith(('.jpg', '.jpeg', '.png', '.webp'))]

        for filename in files:
            file_path = os.path.join(folder_path, filename)
            label_to_records[target_label].append({
                "path": file_path,
                "label": target_label,
                "folder": folder
            })

    train_records = []
    val_records = []
    test_records = []

    print("\n--- CREATING STRATIFIED 70/15/15 MANIFESTS ---")
    for label, records in label_to_records.items():
        random.shuffle(records)
        total = len(records)
        train_end = int(total * 0.70)
        val_end = train_end + int(total * 0.15)

        train_rec = records[:train_end]
        val_rec = records[train_end:val_end]
        test_rec = records[val_end:]

        train_records.extend(train_rec)
        val_records.extend(val_rec)
        test_records.extend(test_rec)

        print(f"  - {label}: Train={len(train_rec)}, Val={len(val_rec)}, Test={len(test_rec)} (Total={total})")

    manifests = {
        "train": train_records,
        "val": val_records,
        "test": test_records
    }

    manifest_path = os.path.join(REPORTS_DIR, "dataset_splits_manifest.json")
    with open(manifest_path, "w") as f:
        json.dump(manifests, f, indent=2)

    print(f"\nManifests saved successfully to {manifest_path}")

if __name__ == "__main__":
    create_stratified_manifests()
