"""ML pipeline configuration."""
from pathlib import Path

BASE_DIR = Path(__file__).parent
DATA_DIR = BASE_DIR / "data" / "grains"
MODEL_DIR = BASE_DIR / "models"
EXPORT_DIR = BASE_DIR / "export"

INPUT_SIZE = 224
BATCH_SIZE = 32
EPOCHS = 20
LEARNING_RATE = 1e-4

# Class labels — match mobile/assets/models/labels.txt
CLASS_NAMES = [
    "Rice", "Wheat", "Maize", "Barley", "Millet", "Oats",
    "Lentils", "Beans", "Corn", "Pulses", "Sorghum", "Quinoa",
]

MODEL_DIR.mkdir(parents=True, exist_ok=True)
EXPORT_DIR.mkdir(parents=True, exist_ok=True)
