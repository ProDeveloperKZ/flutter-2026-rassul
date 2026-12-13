import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {String? initialToken}) : _token = initialToken;

  final SecureStore _store;
  String? _token;

  bool get signedIn {
    final token = _token;
    return token != null && token.isNotEmpty;
  }

  Future<void> login(String email, String password) async {
    final trimmedEmail = email.trim();
    if (password.length < 8) {
      throw ArgumentError('Password must contain at least 8 characters');
    }
    await Future<void>.delayed(const Duration(seconds: 1));
    final token = 'tok_${trimmedEmail.hashCode}';
    await _store.saveToken(token);
    _token = token;
    notifyListeners();
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    notifyListeners();
  }

  Future<String?> readDebugToken() => _store.readToken();
}
