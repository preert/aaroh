import 'package:aaroh/app.dart';
import 'package:aaroh/error_boundary.dart';
import 'package:aaroh/firebase_config.dart';
import 'package:aaroh/flavor.dart';
import 'package:aaroh/l10n/app_localizations.dart';
import 'package:aaroh/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the home screen in English', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AarohApp()));
    await tester.pumpAndSettle();

    expect(find.text('Aaroh'), findsOneWidget);
    expect(find.text('Question papers, offline.'), findsOneWidget);
  });

  testWidgets('switches language to Gujarati and back', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AarohApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    expect(find.text('આરોહ'), findsOneWidget);
    expect(find.text('પ્રશ્નપત્રો, ઑફલાઇન.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    expect(find.text('Question papers, offline.'), findsOneWidget);
  });

  testWidgets('error boundary screen shows the localized message', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ErrorBoundaryScreen(exception: StateError('boom')),
        ),
      ),
    );

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.textContaining('logged'), findsOneWidget);
  });

  test('light and dark themes are both wired', () {
    expect(lightTheme.brightness, Brightness.light);
    expect(darkTheme.brightness, Brightness.dark);
  });

  test('each flavor selects its own Firebase project', () {
    // Exact project IDs are placeholders in CI and real values on a
    // configured machine (never committed), so assert the mapping instead
    // of the values: three flavors must resolve to three distinct,
    // non-empty projects.
    final projectIds = {
      for (final flavor in Flavor.values) firebaseOptionsFor(flavor).projectId,
    };
    expect(projectIds.length, Flavor.values.length);
    expect(projectIds.every((id) => id.isNotEmpty), isTrue);
    // No FLAVOR dart-define in tests: the safe default is dev.
    expect(Flavor.current, Flavor.dev);
  });
}
