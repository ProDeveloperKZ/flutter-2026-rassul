import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class PrefsStore {
  Future<void> setBool(String key, bool value);
  Future<void> setString(String key, String value);
  Future<void> remove(String key);
}

class SharedPrefsStore implements PrefsStore {
  const SharedPrefsStore(this._prefs);

  final SharedPreferencesAsync _prefs;

  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    SharedPreferencesAsync? prefs, {
    required this._dark,
    String? city,
    String? avatarPath,
    PrefsStore? store,
  }) : _store = store ?? SharedPrefsStore(prefs ?? SharedPreferencesAsync()),
       _city = (city == null || city.isEmpty) ? null : city,
       _avatarPath = (avatarPath == null || avatarPath.isEmpty)
           ? null
           : avatarPath;

  static const String darkModeKey = 'darkMode';
  static const String cityFilterKey = 'cityFilter';
  static const String avatarPathKey = 'avatarPath';

  final PrefsStore _store;

  bool _dark;
  String? _city;
  String? _avatarPath;

  bool get dark => _dark;
  String? get city => _city;
  String? get avatarPath => _avatarPath;

  Future<void> setDark(bool value) async {
    _dark = value;
    notifyListeners();
    await _store.setBool(darkModeKey, value);
  }

  Future<void> setCity(String? value) async {
    final normalized = (value == null || value.isEmpty) ? null : value;
    _city = normalized;
    notifyListeners();
    if (normalized == null) {
      await _store.remove(cityFilterKey);
    } else {
      await _store.setString(cityFilterKey, normalized);
    }
  }

  Future<void> setAvatarPath(String? path) async {
    final normalized = (path == null || path.isEmpty) ? null : path;
    _avatarPath = normalized;
    notifyListeners();
    if (normalized == null) {
      await _store.remove(avatarPathKey);
    } else {
      await _store.setString(avatarPathKey, normalized);
    }
  }
}
