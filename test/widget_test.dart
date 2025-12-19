import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifecare_plus/main.dart';

void main() {
  testWidgets('LifeCare+ app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame
    await tester.pumpWidget(const LifeCarePlus());

    // Wait for any animations or async operations
    await tester.pumpAndSettle();

    // Verify that the LifeCare+ app loads without crashing
    expect(find.byType(MaterialApp), findsOneWidget);

    // Verify the app has some basic text
    expect(find.textContaining('LifeCare'), findsWidgets);
  });
}
