import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app_logger.dart';
import 'l10n/app_localizations.dart';

/// Last-resort UI shown when a widget subtree fails to build.
class ErrorBoundaryScreen extends StatelessWidget {
  const ErrorBoundaryScreen({super.key, required this.exception});

  final Object exception;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 16),
              Text(
                l10n?.errorTitle ?? 'Something went wrong',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n?.errorHint ?? 'Restart the app — the problem was logged.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Installs the global error handlers. Call once, before `runApp`.
///
/// Everything caught here is logged through [logger]; user-facing recovery is
/// the [ErrorBoundaryScreen], never a red error screen.
void installErrorBoundary() {
  final FlutterExceptionHandler? originalOnError = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    logger.e(
      'Uncaught Flutter error',
      error: details.exception,
      stackTrace: details.stack,
    );
    if (originalOnError != null) {
      originalOnError(details);
    } else {
      FlutterError.presentError(details);
    }
  };

  // Errors thrown outside the widget tree (async gaps, timers, platform code).
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    logger.e('Uncaught platform error', error: error, stackTrace: stack);
    return true; // handled: logged, and the boundary screen is already up.
  };

  ErrorWidget.builder = (FlutterErrorDetails details) =>
      ErrorBoundaryScreen(exception: details.exception);
}
