import os
import hashlib
import json
import csv
from collections import defaultdict
from PIL import Image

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

def compute_md5(file_path):
    hash_md5 = hashlib.md5()
    with open(file_path, "rb") as f:
        for chunk in iter(lambda: f.read(4096), b""):
            hash_md5.update(chunk)
    return hash_md5.hexdigest()

def audit_dataset():
    os.makedirs(REPORTS_DIR, exist_ok=True)

    if not os.path.exists(DATASET_PATH):
        print(f"Error: Dataset path {DATASET_PATH} does not exist.")
        return

    subfolders = [d for d in os.listdir(DATASET_PATH) if os.path.isdir(os.path.join(DATASET_PATH, d))]
    print(f"Found raw folders: {subfolders}")

    folder_stats = {}
    label_stats = defaultdict(int)
    corrupt_files = []
    hash_map = defaultdict(list)
    image_records = []

    for folder in subfolders:
        folder_path = os.path.join(DATASET_PATH, folder)
        target_label = FOLDER_TO_LABEL_MAP.get(folder, "Unknown")

        files = [f for f in os.listdir(folder_path) if f.lower().endswith(('.jpg', '.jpeg', '.png', '.webp'))]
        folder_stats[folder] = {
            "raw_folder": folder,
            "target_label": target_label,
            "total_images": len(files)
        }

        for filename in files:
            file_path = os.path.join(folder_path, filename)

            # Check corruption & dimensions
            width, height = 0, 0
            is_corrupt = False
            try:
                with Image.open(file_path) as img:
                    img.verify()
                with Image.open(file_path) as img:
                    width, height = img.size
            except Exception as e:
                is_corrupt = True
                corrupt_files.append({"path": file_path, "error": str(e)})

            file_hash = ""
            if not is_corrupt:
                try:
                    file_hash = compute_md5(file_path)
                    hash_map[file_hash].append(file_path)
                except Exception:
                    pass

            label_stats[target_label] += 1
            image_records.append({
                "path": file_path,
                "raw_folder": folder,
                "target_label": target_label,
                "width": width,
                "height": height,
                "md5": file_hash,
                "is_corrupt": is_corrupt
            })

    # Exact duplicates
    exact_duplicates = {h: paths for h, paths in hash_map.items() if len(paths) > 1}

    print("\n--- DATASET AUDIT SUMMARY ---")
    print(f"Total Images Scanned: {len(image_records)}")
    print(f"Corrupt Images Found: {len(corrupt_files)}")
    print(f"Exact Duplicate Groups Found: {len(exact_duplicates)}")
    print("\nClass Distribution (Target 10 Labels):")
    for label, count in label_stats.items():
        print(f"  - {label}: {count} images")

    # Save summary JSON
    summary = {
        "total_images": len(image_records),
        "corrupt_count": len(corrupt_files),
        "duplicate_groups": len(exact_duplicates),
        "folder_stats": folder_stats,
        "label_distribution": dict(label_stats)
    }

    with open(os.path.join(REPORTS_DIR, "audit_summary.json"), "w") as f:
        json.dump(summary, f, indent=2)

    with open(os.path.join(REPORTS_DIR, "corrupt_files.json"), "w") as f:
        json.dump(corrupt_files, f, indent=2)

    with open(os.path.join(REPORTS_DIR, "exact_duplicates.json"), "w") as f:
        json.dump(exact_duplicates, f, indent=2)

    print(f"\nReports saved successfully in {REPORTS_DIR}")

if __name__ == "__main__":
    audit_dataset()
