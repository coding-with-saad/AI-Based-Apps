import os
import json
import numpy as np
import tensorflow as tf
from tensorflow.keras import layers, models, callbacks
from sklearn.utils.class_weight import compute_class_weight

# Fixed seed for reproducibility
SEED = 42
tf.keras.utils.set_random_seed(SEED)

REPORTS_DIR = r"ai/reports"
CHECKPOINTS_DIR = r"ai/checkpoints"
MANIFEST_PATH = os.path.join(REPORTS_DIR, "dataset_splits_manifest.json")

IMG_SIZE = (224, 224)
BATCH_SIZE = 32
EPOCHS = 25

CLASSES = [
    "Batteries",
    "Cardboard",
    "Clothes",
    "Glass",
    "Metal",
    "Mixed Trash",
    "Organic",
    "Paper",
    "Plastic",
    "Shoes"
]
CLASS_TO_IDX = {c: i for i, c in enumerate(CLASSES)}

def load_manifest():
    if not os.path.exists(MANIFEST_PATH):
        raise FileNotFoundError(f"Manifest not found at {MANIFEST_PATH}. Run audit and manifest creation first.")
    with open(MANIFEST_PATH, "r") as f:
        return json.load(f)

def preprocess_image(file_path, label_idx):
    img = tf.io.read_file(file_path)
    img = tf.image.decode_jpeg(img, channels=3)
    img = tf.image.resize(img, IMG_SIZE)
    img = img / 255.0
    return img, label_idx

def augment_image(img, label_idx):
    img = tf.image.random_flip_left_right(img)
    img = tf.image.random_rotation(img, 0.1)
    return img, label_idx

def create_dataset(records, is_train=False):
    paths = [r["path"] for r in records]
    labels = [CLASS_TO_IDX[r["label"]] for r in records]

    dataset = tf.data.Dataset.from_tensor_slices((paths, labels))
    dataset = dataset.map(preprocess_image, num_parallel_calls=tf.data.AUTOTUNE)

    if is_train:
        dataset = dataset.map(augment_image, num_parallel_calls=tf.data.AUTOTUNE)
        dataset = dataset.shuffle(buffer_size=1000, seed=SEED)

    dataset = dataset.batch(BATCH_SIZE).prefetch(tf.data.AUTOTUNE)
    return dataset, labels

def build_custom_cnn():
    """Custom CNN from random initialization (no pretrained weights / transfer learning)."""
    model = models.Sequential([
        layers.Input(shape=(224, 224, 3)),

        # Block 1
        layers.Conv2D(32, (3, 3), padding='same', activation='relu'),
        layers.BatchNormalization(),
        layers.Conv2D(32, (3, 3), padding='same', activation='relu'),
        layers.BatchNormalization(),
        layers.MaxPooling2D((2, 2)),
        layers.Dropout(0.25),

        # Block 2
        layers.Conv2D(64, (3, 3), padding='same', activation='relu'),
        layers.BatchNormalization(),
        layers.Conv2D(64, (3, 3), padding='same', activation='relu'),
        layers.BatchNormalization(),
        layers.MaxPooling2D((2, 2)),
        layers.Dropout(0.25),

        # Block 3
        layers.Conv2D(128, (3, 3), padding='same', activation='relu'),
        layers.BatchNormalization(),
        layers.Conv2D(128, (3, 3), padding='same', activation='relu'),
        layers.BatchNormalization(),
        layers.MaxPooling2D((2, 2)),
        layers.Dropout(0.3),

        # Block 4
        layers.Conv2D(256, (3, 3), padding='same', activation='relu'),
        layers.BatchNormalization(),
        layers.MaxPooling2D((2, 2)),
        layers.Dropout(0.4),

        # Classifier Head
        layers.Flatten(),
        layers.Dense(512, activation='relu'),
        layers.BatchNormalization(),
        layers.Dropout(0.5),
        layers.Dense(len(CLASSES), activation='softmax')
    ])

    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=0.001),
        loss='sparse_categorical_crossentropy',
        metrics=['accuracy']
    )
    return model

def main():
    os.makedirs(CHECKPOINTS_DIR, exist_ok=True)
    manifest = load_manifest()

    train_ds, train_labels = create_dataset(manifest["train"], is_train=True)
    val_ds, _ = create_dataset(manifest["val"], is_train=False)
    test_ds, test_labels = create_dataset(manifest["test"], is_train=False)

    # Compute class weights to handle class imbalance
    class_weights = compute_class_weight('balanced', classes=np.unique(train_labels), y=np.array(train_labels))
    class_weight_dict = dict(enumerate(class_weights))

    model = build_custom_cnn()
    model.summary()

    cb_list = [
        callbacks.ModelCheckpoint(
            filepath=os.path.join(CHECKPOINTS_DIR, "best_model.keras"),
            monitor="val_accuracy",
            save_best_only=True,
            mode="max",
            verbose=1
        ),
        callbacks.ReduceLROnPlateau(
            monitor="val_loss",
            factor=0.5,
            patience=3,
            min_lr=1e-6,
            verbose=1
        ),
        callbacks.EarlyStopping(
            monitor="val_loss",
            patience=6,
            restore_best_weights=True,
            verbose=1
        )
    ]

    print("\nStarting Custom CNN Training...")
    history = model.fit(
        train_ds,
        validation_data=val_ds,
        epochs=EPOCHS,
        class_weight=class_weight_dict,
        callbacks=cb_list
    )

    print("\nEvaluating on Untouched Test Set...")
    test_loss, test_acc = model.evaluate(test_ds)
    print(f"Test Accuracy: {test_acc * 100:.2f}% | Test Loss: {test_loss:.4f}")

    # Save class mapping labels
    with open(os.path.join(CHECKPOINTS_DIR, "labels.txt"), "w") as f:
        f.write("\n".join(CLASSES))

    print("Training pipeline setup complete.")

if __name__ == "__main__":
    main()
