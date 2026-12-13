import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warmup_2_fake_list/main.dart';

void main() {
  test('ItemsModel transitions between Error, Empty, and Data', () async {
    final repo = FakeItemRepository(fail: true);
    final model = ItemsModel(repo);

    await model.load();
    expect(model.state, isA<ItemsError>());

    repo.fail = false;
    repo.empty = true;
    await model.load();
    expect(model.state, isA<ItemsEmpty>());

    repo.empty = false;
    await model.load();
    expect(model.state, isA<ItemsData>());
  });

  testWidgets('ItemsScreen shows Error with Retry and recovers to Data', (
    tester,
  ) async {
    final repo = FakeItemRepository(fail: true);
    final model = ItemsModel(repo);
    await model.load();

    await tester.pumpWidget(MaterialApp(home: ItemsScreen(model: model)));
    expect(find.text('Retry'), findsOneWidget);

    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Kyoto'), findsOneWidget);
  });
}
