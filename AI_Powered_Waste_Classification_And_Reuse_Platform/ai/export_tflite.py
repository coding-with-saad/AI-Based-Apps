import os
import tensorflow as tf

CHECKPOINTS_DIR = r"ai/checkpoints"
MODEL_PATH = os.path.join(CHECKPOINTS_DIR, "best_model.keras")
TFLITE_PATH = os.path.join(CHECKPOINTS_DIR, "garbage_classifier.tflite")

def export_to_tflite():
    if not os.path.exists(MODEL_PATH):
        print(f"Error: Keras model not found at {MODEL_PATH}. Train the model first.")
        return

    print(f"Loading Keras model from {MODEL_PATH}...")
    model = tf.keras.models.load_model(MODEL_PATH)

    print("Converting model to float32 TFLite...")
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    tflite_model = converter.convert()

    with open(TFLITE_PATH, "wb") as f:
        f.write(tflite_model)

    print(f"TFLite model successfully exported to {TFLITE_PATH}")
    print(f"Model file size: {os.path.getsize(TFLITE_PATH) / (1024 * 1024):.2f} MB")

    # Validate TFLite tensor shapes
    interpreter = tf.lite.Interpreter(model_path=TFLITE_PATH)
    interpreter.allocate_tensors()
    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()

    print("\nTFLite Tensor Validation:")
    print("  Input Shape:", input_details[0]['shape'])
    print("  Input Type:", input_details[0]['dtype'])
    print("  Output Shape:", output_details[0]['shape'])
    print("  Output Type:", output_details[0]['dtype'])

if __name__ == "__main__":
    export_to_tflite()
