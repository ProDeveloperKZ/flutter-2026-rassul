import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/storage/prefs_store.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/auth/auth_model.dart';
import 'package:users_api/features/profile/profile_screen.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_detail_screen.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/main.dart';

class _SlowPrefsStore implements PrefsStore {
  final Completer<void> writeCompleter = Completer<void>();
  final Map<String, Object> values = {};

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }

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
  Future<void> saveToken(String value) async {
    token = value;
  }

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async {
    token = null;
  }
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

List<Map<String, dynamic>> _sampleUsers() => [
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
  {
    'id': 2,
    'name': 'Ervin Howell',
    'username': 'Antonette',
    'email': 'Shanna@melissa.tv',
    'address': {
      'street': 'Victor Plains',
      'suite': 'Suite 879',
      'city': 'Wisokyburgh',
      'zipcode': '90566-7771',
      'geo': {'lat': '-43.9509', 'lng': '-34.4618'},
    },
    'phone': '010-692-6593 x09125',
    'website': 'anastasia.net',
    'company': {
      'name': 'Deckow-Crist',
      'catchPhrase': 'Proactive didactic contingency',
    },
  },
];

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

  testWidgets(
    'App starts in dark mode from frame 1 when preloaded before runApp',
    (tester) async {
      final prefs = _SlowPrefsStore();
      final store = _FakeSecureStore('tok_saved');
      final client = MockClient(
        (_) async => http.Response(jsonEncode(_sampleUsers()), 200),
      );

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
                final users = UsersModel(
                  HttpUserRepository(
                    ApiClient(client, store),
                    _MemoryUsersCache(),
                  ),
                );
                unawaited(users.load());
                return users;
              },
            ),
          ],
          child: const App(),
        ),
      );

      // Frame 1 is already dark — no flash of light theme.
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.dark);

      await tester.pumpAndSettle();
      expect(find.text('Ervin Howell'), findsOneWidget);
      expect(find.text('Leanne Graham'), findsNothing);
      expect(find.text('City: Wisokyburgh'), findsOneWidget);
    },
  );

  testWidgets(
    'Login saves token, Settings dark/city & Sign out returns to Login',
    (tester) async {
      final prefs = _SlowPrefsStore();
      final store = _FakeSecureStore();
      String? seenAuthHeader;
      final client = MockClient((request) async {
        seenAuthHeader = request.headers['Authorization'];
        return http.Response(jsonEncode(_sampleUsers()), 200);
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

  testWidgets(
    'Offline cache banner shows only when fromCache is true and clears on online Retry',
    (tester) async {
      var online = true;
      final client = MockClient((_) async {
        if (!online) {
          throw const SocketException('Offline');
        }
        return http.Response(jsonEncode(_sampleUsers()), 200);
      });

      final store = _FakeSecureStore('tok_1');
      final cache = _MemoryUsersCache();
      final usersModel = UsersModel(
        HttpUserRepository(ApiClient(client, store), cache),
      );
      await usersModel.load();

      // Simulate restart in airplane mode with populated cache.
      online = false;
      final offlineModel = UsersModel(
        HttpUserRepository(ApiClient(client, store), cache),
      );
      unawaited(offlineModel.load());

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) =>
                  SettingsModel(null, dark: false, store: _SlowPrefsStore()),
            ),
            ChangeNotifierProvider(
              create: (_) => AuthModel(store, initialToken: 'tok_1'),
            ),
            ChangeNotifierProvider.value(value: offlineModel),
          ],
          child: const App(),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('offline-cache-banner')),
        findsOneWidget,
      );
      expect(find.text('Saved data · no connection'), findsOneWidget);
      expect(find.text('Leanne Graham'), findsOneWidget);

      // Retry while still offline keeps cached items and banner.
      await tester.tap(find.byKey(const ValueKey('banner-retry-button')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('offline-cache-banner')),
        findsOneWidget,
      );

      // Back online -> Retry clears banner.
      online = true;
      await tester.tap(find.byKey(const ValueKey('banner-retry-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('offline-cache-banner')), findsNothing);
      expect(find.text('Leanne Graham'), findsOneWidget);
    },
  );

  testWidgets(
    'ProfileScreen handles granted, cancel (null), denied, and permanentlyDenied',
    (tester) async {
      final docsDir = Directory.systemTemp.createTempSync('profile_docs_');
      final sourceDir = Directory.systemTemp.createTempSync('profile_src_');
      addTearDown(() {
        docsDir.deleteSync(recursive: true);
        sourceDir.deleteSync(recursive: true);
      });

      // Valid 1x1 transparent PNG so FileImage decodes cleanly if rendered.
      final sampleImg =
          File('${sourceDir.path}${Platform.pathSeparator}cam.jpg')
            ..writeAsBytesSync(
              base64Decode(
                'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
              ),
            );

      var nextStatus = PermissionStatus.denied;
      XFile? nextPick;
      var openedSettings = false;
      final prefs = _SlowPrefsStore();
      final settings = SettingsModel(null, dark: false, store: prefs);

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: settings,
          child: MaterialApp(
            home: ProfileScreen(
              requestCameraPermission: () async => nextStatus,
              openSettings: () async {
                openedSettings = true;
                return true;
              },
              pickImage: (_) async => nextPick,
              documentsDirectory: () async => docsDir,
              copyImage: (source, target) async {
                File(source).copySync(target);
              },
            ),
          ),
        ),
      );

      // 1. Denied -> SnackBar explanation
      await tester.tap(find.byKey(const ValueKey('take-photo-button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Camera permission is needed to take a profile photo.'),
        findsOneWidget,
      );

      // 2. Permanently denied -> custom AlertDialog -> Open settings
      nextStatus = PermissionStatus.permanentlyDenied;
      await tester.tap(find.byKey(const ValueKey('take-photo-button')));
      await tester.pumpAndSettle();
      expect(find.text('Camera permission required'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('open-settings-button')));
      await tester.pumpAndSettle();
      expect(openedSettings, isTrue);

      // 3. Granted + user cancels picker (null) -> no crash, no path saved
      nextStatus = PermissionStatus.granted;
      nextPick = null;
      await tester.tap(find.byKey(const ValueKey('take-photo-button')));
      await tester.pumpAndSettle();
      expect(settings.avatarPath, isNull);

      // 4. Granted + valid image -> copied to Documents/avatar.jpg & saved in prefs
      nextPick = XFile(sampleImg.path);
      await tester.tap(find.byKey(const ValueKey('take-photo-button')));
      await tester.pumpAndSettle();
      expect(settings.avatarPath, endsWith('avatar.jpg'));
      expect(File(settings.avatarPath ?? '').existsSync(), isTrue);
      expect(prefs.values[SettingsModel.avatarPathKey], settings.avatarPath);
    },
  );

  testWidgets(
    'UserDetailScreen launches mailto, tel (phoneDigits), https and handles false',
    (tester) async {
      final launched = <Uri>[];
      var shouldSucceed = true;
      final user = User.fromJson(_sampleUsers().first);

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) =>
              AuthModel(_FakeSecureStore('tok_1'), initialToken: 'tok_1'),
          child: MaterialApp(
            home: UserDetailScreen(
              user: user,
              urlLauncher: (uri) async {
                launched.add(uri);
                return shouldSucceed;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const ValueKey('detail-email-tile')));
      await tester.tap(find.byKey(const ValueKey('detail-phone-tile')));
      await tester.tap(find.byKey(const ValueKey('detail-website-tile')));
      await tester.pumpAndSettle();

      expect(launched, [
        Uri(scheme: 'mailto', path: 'Sincere@april.biz'),
        Uri(scheme: 'tel', path: '1770736803156442'),
        Uri.parse('https://hildegard.org'),
      ]);

      shouldSucceed = false;
      await tester.tap(find.byKey(const ValueKey('detail-website-tile')));
      await tester.pumpAndSettle();
      expect(find.text('No app can open this'), findsOneWidget);
    },
  );
}
