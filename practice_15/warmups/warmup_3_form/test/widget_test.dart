import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warmup_3_form/main.dart';

void main() {
  test(
    'Pure validation functions accept valid inputs and reject bad inputs',
    () {
      expect(validateEmail(''), isNotNull);
      expect(validateEmail('bad'), isNotNull);
      expect(validateEmail('rassul@kbtu.kz'), isNull);

      expect(validateBudget('0'), isNotNull);
      expect(validateBudget('-50'), isNotNull);
      expect(validateBudget('1200'), isNull);
    },
  );

  testWidgets('TwoFieldFormScreen validates fields and submits summary', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: TwoFieldFormScreen()));

    await tester.tap(find.byKey(const ValueKey('submit-button')));
    await tester.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Budget must be positive'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('email-field')),
      'rassul@kbtu.kz',
    );
    await tester.enterText(find.byKey(const ValueKey('budget-field')), '1500');
    await tester.tap(find.byKey(const ValueKey('submit-button')));
    await tester.pump();
    expect(find.text('rassul@kbtu.kz · \$1500'), findsOneWidget);
  });
}
