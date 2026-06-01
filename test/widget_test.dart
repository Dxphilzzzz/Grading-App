import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:banzon_gradeapp/widgets/animated_button.dart';

void main() {
  group('AnimatedButton Widget Tests', () {
    testWidgets('should render button text when not loading', (WidgetTester tester) async {
      bool wasPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 200,
                height: 60,
                child: AnimatedButton(
                  text: 'Submit Test',
                  onPressed: () {
                    wasPressed = true;
                  },
                ),
              ),
            ),
          ),
        ),
      );

      // Verify button text is displayed
      expect(find.text('Submit Test'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      // Tap button and verify callback
      await tester.tap(find.text('Submit Test'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 150));

      expect(wasPressed, isTrue);
    });

    testWidgets('should render progress indicator and not text when isLoading is true', (WidgetTester tester) async {
      bool wasPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 200,
                height: 60,
                child: AnimatedButton(
                  text: 'Submit Test',
                  isLoading: true,
                  onPressed: () {
                    wasPressed = true;
                  },
                ),
              ),
            ),
          ),
        ),
      );

      // Verify progress indicator is displayed, and text is hidden/not visible
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Submit Test'), findsNothing);

      // Tap button and verify callback is NOT triggered
      await tester.tap(find.byType(CircularProgressIndicator), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 150));

      expect(wasPressed, isFalse);
    });
  });
}
