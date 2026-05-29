# GrainVision AI

AI-powered mobile application that identifies grains from smartphone camera images, analyzes quality, detects diseases, and provides agriculture guidance.

![Stack](https://img.shields.io/badge/Flutter-3.2+-02569B?logo=flutter)
![TensorFlow](https://img.shields.io/badge/TensorFlow-2.15+-FF6F00?logo=tensorflow)
![Node.js](https://img.shields.io/badge/Node.js-18+-339933?logo=node.js)

## Features

| Feature | Description |
|---------|-------------|
| **AI Grain ID** | Rice, wheat, maize, barley, millet, oats, lentils, beans, corn, pulses + confidence % |
| **Quality Analysis** | Damaged grains, discoloration, moisture, pests → Premium / Medium / Low |
| **Disease Detection** | Infection detection + storage/prevention tips |
| **Dashboard** | Stats, charts, scan history, AI recommendations |
| **Camera Scanner** | Live camera, gallery upload, processing animation |
| **Result Screen** | Full report + PDF export |
| **AI Chatbot** | Agriculture Q&A (EN/HI/KN/UR) |
| **Multi-language** | English, Hindi, Kannada, Urdu |
| **Themes** | Dark & light mode |
| **Offline** | TFLite on-device inference |
| **Extras** | Voice assistant, grain counting, moisture estimate, market prices |

## Project Structure

```
grainvision-ai/
├── mobile/                 # Flutter app (UI + TFLite offline)
│   ├── lib/
│   │   ├── core/           # Theme, router, services, providers
│   │   ├── data/           # Models, repositories
│   │   ├── features/       # Screens by feature
│   │   ├── l10n/           # Localization ARB files
│   │   └── shared/         # Reusable widgets
│   └── assets/models/      # grain_classifier.tflite + labels.txt
├── backend/                # Node.js Express API
│   └── src/
│       ├── routes/         # analyze, chat, market-prices
│       └── services/
├── ml/                     # Python ML pipeline
│   ├── train.py            # TensorFlow MobileNetV2 classifier
│   ├── train_yolo.py       # YOLOv8 grain detection
│   ├── predict.py          # Inference + OpenCV quality analysis
│   └── predict_server.py   # Flask API for backend
└── README.md
```

## Prerequisites

- **Flutter SDK** 3.2+ ([install](https://docs.flutter.dev/get-started/install))
- **Node.js** 18+
- **Python** 3.10+
- **Firebase** project (optional, for auth & cloud sync)
- Android Studio / Xcode for device builds

## Quick Start

### 1. Flutter Mobile App

```bash
cd grainvision-ai/mobile

# Generate platform folders if missing
flutter create . --org com.grainvision --project-name grainvision_ai

flutter pub get
flutter gen-l10n

# Run on emulator/device
flutter run
```

**Demo mode:** On the login screen, tap **Continue as Demo User** (no Firebase required).

### 2. Backend API

```bash
cd grainvision-ai/backend
cp .env.example .env
npm install
npm run dev
```

API base: `http://localhost:3000/api`

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/health` | GET | Health check |
| `/api/analyze` | POST | Multipart image → grain analysis JSON |
| `/api/chat` | POST | `{ "message", "language" }` → chat reply |
| `/api/market-prices` | GET | Grain market prices (INR/kg) |

**Android emulator:** Use `http://10.0.2.2:3000/api` (configured in `app_constants.dart`).

### 3. ML Service (Python)

```bash
cd grainvision-ai/ml
python -m venv venv
# Windows: venv\Scripts\activate
# macOS/Linux: source venv/bin/activate
pip install -r requirements.txt

# Start inference server
python predict_server.py
```

### 4. Train Your Own Model

**Classifier (TensorFlow):**

1. Organize images:
   ```
   ml/data/grains/
     Rice/*.jpg
     Wheat/*.jpg
     ...
   ```
2. Train & export TFLite:
   ```bash
   python train.py
   ```
3. Copy outputs to Flutter:
   ```bash
   cp ml/export/grain_classifier.tflite mobile/assets/models/
   cp ml/export/labels.txt mobile/assets/models/
   ```

**Object detection (YOLOv8):**

```bash
python train_yolo.py --data data/yolo/grains.yaml
```

## Firebase Setup

1. Create a project at [Firebase Console](https://console.firebase.google.com).
2. Enable **Authentication** (Email/Password) and **Firestore**.
3. Install FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   cd mobile
   flutterfire configure
   ```
4. Replace `lib/firebase_options.dart` with generated values.
5. Deploy Firestore rules from `firebase/firestore.rules`.

## App Pages

1. Splash Screen  
2. Login / Register  
3. Dashboard (stats, charts, recommendations)  
4. Camera Scanner  
5. Result Page (PDF export)  
6. History  
7. AI Chatbot (+ voice input)  
8. Profile  
9. Settings (language, theme, offline mode)  

## Architecture

```
┌─────────────┐     ┌──────────────┐     ┌─────────────────┐
│ Flutter App │────▶│ Node.js API  │────▶│ Flask ML :5000  │
│  TFLite     │     │  Express     │     │ TF + OpenCV     │
│  (offline)  │     └──────┬───────┘     └─────────────────┘
└──────┬──────┘            │
       │                   ▼
       │            Firebase Auth
       ▼            Firestore (scans)
     Hive (local)
```

- **Clean architecture:** `features/` → presentation, `data/` → repositories, `core/` → services  
- **State:** Riverpod  
- **Navigation:** go_router  
- **Offline:** Hive + TFLite; cloud when online  

## Configuration

| File | Purpose |
|------|---------|
| `mobile/lib/core/constants/app_constants.dart` | API URL, model paths |
| `mobile/lib/firebase_options.dart` | Firebase credentials |
| `backend/.env` | Port, ML service URL |
| `ml/config.py` | Training hyperparameters |

## Permissions

- **Camera** — live grain scanning  
- **Microphone** — voice assistant  
- **Internet** — cloud API & Firebase  
- **Storage** — gallery image pick  

## Production Checklist

- [ ] Train classifier on your regional grain dataset  
- [ ] Replace heuristic fallbacks with trained weights  
- [ ] Configure Firebase & secure API with auth middleware  
- [ ] Use real agri-market price API  
- [ ] Add app signing (Android/iOS)  
- [ ] Enable ProGuard / obfuscation for release builds  

## License

MIT — use freely for education and agriculture projects.

## Support

For issues with setup, open an issue or check:
- Flutter: `flutter doctor -v`
- Backend: `curl http://localhost:3000/api/health`
- ML: `curl http://localhost:5000/health`
