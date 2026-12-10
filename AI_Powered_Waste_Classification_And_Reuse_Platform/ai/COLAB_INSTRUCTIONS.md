# Google Colab Custom CNN Training & TFLite Export Guide

This document provides step-by-step instructions for executing the custom CNN training pipeline using Google Colab's free GPU acceleration.

---

## 📁 1. Required Google Drive Folder Structure

Before starting training in Google Colab, create the following directory structure in your Google Drive:

```
My Drive/
└── GreenGuardianAI/
    ├── garbage_classification.zip    <-- Upload zip file here
    └── GreenGuardianAI_Artifacts/   <-- Output folder for model checkpoints & TFLite models
```

### How to Prepare & Upload the Dataset Zip:
1. On your Windows PC, locate the local raw dataset folder:
   `D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform\garbage_classification`
2. Right-click `garbage_classification` folder ➔ **Compress to ZIP file** ➔ Name it `garbage_classification.zip`.
3. Open [Google Drive](https://drive.google.com) ➔ Create a folder named `GreenGuardianAI`.
4. Upload `garbage_classification.zip` into `GreenGuardianAI/`.

---

## 🎬 2. Step-by-Step Google Colab Execution Walkthrough

1. Open [Google Colab](https://colab.research.google.com).
2. Click **File** ➔ **Upload notebook** ➔ Select `ai/GreenGuardian_CNN_Training_Colab.ipynb` from your local project repository (`D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform\ai\GreenGuardian_CNN_Training_Colab.ipynb`).
3. Set Hardware Accelerator to GPU:
   - Click **Runtime** ➔ **Change runtime type**.
   - Select **T4 GPU** under Hardware accelerator.
   - Click **Save**.
4. Run all notebook cells sequentially (**Runtime** ➔ **Run all** or press `Ctrl + F9`):
   - **Cell 1**: Environment check & reproduciblity random seeds.
   - **Cell 2**: Mounts Google Drive (`/content/drive`).
   - **Cell 3**: Unzips `garbage_classification.zip` to Colab local disk (`/content/garbage_classification/`).
   - **Cell 4**: Audits dataset and generates a duplicate-aware 70/15/15 stratified split.
   - **Cell 5**: Preprocesses images (`224x224 RGB`, `[0,1]` float32 scale), applies train-only augmentation, and computes class weights.
   - **Cell 6**: Constructs the 4-block custom CNN architecture (from random initialization, zero transfer learning).
   - **Cell 7**: Trains the model on Colab GPU with `ModelCheckpoint` saved to Google Drive.
   - **Cell 8**: Plots accuracy/loss curves and evaluates test set metrics (accuracy, confusion matrix, precision, recall, F1).
   - **Cell 9**: Converts `best_model.keras` to float32 TFLite (`garbage_classifier.tflite`) and generates `labels.txt`.

---

## ⏱️ 3. Expected Training Duration & Estimates

- **Dataset Size**: 15,515 images across 10 classes.
- **Hardware**: Google Colab Free T4 GPU.
- **Estimated Epoch Duration**: ~45 to 60 seconds per epoch.
- **Total Training Duration (25 Epochs)**: ~15 to 25 minutes.

---

## 📥 4. Downloading Final Model Artifacts to Flutter

Once training and export finish in Colab, download the exported model artifacts from your Google Drive folder (`MyDrive/GreenGuardianAI_Artifacts/`):
- `garbage_classifier.tflite`
- `labels.txt`

Place both files directly into your local Flutter assets folder:
`D:\Andriod Project\AI_Powered_Waste_Classification_And_Reuse_Platform\mobile\assets\models\`

```
mobile/assets/models/
├── garbage_classifier.tflite
└── labels.txt
```

---

## 🔒 5. Quality, Safety & Disconnection Recovery
- **Disconnection Safety**: `ModelCheckpoint` saves the highest validation accuracy model directly to Google Drive (`best_model.keras`) after every epoch. If Colab disconnects, your best weights are safely preserved.
- **Batch Size Adjustment**: If Colab throws an Out-Of-Memory (OOM) error, change `BATCH_SIZE = 32` to `BATCH_SIZE = 16` in Cell 4.
