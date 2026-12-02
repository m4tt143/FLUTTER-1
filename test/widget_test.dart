import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_calculator/main.dart';

void main() {
  Future<void> tapButton(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).last);
    await tester.pump();
  }

  testWidgets('calculates addition', (WidgetTester tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapButton(tester, '2');
    await tapButton(tester, '+');
    await tapButton(tester, '3');
    await tapButton(tester, '=');

    expect(find.byKey(const ValueKey('calculator-display')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('calculator-display'))).data,
      '5',
    );
  });

  testWidgets('shows an error when dividing by zero', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapButton(tester, '8');
    await tapButton(tester, '÷');
    await tapButton(tester, '0');
    await tapButton(tester, '=');

    expect(
      tester.widget<Text>(find.byKey(const ValueKey('calculator-display'))).data,
      'Error',
    );
    expect(find.text('Cannot divide by zero'), findsOneWidget);
  });
}
