import 'package:aaroh/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('launches and switches language', (tester) async {
    // main() installs the error boundary, which overrides ErrorWidget.builder;
    // flutter_test requires it restored before the test body returns.
    final errorWidgetBuilderBefore = ErrorWidget.builder;

    await app.main();
    await tester.pumpAndSettle();

    expect(find.text('Question papers, offline.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    expect(find.text('પ્રશ્નપત્રો, ઑફલાઇન.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    expect(find.text('Question papers, offline.'), findsOneWidget);

    ErrorWidget.builder = errorWidgetBuilderBefore;
  });
}
