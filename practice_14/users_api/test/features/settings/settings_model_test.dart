import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/storage/prefs_store.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/auth/auth_model.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/main.dart';

import '../../fakes/fake_user_repository.dart';

class _SlowPrefsStore implements PrefsStore {
  final Completer<void> writeCompleter = Completer<void>();
  final Map<String, Object> values = {};

  @override
  Future<void> remove(String key) async => values.remove(key);

  @override
  Future<void> setBool(String key, bool value) {
    values[key] = value;
    return writeCompleter.future;
  }

  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }
}

class _FakeSecureStore extends SecureStore {
  _FakeSecureStore([this.token]);

  String? token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async => token = null;
}

void main() {
  test('SettingsModel notifies synchronously before disk write finishes', () {
    final prefs = _SlowPrefsStore();
    final model = SettingsModel(null, dark: false, store: prefs);

    var notifications = 0;
    model.addListener(() => notifications++);

    unawaited(model.setDark(true));
    expect(model.dark, isTrue);
    expect(notifications, 1);
    expect(prefs.writeCompleter.isCompleted, isFalse);

    prefs.writeCompleter.complete();
  });

  test('SettingsModel persists and clears devApiHost', () async {
    final prefs = _SlowPrefsStore();
    final model = SettingsModel(null, dark: false, store: prefs);

    await model.setDevApiHost('10.0.2.2:8080');
    expect(model.devApiHost, '10.0.2.2:8080');
    expect(prefs.values[SettingsModel.devApiHostKey], '10.0.2.2:8080');

    await model.setDevApiHost(null);
    expect(model.devApiHost, isNull);
    expect(prefs.values.containsKey(SettingsModel.devApiHostKey), isFalse);
  });

  testWidgets(
    'App starts in dark mode from frame 1 when preloaded before runApp',
    (tester) async {
      final prefs = _SlowPrefsStore();
      final store = _FakeSecureStore('tok_saved');

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => SettingsModel(
                null,
                dark: true,
                city: 'Wisokyburgh',
                store: prefs,
              ),
            ),
            ChangeNotifierProvider(
              create: (_) => AuthModel(store, initialToken: 'tok_saved'),
            ),
            ChangeNotifierProvider(
              create: (_) {
                final users = UsersModel(FakeUserRepository());
                unawaited(users.load());
                return users;
              },
            ),
          ],
          child: const App(),
        ),
      );

      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.dark);

      await tester.pumpAndSettle();
      expect(find.text('Ervin Howell'), findsOneWidget);
      expect(find.text('Leanne Graham'), findsNothing);
      expect(find.text('City: Wisokyburgh'), findsOneWidget);
    },
  );
}
