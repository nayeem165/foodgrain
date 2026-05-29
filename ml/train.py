"""
Train grain image classifier using TensorFlow/Keras (MobileNetV2 transfer learning).

Dataset layout:
  data/grains/
    Rice/
    Wheat/
    ...

Usage:
  python train.py
"""
import json
from pathlib import Path

import tensorflow as tf
from tensorflow.keras import layers, models
from tensorflow.keras.applications import MobileNetV2
from tensorflow.keras.preprocessing.image import ImageDataGenerator

from config import (
    BATCH_SIZE,
    CLASS_NAMES,
    DATA_DIR,
    EPOCHS,
    EXPORT_DIR,
    INPUT_SIZE,
    LEARNING_RATE,
    MODEL_DIR,
)


def build_model(num_classes: int) -> tf.keras.Model:
    """MobileNetV2 backbone with custom classification head."""
    base = MobileNetV2(
        input_shape=(INPUT_SIZE, INPUT_SIZE, 3),
        include_top=False,
        weights="imagenet",
    )
    base.trainable = False

    inputs = tf.keras.Input(shape=(INPUT_SIZE, INPUT_SIZE, 3))
    x = tf.keras.applications.mobilenet_v2.preprocess_input(inputs)
    x = base(x, training=False)
    x = layers.GlobalAveragePooling2D()(x)
    x = layers.Dropout(0.3)(x)
    x = layers.Dense(256, activation="relu")(x)
    x = layers.Dropout(0.2)(x)
    outputs = layers.Dense(num_classes, activation="softmax")(x)
    return models.Model(inputs, outputs)


def main():
    if not DATA_DIR.exists():
        print(f"Dataset not found at {DATA_DIR}")
        print("Create folders per class or download a grain dataset.")
        print("Example: data/grains/Rice/*.jpg")
        return

    train_datagen = ImageDataGenerator(
        rescale=1.0 / 255,
        rotation_range=25,
        width_shift_range=0.15,
        height_shift_range=0.15,
        horizontal_flip=True,
        zoom_range=0.2,
        validation_split=0.2,
    )

    train_gen = train_datagen.flow_from_directory(
        DATA_DIR,
        target_size=(INPUT_SIZE, INPUT_SIZE),
        batch_size=BATCH_SIZE,
        class_mode="categorical",
        subset="training",
    )

    val_gen = train_datagen.flow_from_directory(
        DATA_DIR,
        target_size=(INPUT_SIZE, INPUT_SIZE),
        batch_size=BATCH_SIZE,
        class_mode="categorical",
        subset="validation",
    )

    num_classes = train_gen.num_classes
    model = build_model(num_classes)
    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=LEARNING_RATE),
        loss="categorical_crossentropy",
        metrics=["accuracy"],
    )

    callbacks = [
        tf.keras.callbacks.EarlyStopping(patience=5, restore_best_weights=True),
        tf.keras.callbacks.ModelCheckpoint(
            str(MODEL_DIR / "grain_classifier.keras"),
            save_best_only=True,
        ),
    ]

    history = model.fit(
        train_gen,
        validation_data=val_gen,
        epochs=EPOCHS,
        callbacks=callbacks,
    )

    # Save labels mapping
    labels = list(train_gen.class_indices.keys())
    with open(MODEL_DIR / "labels.json", "w") as f:
        json.dump(labels, f)

    print(f"Training complete. Labels: {labels}")
    print(f"Model saved to {MODEL_DIR / 'grain_classifier.keras'}")

    # Export TFLite for mobile offline inference
    export_tflite(model, labels)


def export_tflite(model: tf.keras.Model, labels: list):
    """Convert Keras model to TFLite for Flutter."""
    converter = tf.lite.TFLiteConverter.from_keras_model(model)
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    tflite_model = converter.convert()

    out_path = EXPORT_DIR / "grain_classifier.tflite"
    out_path.write_bytes(tflite_model)

    labels_path = EXPORT_DIR / "labels.txt"
    labels_path.write_text("\n".join(labels) + "\n")

    print(f"TFLite exported: {out_path}")
    print(f"Copy to mobile/assets/models/grain_classifier.tflite")


if __name__ == "__main__":
    main()
