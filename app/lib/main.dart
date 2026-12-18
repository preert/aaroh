import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'app_logger.dart';
import 'error_boundary.dart';
import 'flavor.dart';

void main() {
  installErrorBoundary();
  logger.i('Starting Aaroh (flavor: ${Flavor.current.name})');
  runApp(const ProviderScope(child: AarohApp()));
}
