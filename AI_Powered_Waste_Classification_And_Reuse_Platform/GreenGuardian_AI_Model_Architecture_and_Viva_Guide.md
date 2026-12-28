# GREEN GUARDIAN AI — AI MODEL ARCHITECTURE & VIVA GUIDE

This document summarizes the machine learning architecture, dataset provenance, training methodology, performance metrics, and anticipated viva questions for your university project presentation tomorrow.

---

## 1. AI MODEL SPECIFICATIONS

| Parameter | Specification Detail |
| :--- | :--- |
| **Model Name & Type** | Custom Convolutional Neural Network (Custom CNN) — Supervised Image Classifier |
| **Frameworks Used** | Python, TensorFlow 2.x, Keras, TensorFlow Lite (LiteRT v3 runtime) |
| **Deployment Target** | On-device mobile inference inside Flutter Android App (`flutter_litert`) |
| **Model Binary Path** | `mobile/assets/models/garbage_classifier.tflite` |
| **Model File Size** | **0.88 MB** (923,776 bytes) |
| **Input Shape & Dtype** | `[1, 224, 224, 3]` (Float32, RGB color channels) |
| **Input Normalization** | Pixel values scaled to `[0.0, 1.0]` (`pixel / 255.0`) |
| **Output Shape & Dtype** | `[1, 10]` (Float32 softmax probability distribution) |
| **Pretrained Weights** | **None** (Trained 100% from scratch; zero transfer learning) |
| **Fine-Tuning** | None (Full end-to-end supervised training from random weight initialization) |

---

## 2. DATASET PROVENANCE & STRUCTURE

| Property | Detail |
| :--- | :--- |
| **Dataset Name** | Kaggle Garbage Classification Dataset |
| **Source Location** | Picked & stored locally at `garbage_classification/` in project root |
| **Total Images** | 15,515 environmental waste images |
| **Data Splitting** | Stratified duplicate-aware 70/15/15 split (10,855 train / 2,321 val / 2,339 test) via `ai/create_manifests.py` |
| **Target Classes (10)** | 1. Batteries<br>2. Cardboard<br>3. Clothes<br>4. Glass<br>5. Metal<br>6. Mixed Trash<br>7. Organic<br>8. Paper<br>9. Plastic<br>10. Shoes |

---

## 3. CNN NETWORK ARCHITECTURE & TRAINING HYPERPARAMETERS

- **Convolutional Blocks**: 4 sequential Conv2D blocks:
  - Block 1: Conv2D(32, 3x3, ReLU) × 2 + BatchNorm + MaxPool(2x2) + Dropout(0.25)
  - Block 2: Conv2D(64, 3x3, ReLU) × 2 + BatchNorm + MaxPool(2x2) + Dropout(0.25)
  - Block 3: Conv2D(128, 3x3, ReLU) × 2 + BatchNorm + MaxPool(2x2) + Dropout(0.30)
  - Block 4: Conv2D(256, 3x3, ReLU) + BatchNorm + MaxPool(2x2) + Dropout(0.40)
- **Classifier Head**: Flatten ➔ Dense(512, ReLU) ➔ BatchNorm ➔ Dropout(0.50) ➔ **Dense(10, Softmax)**.
- **Optimizer & Loss**: Adam (`learning_rate=0.001`), `sparse_categorical_crossentropy`.
- **Class Balancing**: `sklearn.utils.class_weight.compute_class_weight('balanced')` to handle class frequency imbalance.
- **Data Augmentation**: Train-only random horizontal flip, brightness jitter (+/- 10%), and contrast scaling (0.9–1.1).
- **Training Callbacks**: `ModelCheckpoint` (saving best validation accuracy model), `ReduceLROnPlateau` (patience=3, factor=0.5), `EarlyStopping` (patience=6).

---

## 4. MODEL EVALUATION METRICS (Untouched Test Set: 2,339 Images)

| Evaluation Metric | Model v3 Result |
| :--- | :---: |
| **Top-1 Accuracy** | **80.59%** |
| **Top-2 Accuracy** | **91.71%** |
| **Macro F1-Score** | **0.7732** |
| **Weighted F1-Score** | **0.8107** |
| **Glass Precision / Recall / F1** | Precision: **89.73%** \| Recall: **66.34%** \| F1: **0.7628** |

---

## 5. ANTICIPATED VIVA QUESTIONS & SUPERVISOR ANSWERS

### Q1: Why did you train a custom CNN from scratch instead of using a pretrained model like ResNet or MobileNet?
**Answer**: Training a custom CNN from scratch allowed us to tailor the network specifically to our 10 target waste categories while keeping the model binary extremely lightweight (**0.88 MB**). This ensures instant on-device execution with zero cloud latency and full data privacy on standard budget Android smartphones (such as our testing device, TECNO KG5k).

### Q2: How does on-device inference work without internet access?
**Answer**: The trained TFLite model (`garbage_classifier.tflite`) and category labels are bundled directly inside the mobile app's asset directory. During runtime, the app reads the model bytes into memory via `rootBundle.load()` and initializes Google's LiteRT runtime (`flutter_litert`), allowing local CPU/GPU execution without cloud calls.

### Q3: How does your model handle unknown or unsupported objects (Out-of-Distribution)?
**Answer**: Because closed-set softmax classifiers always output one of the trained classes, we implemented a **Provisional Low-Confidence Guard (< 60% confidence)**. When a user scans an unfamiliar item (like a computer mouse or furniture), the app detects low confidence, marks the result as provisional, warns the user, and requires explicit manual category confirmation before allowing reuse navigation or scan persistence.

### Q4: What is the difference between Model Confidence and Reuse Match Score?
**Answer**: 
- **Model Confidence** is the statistical probability output by the TFLite CNN classifier representing how certain the AI is about the waste material category.
- **Reuse Match Score** is a deterministic recommendation engine (`POST /api/v1/reuse-ideas/match-score`) evaluated on the backend based on material compatibility, beginner friendliness, and cost band.

### Q5: How is user security and data privacy maintained on the backend?
**Answer**: User passwords are securely hashed using Werkzeug's `pbkdf2:sha256`. Authenticated API routes require expiring JWT Bearer tokens, and MongoDB queries enforce strict server-side ownership checks (`403 Forbidden`) to guarantee complete user data isolation.

### Others
Keras is a high-level Python deep learning API used to quickly build, train, and deploy artificial neural networks.

TensorFlow Lite (now rebranded as LiteRT) is Google's open-source framework for running trained machine learning models directly on mobile, embedded,and IoT devices.