import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:warmup_1_counter/counter_model.dart';
import 'package:warmup_1_counter/main.dart';

void main() {
  test('CounterModel increments cleanly', () {
    final model = CounterModel();
    expect(model.count, 0);
    model.increment();
    expect(model.count, 1);
  });

  testWidgets('Both screens share and mutate the same CounterModel count', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CounterModel(),
        child: const WarmupCounterApp(),
      ),
    );

    expect(find.text('Count: 0'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('inc-screen-1')));
    await tester.pump();
    expect(find.text('Count: 1'), findsOneWidget);

    await tester.tap(find.text('Open Screen 2'));
    await tester.pumpAndSettle();
    expect(find.text('Shared count: 1'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('inc-screen-2')));
    await tester.pump();
    expect(find.text('Shared count: 2'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Count: 2'), findsOneWidget);
  });
}
