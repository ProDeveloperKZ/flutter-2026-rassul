import 'dart:async';

import 'package:flutter/material.dart';

sealed class ItemsState {
  const ItemsState();
}

final class ItemsLoading extends ItemsState {
  const ItemsLoading();
}

final class ItemsError extends ItemsState {
  const ItemsError(this.message);

  final String message;
}

final class ItemsEmpty extends ItemsState {
  const ItemsEmpty();
}

final class ItemsData extends ItemsState {
  const ItemsData(this.items);

  final List<String> items;
}

abstract interface class ItemRepository {
  Future<List<String>> fetchAll();
}

class FakeItemRepository implements ItemRepository {
  FakeItemRepository({this.fail = false, this.empty = false});

  bool fail;
  bool empty;

  @override
  Future<List<String>> fetchAll() async {
    if (fail) throw Exception('Network unavailable');
    if (empty) return const [];
    return const ['Kyoto', 'Almaty', 'Oslo'];
  }
}

class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repository);

  final ItemRepository _repository;
  ItemsState _state = const ItemsLoading();

  ItemsState get state => _state;

  Future<void> load() async {
    _state = const ItemsLoading();
    notifyListeners();
    try {
      final items = await _repository.fetchAll();
      _state = items.isEmpty ? const ItemsEmpty() : ItemsData(items);
    } on Exception catch (e) {
      _state = ItemsError(e.toString());
    }
    notifyListeners();
  }
}

void main() {
  final model = ItemsModel(FakeItemRepository())..load();
  runApp(MaterialApp(home: ItemsScreen(model: model)));
}

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key, required this.model});

  final ItemsModel model;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fake List')),
      body: ListenableBuilder(
        listenable: model,
        builder: (context, _) => switch (model.state) {
          ItemsLoading() => const Center(child: CircularProgressIndicator()),
          ItemsError(:final message) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => unawaited(model.load()),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          ItemsEmpty() => const Center(child: Text('No items found.')),
          ItemsData(:final items) => ListView(
            children: [for (final item in items) ListTile(title: Text(item))],
          ),
        },
      ),
    );
  }
}
