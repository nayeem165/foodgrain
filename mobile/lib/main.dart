import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'core/services/local_storage_service.dart';
import 'core/services/ml_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await LocalStorageService.init();

  // Initialize Firebase when options are configured (see README).
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // App runs in offline/demo mode without Firebase credentials.
  }

  await MLService.instance.initialize();

  runApp(
    const ProviderScope(
      child: GrainVisionApp(),
    ),
  );
}
