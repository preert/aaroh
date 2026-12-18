import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'app_logger.dart';
import 'error_boundary.dart';
import 'firebase_config.dart';
import 'flavor.dart';

Future<void> main() async {
  installErrorBoundary();
  logger.i('Starting Aaroh (flavor: ${Flavor.current.name})');
  await _initFirebase();
  runApp(const ProviderScope(child: AarohApp()));
}

/// Initializes Firebase for this flavor's project (task 0.7).
///
/// A missing or placeholder config (clean checkout, CI) must not block
/// startup: the failure is logged and the app runs without a backend until
/// real config is present.
Future<void> _initFirebase() async {
  try {
    await Firebase.initializeApp(options: currentFirebaseOptions);
    logger.i(
      'Firebase initialized (project: ${currentFirebaseOptions.projectId})',
    );
  } catch (error, stackTrace) {
    logger.w(
      'Firebase initialization failed, continuing without it',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
