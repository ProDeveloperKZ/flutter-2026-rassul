import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'users_cache.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
  void close();
}

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = await _fetchAll();
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  Future<List<User>> _fetchAll() async {
    final uri = Uri.https(_api.activeHost, '/users');
    final decoded = await _api.get(uri);
    try {
      final list = decoded as List<dynamic>;
      return list
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TypeError catch (e) {
      throw BadResponseException('users: $e');
    } on FormatException catch (e) {
      throw BadResponseException('users: $e');
    }
  }

  @override
  Future<User> getById(int id) async {
    final uri = Uri.https(_api.activeHost, '/users/$id');
    final decoded = await _api.get(uri);
    try {
      return User.fromJson(decoded as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('users/$id: $e');
    } on FormatException catch (e) {
      throw BadResponseException('users/$id: $e');
    }
  }

  @override
  Future<User> create(User draft) async {
    final uri = Uri.https(_api.activeHost, '/users');
    final decoded = await _api.post(
      uri,
      body: draft.toJson(),
      expectedStatus: 201,
    );
    try {
      return User.fromJson(decoded as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('users/create: $e');
    } on FormatException catch (e) {
      throw BadResponseException('users/create: $e');
    }
  }

  @override
  void close() => _api.close();
}
