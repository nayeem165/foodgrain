import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/services/local_storage_service.dart';
import '../../core/services/ml_service.dart';
import '../models/scan_result_model.dart';

class ScanRepository {
  final _firestore = FirebaseFirestore.instance;
  final _ml = MLService.instance;

  Future<ScanResultModel> analyzeAndSave({
    required String imagePath,
    required bool preferOffline,
  }) async {
    final result = await _ml.analyzeImage(
      imagePath: imagePath,
      preferOffline: preferOffline,
    );

    await LocalStorageService.saveScan(result);

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      try {
        await _firestore
            .collection('users')
            .doc(uid)
            .collection('scans')
            .doc(result.id)
            .set(result.toJson());
      } catch (_) {}
    }

    return result;
  }

  Future<List<ScanResultModel>> getAllScans() async {
    final local = LocalStorageService.getAllScans();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return local;

    try {
      final snap = await _firestore
          .collection('users')
          .doc(uid)
          .collection('scans')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();

      final remote = snap.docs
          .map((d) => ScanResultModel.fromJson(d.data()))
          .toList();

      final merged = <String, ScanResultModel>{
        for (final s in [...local, ...remote]) s.id: s,
      };
      return merged.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return local;
    }
  }

  Future<ScanResultModel?> getScan(String id) async {
    return LocalStorageService.getScan(id) ??
        await _fetchRemoteScan(id);
  }

  Future<ScanResultModel?> _fetchRemoteScan(String id) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    try {
      final doc = await _firestore
          .collection('users')
          .doc(uid)
          .collection('scans')
          .doc(id)
          .get();
      if (!doc.exists) return null;
      return ScanResultModel.fromJson(doc.data()!);
    } catch (_) {
      return null;
    }
  }
}
