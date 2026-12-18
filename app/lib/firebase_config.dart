import 'package:firebase_core/firebase_core.dart';

import 'firebase_options_dev.dart' as dev;
import 'firebase_options_prod.dart' as prod;
import 'firebase_options_stage.dart' as stage;
import 'flavor.dart';

/// Per-flavor Firebase configuration (ADR-0001, tasks 0.6/0.7).
///
/// The `firebase_options_<flavor>.dart` files are generated locally from the
/// committed `.example` placeholders (`scripts/init-firebase-config.sh`) and
/// are **never committed** — see `app/.gitignore`. Task 0.7 replaces the
/// placeholders with real project values and calls `Firebase.initializeApp`.
FirebaseOptions firebaseOptionsFor(Flavor flavor) => switch (flavor) {
  Flavor.dev => dev.firebaseOptionsDev,
  Flavor.stage => stage.firebaseOptionsStage,
  Flavor.prod => prod.firebaseOptionsProd,
};

/// The configuration of the flavor this build runs under.
FirebaseOptions get currentFirebaseOptions =>
    firebaseOptionsFor(Flavor.current);
