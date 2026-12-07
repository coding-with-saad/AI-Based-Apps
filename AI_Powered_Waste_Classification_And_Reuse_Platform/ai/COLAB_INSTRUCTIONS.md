# Google Colab GPU Training Instructions

Because training a custom Convolutional Neural Network from scratch across 15,515 images requires GPU acceleration, Google Colab GPU runtime is recommended over the local Windows laptop.

---

## 1. Transferring the Dataset from Local D: Drive to Google Drive
1. Compress your local `garbage_classification` folder into a zip archive (`garbage_classification.zip`).
2. Upload `garbage_classification.zip` to your personal Google Drive (e.g., in a folder named `GreenGuardianAI/`).
3. In your Google Colab notebook, mount your Google Drive:
   ```python
   from google.colab import drive
   drive.mount('/content/drive')
   ```
4. Unzip the dataset into the Colab environment:
   ```python
   !unzip -q /content/drive/MyDrive/GreenGuardianAI/garbage_classification.zip -d /content/
   ```

---

## 2. Running Training in Colab
1. Upload `train_cnn.py`, `create_manifests.py`, and `audit_dataset.py` into your Colab workspace under an `ai/` folder.
2. Run the audit and manifest generator first:
   ```python
   !python ai/audit_dataset.py
   !python ai/create_manifests.py
   ```
3. Run the custom CNN training script:
   ```python
   !python ai/train_cnn.py
   ```
4. Export the float32 TFLite model:
   ```python
   !python ai/export_tflite.py
   ```

---

## 3. Downloading Model Artifacts
After training and conversion in Colab, download `garbage_classifier.tflite` and `labels.txt` from `ai/checkpoints/` and place them into your local Flutter project assets folder:
`mobile/assets/models/garbage_classifier.tflite`
`mobile/assets/models/labels.txt`
