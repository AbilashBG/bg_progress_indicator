import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bg_progress_indicator/bg_progress_indicator.dart';

void main() {
  testWidgets('BGProgressIndicator renders correctly',
      (WidgetTester tester) async {

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BGProgressIndicator(
            percentage: 50,
            showPercentageText: true,
            tag: "Test",
          ),
        ),
      ),
    );

    // Verify percentage text appears
    expect(find.text("50"), findsOneWidget);

    // Verify tag appears
    expect(find.text("Test"), findsOneWidget);
  });

  test('IndicatorRangeColor asserts correctly', () {
    expect(
      () => const IndicatorRangeColor(
        start: 0,
        end: 50,
        color: Colors.red,
      ),
      returnsNormally,
    );
  });
}