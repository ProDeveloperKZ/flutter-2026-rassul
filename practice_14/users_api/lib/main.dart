import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/users/fake_user_repository.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_cache.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool(SettingsModel.darkModeKey) ?? false;
  final city = await prefs.getString(SettingsModel.cityFilterKey);
  final rawAvatarPath = await prefs.getString(SettingsModel.avatarPathKey);
  final devApiHost = await prefs.getString(SettingsModel.devApiHostKey);
  final avatarPath = (rawAvatarPath != null && File(rawAvatarPath).existsSync())
      ? rawAvatarPath
      : null;

  const secureStore = SecureStore();
  final initialToken = await secureStore.readToken();

  final settingsModel = SettingsModel(
    prefs,
    dark: dark,
    city: city,
    avatarPath: avatarPath,
    devApiHost: devApiHost,
  );

  final api = ApiClient.live(
    secureStore,
    host: Env.host,
    hostResolver: () => settingsModel.devApiHost ?? Env.host,
  );
  final cache = UsersCache();
  final UserRepository repo = Env.useFakes
      ? FakeUserRepository()
      : HttpUserRepository(api, cache);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsModel),
        ChangeNotifierProvider(
          create: (_) => AuthModel(secureStore, initialToken: initialToken),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final model = UsersModel(repo);
            if (initialToken != null && initialToken.isNotEmpty) {
              unawaited(model.load());
            }
            return model;
          },
        ),
      ],
      child: const App(),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsModel>().dark;
    final signedIn = context.watch<AuthModel>().signedIn;

    return MaterialApp(
      title: 'Users',
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      home: signedIn ? const UsersScreen() : const LoginScreen(),
    );
  }
}
