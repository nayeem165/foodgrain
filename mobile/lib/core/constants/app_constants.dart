/// Application-wide constants.
class AppConstants {
  AppConstants._();

  static const String appName = 'GrainVision AI';
  static const String appTagline = 'Smart Grain Analysis';

  // API
  static const String defaultApiBaseUrl = 'http://10.0.2.2:3000/api';
  static const Duration apiTimeout = Duration(seconds: 30);

  // ML
  static const String tfliteModelPath = 'assets/models/grain_classifier.tflite';
  static const String tfliteLabelsPath = 'assets/models/labels.txt';
  static const int inputSize = 224;

  // Storage keys
  static const String scansBoxName = 'scans';
  static const String settingsBoxName = 'settings';
  static const String themeKey = 'theme_mode';
  static const String localeKey = 'locale';
  static const String offlineModeKey = 'offline_mode';

  // Quality grades
  static const List<String> qualityGrades = ['Premium', 'Medium', 'Low'];

  // Supported grain types for demo fallback
  static const List<String> grainTypes = [
    'Rice',
    'Wheat',
    'Maize',
    'Barley',
    'Millet',
    'Oats',
    'Lentils',
    'Beans',
    'Corn',
    'Pulses',
    'Sorghum',
    'Quinoa',
  ];
}
