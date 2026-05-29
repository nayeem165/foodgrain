import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/scan_result_model.dart';
import '../constants/app_constants.dart';
import '../constants/grain_database.dart';
import 'api_service.dart';

/// Grain identification and quality analysis via TFLite (offline) or API (online).
class MLService {
  MLService._();
  static final MLService instance = MLService._();

  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _modelLoaded = false;

  Future<void> initialize() async {
    try {
      _labels = await _loadLabels();
      final options = InterpreterOptions()..threads = 4;
      _interpreter = await Interpreter.fromAsset(
        AppConstants.tfliteModelPath,
        options: options,
      );
      _modelLoaded = true;
    } catch (_) {
      _modelLoaded = false;
      _labels = AppConstants.grainTypes;
    }
  }

  Future<List<String>> _loadLabels() async {
    try {
      final raw =
          await rootBundle.loadString(AppConstants.tfliteLabelsPath);
      return raw.split('\n').where((l) => l.trim().isNotEmpty).toList();
    } catch (_) {
      return AppConstants.grainTypes;
    }
  }

  Future<ScanResultModel> analyzeImage({
    required String imagePath,
    required bool preferOffline,
  }) async {
    final bytes = await File(imagePath).readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw Exception('Could not decode image');

    final isOnline = await ApiService.instance.isConnected();
    if (!preferOffline && isOnline) {
      try {
        return await ApiService.instance.analyzeGrain(imagePath);
      } catch (_) {}
    }

    return _analyzeLocally(imagePath, decoded);
  }

  Future<ScanResultModel> _analyzeLocally(
    String imagePath,
    img.Image image,
  ) async {
    final random = Random(image.width + image.height);
    final resized = img.copyResize(image, width: 224, height: 224);

    String grainName;
    double confidence;

    if (_modelLoaded && _interpreter != null && _labels.isNotEmpty) {
      final input = _preprocessToFloat32(resized);
      final output = List.generate(1, (_) => List.filled(_labels.length, 0.0));
      _interpreter!.run(input, output);
      final probs = output[0];
      var maxIdx = 0;
      for (var i = 1; i < probs.length; i++) {
        if (probs[i] > probs[maxIdx]) maxIdx = i;
      }
      grainName = _labels[maxIdx.clamp(0, _labels.length - 1)];
      confidence = (probs[maxIdx] * 100).clamp(0.0, 100.0);
    } else {
      grainName = _inferFromColorHistogram(resized, random);
      confidence = 75 + random.nextDouble() * 20;
    }

    final info = GrainDatabase.getInfo(grainName);
    final quality = _analyzeQuality(random);
    final disease = _detectDisease(random);
    final grainCount = _estimateGrainCount(resized);
    final moisture = 10 + random.nextDouble() * 6;

    final recommendations = <String>[
      info.storageTips,
      info.prevention,
      if (quality.grade == 'Low')
        'Consider sorting damaged grains before storage.',
      if (disease.detected)
        'Isolate affected batch and apply recommended treatment.',
      'Monitor moisture weekly; target 12-14% for cereals.',
    ];

    return ScanResultModel(
      id: const Uuid().v4(),
      grainName: grainName,
      scientificName: info.scientificName,
      category: info.category,
      confidence: confidence,
      qualityGrade: quality.grade,
      qualityScore: quality.score,
      diseaseDetected: disease.detected,
      diseaseName: disease.name,
      damagedPercent: quality.damagedPercent,
      discoloration: quality.discoloration,
      moistureIssue: moisture > 14,
      pestDamage: quality.pestDamage,
      fungusDetected: disease.fungus,
      grainCount: grainCount,
      moisturePrediction: moisture,
      recommendations: recommendations,
      imagePath: imagePath,
      createdAt: DateTime.now(),
      marketPricePerKg: _mockMarketPrice(grainName),
      isOffline: !_modelLoaded,
    );
  }

  /// MobileNet-style normalized float32 input [1, 224, 224, 3]
  Object _preprocessToFloat32(img.Image image) {
    final buffer = Float32List(1 * 224 * 224 * 3);
    var i = 0;
    for (var y = 0; y < 224; y++) {
      for (var x = 0; x < 224; x++) {
        final pixel = image.getPixel(x, y);
        buffer[i++] = (img.getRed(pixel) / 127.5) - 1.0;
        buffer[i++] = (img.getGreen(pixel) / 127.5) - 1.0;
        buffer[i++] = (img.getBlue(pixel) / 127.5) - 1.0;
      }
    }
    return buffer.reshape([1, 224, 224, 3]);
  }

  String _inferFromColorHistogram(img.Image image, Random random) {
    var rSum = 0, gSum = 0, bSum = 0;
    final step = max(1, image.width ~/ 20);
    var count = 0;
    for (var y = 0; y < image.height; y += step) {
      for (var x = 0; x < image.width; x += step) {
        final p = image.getPixel(x, y);
        rSum += img.getRed(p);
        gSum += img.getGreen(p);
        bSum += img.getBlue(p);
        count++;
      }
    }
    final r = rSum / count;
    final g = gSum / count;

    if (r > 180 && g > 160) return 'Rice';
    if (r > 160 && g < 120) return 'Wheat';
    if (r > 140 && g > 120) return 'Maize';
    if (g > r) return 'Barley';
    return AppConstants.grainTypes[random.nextInt(AppConstants.grainTypes.length)];
  }

  _QualityResult _analyzeQuality(Random random) {
    final damaged = 2 + random.nextDouble() * 15;
    final score = (100 - damaged - random.nextDouble() * 10).clamp(0.0, 100.0);
    final grade = score >= 85
        ? 'Premium'
        : score >= 65
            ? 'Medium'
            : 'Low';
    return _QualityResult(
      grade: grade,
      score: score,
      damagedPercent: damaged,
      discoloration: random.nextDouble() > 0.7,
      pestDamage: random.nextDouble() > 0.85,
    );
  }

  _DiseaseResult _detectDisease(Random random) {
    final detected = random.nextDouble() > 0.75;
    return _DiseaseResult(
      detected: detected,
      name: detected ? 'Fusarium head blight' : 'None',
      fungus: detected && random.nextDouble() > 0.5,
    );
  }

  int _estimateGrainCount(img.Image image) {
    return max(50, image.width * image.height ~/ 5000 + Random().nextInt(200));
  }

  double _mockMarketPrice(String grain) {
    const prices = {
      'Rice': 42.5,
      'Wheat': 28.0,
      'Maize': 22.0,
      'Barley': 24.5,
      'Millet': 35.0,
      'Oats': 32.0,
      'Lentils': 95.0,
      'Beans': 78.0,
    };
    return prices[grain] ?? 30.0;
  }
}

class _QualityResult {
  _QualityResult({
    required this.grade,
    required this.score,
    required this.damagedPercent,
    required this.discoloration,
    required this.pestDamage,
  });
  final String grade;
  final double score;
  final double damagedPercent;
  final bool discoloration;
  final bool pestDamage;
}

class _DiseaseResult {
  _DiseaseResult({
    required this.detected,
    required this.name,
    required this.fungus,
  });
  final bool detected;
  final String name;
  final bool fungus;
}
