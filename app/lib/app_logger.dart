import 'package:logger/logger.dart';

import 'flavor.dart';

/// App-wide logger: debug noise in dev, info and above in stage and prod.
///
/// Never log secrets, tokens or phone numbers (docs/SECURITY.md).
final Logger logger = Logger(
  level: Flavor.current == Flavor.dev ? Level.debug : Level.info,
  printer: PrettyPrinter(
    methodCount: 0,
    dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
  ),
);
