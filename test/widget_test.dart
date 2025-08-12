// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:app_porta_segura/main.dart';

void main() {
  testWidgets('Smoke test for AppPortaSegura', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // Note: This is a basic test and will not work fully without mocking Firebase.
    // The main purpose is to remove the compile error.
    await tester.pumpWidget(const AppPortaSegura());

    // Verifies that the login screen shows the app name.
    expect(find.text('Porta Segura'), findsOneWidget);
  });
}
