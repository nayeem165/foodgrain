import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/scan_result_model.dart';
import '../../data/repositories/scan_repository.dart';

final scanRepositoryProvider = Provider<ScanRepository>((ref) {
  return ScanRepository();
});

final scansProvider = FutureProvider<List<ScanResultModel>>((ref) async {
  return ref.watch(scanRepositoryProvider).getAllScans();
});

final scanByIdProvider =
    FutureProvider.family<ScanResultModel?, String>((ref, id) async {
  return ref.watch(scanRepositoryProvider).getScan(id);
});

final scanControllerProvider =
    StateNotifierProvider<ScanController, AsyncValue<ScanResultModel?>>((ref) {
  return ScanController(ref);
});

class ScanController extends StateNotifier<AsyncValue<ScanResultModel?>> {
  ScanController(this._ref) : super(const AsyncValue.data(null));
  final Ref _ref;

  Future<ScanResultModel> analyzeImage({
    required String imagePath,
    required bool preferOffline,
  }) async {
    state = const AsyncValue.loading();
    try {
      final result = await _ref.read(scanRepositoryProvider).analyzeAndSave(
            imagePath: imagePath,
            preferOffline: preferOffline,
          );
      state = AsyncValue.data(result);
      _ref.invalidate(scansProvider);
      return result;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}
