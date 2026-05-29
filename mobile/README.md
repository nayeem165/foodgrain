# GrainVision AI — Mobile

## First-time setup

```bash
flutter create . --org com.grainvision --project-name grainvision_ai
flutter pub get
flutter gen-l10n
flutter run
```

Copy trained model after `ml/train.py`:

```
assets/models/grain_classifier.tflite
assets/models/labels.txt
```

Without the `.tflite` file, the app uses color-heuristic fallback (still functional for demos).
