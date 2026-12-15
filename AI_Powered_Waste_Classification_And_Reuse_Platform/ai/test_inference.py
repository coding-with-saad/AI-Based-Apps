import os
import json
import csv
import numpy as np
from PIL import Image

# Suppress TensorFlow C++ log output
os.environ["TF_CPP_MIN_LOG_LEVEL"] = "3"
import tensorflow as tf
from sklearn.metrics import classification_report, confusion_matrix, precision_recall_fscore_support, accuracy_score

PROJECT_ROOT = r"D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform"
MODEL_PATH = os.path.join(PROJECT_ROOT, "mobile", "assets", "models", "garbage_classifier.tflite")
LABELS_PATH = os.path.join(PROJECT_ROOT, "mobile", "assets", "models", "labels.txt")
MANIFEST_PATH = os.path.join(PROJECT_ROOT, "ai", "reports", "dataset_splits_manifest.json")
REPORTS_DIR = os.path.join(PROJECT_ROOT, "ai", "reports")

def main():
    print("=== GreenGuardian AI — TFLite Model Evaluation Pipeline ===\n", flush=True)

    # 1. Verify Inputs
    if not os.path.exists(MODEL_PATH):
        raise FileNotFoundError(f"TFLite model file not found at {MODEL_PATH}")
    if not os.path.exists(LABELS_PATH):
        raise FileNotFoundError(f"Labels file not found at {LABELS_PATH}")
    if not os.path.exists(MANIFEST_PATH):
        raise FileNotFoundError(f"Test split manifest not found at {MANIFEST_PATH}")

    model_size_mb = os.path.getsize(MODEL_PATH) / (1024 * 1024)
    print(f"Model File: {MODEL_PATH} ({model_size_mb:.2f} MB)", flush=True)

    # Load Labels
    with open(LABELS_PATH, "r") as f:
        labels = [line.strip() for line in f if line.strip()]
    print(f"Loaded {len(labels)} Categories: {labels}\n", flush=True)
    label_to_idx = {l: i for i, l in enumerate(labels)}

    # Load Manifest Test Split
    with open(MANIFEST_PATH, "r") as f:
        manifest = json.load(f)
    test_records = manifest.get("test", [])
    print(f"Total Test Manifest Records: {len(test_records)}", flush=True)

    # Load TFLite Interpreter
    interpreter = tf.lite.Interpreter(model_path=MODEL_PATH)
    interpreter.allocate_tensors()

    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()

    input_index = input_details[0]['index']
    output_index = output_details[0]['index']

    input_shape = input_details[0]['shape']
    output_shape = output_details[0]['shape']

    print(f"Input Tensor Shape: {input_shape} | Dtype: {input_details[0]['dtype']}", flush=True)
    print(f"Output Tensor Shape: {output_shape} | Dtype: {output_details[0]['dtype']}\n", flush=True)

    # Evaluate Test Records
    y_true = []
    y_pred = []
    y_top2_correct = []
    prediction_samples = []

    evaluated_count = 0
    failed_count = 0

    print("Running TFLite Inference across test set...", flush=True)
    for idx, record in enumerate(test_records):
        img_path = record["path"]
        true_label = record["label"]

        if true_label not in label_to_idx:
            failed_count += 1
            continue

        true_idx = label_to_idx[true_label]

        if not os.path.exists(img_path):
            failed_count += 1
            continue

        try:
            # Decode image bytes & resize 224x224 RGB
            with Image.open(img_path) as raw_img:
                rgb_img = raw_img.convert("RGB")
                resized_img = rgb_img.resize((224, 224), Image.Resampling.BILINEAR)

            # Normalize to [0.0, 1.0] float32
            input_data = np.array(resized_img, dtype=np.float32) / 255.0
            input_data = np.expand_dims(input_data, axis=0)

            # Set input tensor & invoke interpreter
            interpreter.set_tensor(input_index, input_data)
            interpreter.invoke()

            # Read output probabilities tensor [1, 10]
            output_data = interpreter.get_tensor(output_index)[0]

            # Top-1 prediction
            pred_idx = int(np.argmax(output_data))
            pred_label = labels[pred_idx]
            confidence = float(output_data[pred_idx])

            # Top-2 predictions
            top2_indices = np.argsort(output_data)[-2:][::-1]
            is_top2 = true_idx in top2_indices

            y_true.append(true_idx)
            y_pred.append(pred_idx)
            y_top2_correct.append(1 if is_top2 else 0)
            evaluated_count += 1

            if len(prediction_samples) < 200:
                prediction_samples.append({
                    "sample_id": idx + 1,
                    "image_path": img_path,
                    "true_label": true_label,
                    "predicted_label": pred_label,
                    "confidence": round(confidence, 4),
                    "is_correct": true_idx == pred_idx,
                    "is_top2_correct": is_top2
                })

            if (idx + 1) % 250 == 0 or (idx + 1) == len(test_records):
                print(f"Processed {idx + 1}/{len(test_records)} images...", flush=True)

        except Exception as e:
            failed_count += 1

    print(f"\nEvaluation Complete: Evaluated={evaluated_count}, Failed={failed_count}\n", flush=True)

    # Metrics Calculation
    acc = accuracy_score(y_true, y_pred)
    top2_acc = np.mean(y_top2_correct) if y_top2_correct else 0.0

    precision, recall, f1, support = precision_recall_fscore_support(y_true, y_pred, average=None)
    macro_p, macro_r, macro_f1, _ = precision_recall_fscore_support(y_true, y_pred, average="macro")
    weight_p, weight_r, weight_f1, _ = precision_recall_fscore_support(y_true, y_pred, average="weighted")
    cm = confusion_matrix(y_true, y_pred)

    print(f"Overall Accuracy: {acc * 100:.2f}%", flush=True)
    print(f"Top-2 Accuracy:   {top2_acc * 100:.2f}%", flush=True)
    print(f"Macro F1-Score:   {macro_f1:.4f}", flush=True)
    print(f"Weighted F1:      {weight_f1:.4f}\n", flush=True)

    print("Per-Class Classification Performance:", flush=True)
    print(f"{'Category':<15} {'Precision':<10} {'Recall':<10} {'F1-Score':<10} {'Support':<8}", flush=True)
    print("-" * 55, flush=True)
    per_class_data = []
    for i, label_name in enumerate(labels):
        p_val = float(precision[i])
        r_val = float(recall[i])
        f1_val = float(f1[i])
        sup_val = int(support[i])
        print(f"{label_name:<15} {p_val:<10.4f} {r_val:<10.4f} {f1_val:<10.4f} {sup_val:<8}", flush=True)
        per_class_data.append({
            "category": label_name,
            "precision": round(p_val, 4),
            "recall": round(r_val, 4),
            "f1_score": round(f1_val, 4),
            "support": sup_val
        })

    # Save JSON Report
    json_report_path = os.path.join(REPORTS_DIR, "tflite_evaluation_report.json")
    report_dict = {
        "model_file": MODEL_PATH,
        "model_size_mb": round(model_size_mb, 2),
        "total_test_records": len(test_records),
        "evaluated_count": evaluated_count,
        "failed_count": failed_count,
        "overall_accuracy": round(float(acc), 4),
        "top2_accuracy": round(float(top2_acc), 4),
        "macro_precision": round(float(macro_p), 4),
        "macro_recall": round(float(macro_r), 4),
        "macro_f1": round(float(macro_f1), 4),
        "weighted_f1": round(float(weight_f1), 4),
        "per_class_performance": per_class_data,
        "confusion_matrix": cm.tolist()
    }
    with open(json_report_path, "w") as f:
        json.dump(report_dict, f, indent=2)
    print(f"\nSaved JSON evaluation report: {json_report_path}", flush=True)

    # Save Classification CSV Report
    cls_csv_path = os.path.join(REPORTS_DIR, "tflite_classification_report.csv")
    with open(cls_csv_path, "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=["category", "precision", "recall", "f1_score", "support"])
        writer.writeheader()
        writer.writerows(per_class_data)
    print(f"Saved classification report CSV: {cls_csv_path}", flush=True)

    # Save Confusion Matrix CSV
    cm_csv_path = os.path.join(REPORTS_DIR, "tflite_confusion_matrix.csv")
    with open(cm_csv_path, "w", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(["Actual \\ Predicted"] + labels)
        for i, row in enumerate(cm):
            writer.writerow([labels[i]] + list(row))
    print(f"Saved confusion matrix CSV: {cm_csv_path}", flush=True)

    # Save Sample Predictions CSV
    samples_csv_path = os.path.join(REPORTS_DIR, "tflite_prediction_samples.csv")
    with open(samples_csv_path, "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=["sample_id", "image_path", "true_label", "predicted_label", "confidence", "is_correct", "is_top2_correct"])
        writer.writeheader()
        writer.writerows(prediction_samples)
    print(f"Saved prediction samples CSV: {samples_csv_path}", flush=True)

if __name__ == "__main__":
    main()
