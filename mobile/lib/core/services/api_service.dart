import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/scan_result_model.dart';
import '../constants/app_constants.dart';

/// REST API client for cloud-based grain analysis and chatbot.
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.defaultApiBaseUrl,
      connectTimeout: AppConstants.apiTimeout,
      receiveTimeout: AppConstants.apiTimeout,
      headers: {'Content-Type': 'application/json'},
    ),
  );

  String? _authToken;

  void setAuthToken(String? token) {
    _authToken = token;
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      _dio.options.headers.remove('Authorization');
    }
  }

  Future<bool> isConnected() async {
    final result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  Future<ScanResultModel> analyzeGrain(String imagePath) async {
    final formData = FormData.fromMap({
      'image': await MultipartFile.fromFile(
        imagePath,
        filename: 'grain_scan.jpg',
      ),
    });

    final response = await _dio.post('/analyze', data: formData);
    final data = response.data as Map<String, dynamic>;
    return ScanResultModel.fromJson({
      ...data,
      'id': data['id'] ?? const Uuid().v4(),
      'imagePath': imagePath,
      'createdAt': DateTime.now().toIso8601String(),
      'isOffline': false,
    });
  }

  Future<String> chatCompletion(String message, {String? language}) async {
    final response = await _dio.post('/chat', data: {
      'message': message,
      'language': language ?? 'en',
    });
    return response.data['reply'] as String;
  }

  Future<Map<String, double>> getMarketPrices() async {
    final response = await _dio.get('/market-prices');
    return Map<String, double>.from(
      (response.data as Map).map(
        (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
      ),
    );
  }
}
