import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flash/main.dart';

void main() {
  testWidgets('App builds successfully with dark/light mode', (
    WidgetTester tester,
  ) async {
    // Build the app with dark mode OFF
    await tester.pumpWidget(const MyApp(initialDarkMode: false));

    // Wait for any animations/frame
    await tester.pumpAndSettle();

    // Verify that the MaterialApp exists
    expect(find.byType(MaterialApp), findsOneWidget);

    // Verify that dark mode is OFF
    final MaterialApp app = tester.widget(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);

    // Now rebuild the app with dark mode ON
    await tester.pumpWidget(const MyApp(initialDarkMode: true));
    await tester.pumpAndSettle();

    final MaterialApp darkApp = tester.widget(find.byType(MaterialApp));
    expect(darkApp.themeMode, ThemeMode.dark);
  });
}
