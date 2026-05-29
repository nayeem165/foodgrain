"""
Train YOLOv8 object detector for grain detection and counting.

Dataset: YOLO format with images/ and labels/ folders.
Usage:
  python train_yolo.py --data data/yolo/grains.yaml
"""
import argparse
from pathlib import Path

from ultralytics import YOLO

from config import EXPORT_DIR, MODEL_DIR


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--data",
        default="data/yolo/grains.yaml",
        help="Path to YOLO dataset YAML",
    )
    parser.add_argument("--epochs", type=int, default=50)
    parser.add_argument("--imgsz", type=int, default=640)
    args = parser.parse_args()

    data_path = Path(args.data)
    if not data_path.exists():
        print(f"YOLO dataset config not found: {data_path}")
        print("Create grains.yaml pointing to your labeled grain images.")
        return

    model = YOLO("yolov8n.pt")  # Nano model for mobile deployment
    results = model.train(
        data=str(data_path),
        epochs=args.epochs,
        imgsz=args.imgsz,
        project=str(MODEL_DIR),
        name="grain_yolo",
    )

    # Export for edge deployment
    best = MODEL_DIR / "grain_yolo" / "weights" / "best.pt"
    if best.exists():
        yolo = YOLO(str(best))
        yolo.export(format="tflite", imgsz=args.imgsz)
        print(f"YOLO TFLite exported under {EXPORT_DIR}")

    print("Training complete:", results)


if __name__ == "__main__":
    main()
