import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/storage/prefs_store.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(
    SharedPreferencesAsync? prefs, {
    required this._dark,
    String? city,
    String? avatarPath,
    String? devApiHost,
    PrefsStore? store,
  }) : _store = store ?? SharedPrefsStore(prefs ?? SharedPreferencesAsync()),
       _city = (city == null || city.isEmpty) ? null : city,
       _avatarPath = (avatarPath == null || avatarPath.isEmpty)
           ? null
           : avatarPath,
       _devApiHost = (devApiHost == null || devApiHost.isEmpty)
           ? null
           : devApiHost;

  static const String darkModeKey = 'darkMode';
  static const String cityFilterKey = 'cityFilter';
  static const String avatarPathKey = 'avatarPath';
  static const String devApiHostKey = 'devApiHost';

  final PrefsStore _store;

  bool _dark;
  String? _city;
  String? _avatarPath;
  String? _devApiHost;

  bool get dark => _dark;
  String? get city => _city;
  String? get avatarPath => _avatarPath;
  String? get devApiHost => _devApiHost;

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

  Future<void> setDevApiHost(String? host) async {
    final normalized = (host == null || host.trim().isEmpty)
        ? null
        : host.trim();
    _devApiHost = normalized;
    notifyListeners();
    if (normalized == null) {
      await _store.remove(devApiHostKey);
    } else {
      await _store.setString(devApiHostKey, normalized);
    }
  }
}
