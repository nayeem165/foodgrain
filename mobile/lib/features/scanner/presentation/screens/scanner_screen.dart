import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:grainvision_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/scan_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/loading_overlay.dart';

class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  bool _isProcessing = false;
  String? _previewPath;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) return;
      _cameraController = CameraController(
        _cameras!.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await _cameraController!.initialize();
      if (mounted) setState(() {});
    } catch (_) {}
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<String> _saveTempFile(XFile file) async {
    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/scan_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(file.path).copy(path);
    return path;
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      final path = await _saveTempFile(file);
      setState(() => _previewPath = path);
    }
  }

  Future<void> _capturePhoto() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      await _pickFromGallery();
      return;
    }
    final file = await _cameraController!.takePicture();
    final path = await _saveTempFile(file);
    setState(() => _previewPath = path);
  }

  Future<void> _analyze() async {
    if (_previewPath == null) return;
    setState(() => _isProcessing = true);

    try {
      final offline = ref.read(offlineModeProvider);
      final result = await ref.read(scanControllerProvider.notifier).analyzeImage(
            imagePath: _previewPath!,
            preferOffline: offline,
          );
      if (mounted) {
        context.push('/result?id=${result.id}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Analysis failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final initialized =
        _cameraController != null && _cameraController!.value.isInitialized;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.scanner)),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primaryGreen, width: 3),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _previewPath != null
                      ? Image.file(File(_previewPath!), fit: BoxFit.cover)
                      : initialized
                          ? CameraPreview(_cameraController!)
                          : Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.camera_alt,
                                      size: 64, color: AppColors.earthTan),
                                  const SizedBox(height: 8),
                                  const Text('Camera unavailable — use gallery'),
                                ],
                              ),
                            ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickFromGallery,
                        icon: const Icon(Icons.photo_library),
                        label: Text(l10n.uploadGallery),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _previewPath == null
                            ? _capturePhoto
                            : _analyze,
                        icon: Icon(
                          _previewPath == null
                              ? Icons.camera
                              : Icons.analytics,
                        ),
                        label: Text(
                          _previewPath == null ? 'Capture' : l10n.scanGrain,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (_previewPath != null)
                TextButton(
                  onPressed: () => setState(() => _previewPath = null),
                  child: const Text('Retake'),
                ),
              const SizedBox(height: 16),
            ],
          ),
          if (_isProcessing) LoadingOverlay(message: l10n.analyzing),
        ],
      ),
    );
  }
}
