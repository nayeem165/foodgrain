import 'package:hive_flutter/hive_flutter.dart';

import '../../data/models/scan_result_model.dart';
import '../constants/app_constants.dart';

/// Hive-based local storage for offline scans and settings.
class LocalStorageService {
  static late Box<dynamic> _scansBox;
  static late Box<dynamic> _settingsBox;

  static Future<void> init() async {
    _scansBox = await Hive.openBox(AppConstants.scansBoxName);
    _settingsBox = await Hive.openBox(AppConstants.settingsBoxName);
  }

  static Future<void> saveScan(ScanResultModel scan) async {
    await _scansBox.put(scan.id, scan.toJson());
  }

  static List<ScanResultModel> getAllScans() {
    return _scansBox.values
        .map((e) => ScanResultModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  static ScanResultModel? getScan(String id) {
    final data = _scansBox.get(id);
    if (data == null) return null;
    return ScanResultModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  static Future<void> deleteScan(String id) async {
    await _scansBox.delete(id);
  }

  static Future<void> setSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  static T? getSetting<T>(String key, {T? defaultValue}) {
    return _settingsBox.get(key, defaultValue: defaultValue) as T?;
  }
}
