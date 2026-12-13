import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/storage/prefs_store.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/auth/auth_model.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/main.dart';

class _MemoryPrefsStore implements PrefsStore {
  final Map<String, Object> values = {};

  @override
  Future<void> remove(String key) async => values.remove(key);

  @override
  Future<void> setBool(String key, bool value) async => values[key] = value;

  @override
  Future<void> setString(String key, String value) async => values[key] = value;
}

class _FakeSecureStore extends SecureStore {
  String? token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async => token = null;
}

class _MemoryUsersCache extends UsersCache {
  List<User>? saved;

  @override
  Future<void> save(List<User> list) async {
    saved = List<User>.from(list);
  }

  @override
  Future<List<User>?> load() async => saved;
}

void main() {
  testWidgets(
    'Login saves token, attaches Authorization header, and Sign out returns to Login',
    (tester) async {
      final prefs = _MemoryPrefsStore();
      final store = _FakeSecureStore();
      String? seenAuthHeader;
      final client = MockClient((request) async {
        seenAuthHeader = request.headers['Authorization'];
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'name': 'Leanne Graham',
              'username': 'Bret',
              'email': 'Sincere@april.biz',
              'address': {
                'street': 'Kulas Light',
                'suite': 'Apt. 556',
                'city': 'Gwenborough',
                'zipcode': '92998-3874',
                'geo': {'lat': '-37.3159', 'lng': '81.1496'},
              },
              'phone': '1-770-736-8031 x56442',
              'website': 'hildegard.org',
              'company': {
                'name': 'Romaguera-Crona',
                'catchPhrase': 'Multi-layered client-server neural-net',
              },
            },
          ]),
          200,
        );
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => SettingsModel(null, dark: false, store: prefs),
            ),
            ChangeNotifierProvider(create: (_) => AuthModel(store)),
            ChangeNotifierProvider(
              create: (_) => UsersModel(
                HttpUserRepository(
                  ApiClient(client, store),
                  _MemoryUsersCache(),
                ),
              ),
            ),
          ],
          child: const App(),
        ),
      );

      expect(find.text('Sign in'), findsNWidgets(2));
      await tester.enterText(
        find.byKey(const ValueKey('login-email')),
        'rassul@kbtu.kz',
      );
      await tester.enterText(
        find.byKey(const ValueKey('login-password')),
        'secret123',
      );
      await tester.tap(find.byKey(const ValueKey('login-submit')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(store.token, startsWith('tok_'));
      expect(seenAuthHeader, 'Bearer ${store.token}');
      expect(find.text('Leanne Graham'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('settings-button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('dark-mode-switch')));
      await tester.pumpAndSettle();
      expect(prefs.values['darkMode'], isTrue);

      await tester.tap(find.byKey(const ValueKey('sign-out-tile')));
      await tester.pumpAndSettle();

      expect(store.token, isNull);
      expect(find.text('Welcome back'), findsOneWidget);
    },
  );
}
