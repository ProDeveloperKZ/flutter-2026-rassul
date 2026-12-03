import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

class _MemorySecureStore extends SecureStore {
  _MemorySecureStore([this._token]);

  String? _token;

  @override
  Future<void> saveToken(String token) async {
    _token = token;
  }

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> clear() async {
    _token = null;
  }
}

Map<String, dynamic> _sampleUserMap({
  int id = 1,
  String name = 'Leanne Graham',
}) {
  return {
    'id': id,
    'name': name,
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
  };
}

UsersCache _tempCache() {
  final dir = Directory.systemTemp.createTempSync('users_cache_test_');
  addTearDown(() {
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });
  return UsersCache(directoryProvider: () async => dir);
}

void main() {
  group('ApiClient & HttpUserRepository', () {
    test('getAll builds Uri.https, adds Authorization header when token saved, and caches', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        return http.Response(
          jsonEncode([
            _sampleUserMap(id: 1),
            _sampleUserMap(id: 2, name: 'Ervin Howell'),
          ]),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final store = _MemorySecureStore('tok_12345');
      final cache = _tempCache();
      final repo = HttpUserRepository(ApiClient(client, store), cache);
      addTearDown(repo.close);

      final result = await repo.getAll();
      expect(captured.url, Uri.https('jsonplaceholder.typicode.com', '/users'));
      expect(captured.headers['Accept'], 'application/json');
      expect(captured.headers['Authorization'], 'Bearer tok_12345');
      expect(result.fromCache, isFalse);
      expect(result.items, hasLength(2));
      expect(result.items.first.name, 'Leanne Graham');
      expect(result.items.last.id, 2);

      final cached = await cache.load();
      expect(cached, hasLength(2));
    });

    test('omits Authorization header when token is null and falls back to cache on NoConnectionException', () async {
      var online = true;
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        if (!online) {
          throw const SocketException('Airplane mode');
        }
        return http.Response(jsonEncode([_sampleUserMap(id: 1)]), 200);
      });

      final repo = HttpUserRepository(
        ApiClient(client, _MemorySecureStore()),
        _tempCache(),
      );
      addTearDown(repo.close);

      final fresh = await repo.getAll();
      expect(captured.headers.containsKey('Authorization'), isFalse);
      expect(fresh.fromCache, isFalse);

      online = false;
      final offline = await repo.getAll();
      expect(offline.fromCache, isTrue);
      expect(offline.items, hasLength(1));
      expect(offline.items.first.name, 'Leanne Graham');
    });

    test('getById(99) maps 404 body to NotFoundException', () async {
      final client = MockClient((request) async {
        expect(
          request.url,
          Uri.https('jsonplaceholder.typicode.com', '/users/99'),
        );
        return http.Response('{"error":"gone"}', 404);
      });

      final repo = HttpUserRepository(
        ApiClient(client, _MemorySecureStore()),
        _tempCache(),
      );
      addTearDown(repo.close);

      await expectLater(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test(
      'maps 401 to UnauthorizedException and 500 to ServerException',
      () async {
        final unauthorizedRepo = HttpUserRepository(
          ApiClient(
            MockClient((_) async => http.Response('', 401)),
            _MemorySecureStore(),
          ),
          _tempCache(),
        );
        addTearDown(unauthorizedRepo.close);

        await expectLater(
          unauthorizedRepo.getAll(),
          throwsA(isA<UnauthorizedException>()),
        );

        final serverErrorRepo = HttpUserRepository(
          ApiClient(
            MockClient((_) async => http.Response('fail', 500)),
            _MemorySecureStore(),
          ),
          _tempCache(),
        );
        addTearDown(serverErrorRepo.close);

        await expectLater(
          serverErrorRepo.getAll(),
          throwsA(
            isA<ServerException>().having((e) => e.status, 'status', 500),
          ),
        );
      },
    );

    test('maps SocketException("down") and TimeoutException to NoConnectionException when cache is empty', () async {
      final socketRepo = HttpUserRepository(
        ApiClient(
          MockClient((_) async => throw const SocketException('down')),
          _MemorySecureStore(),
        ),
        _tempCache(),
      );
      addTearDown(socketRepo.close);

      await expectLater(
        socketRepo.getAll(),
        throwsA(isA<NoConnectionException>()),
      );

      final timeoutRepo = HttpUserRepository(
        ApiClient(
          MockClient((_) => Completer<http.Response>().future),
          _MemorySecureStore(),
          timeout: const Duration(milliseconds: 50),
        ),
        _tempCache(),
      );
      addTearDown(timeoutRepo.close);

      await expectLater(
        timeoutRepo.getAll(),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test(
      'maps numeric geo.lat contract violation to BadResponseException',
      () async {
        final brokenUser = _sampleUserMap(id: 1);
        final address = brokenUser['address'] as Map<String, dynamic>;
        address['geo'] = {'lat': -37.3159, 'lng': '81.1496'};

        final repo = HttpUserRepository(
          ApiClient(
            MockClient(
              (_) async => http.Response(jsonEncode([brokenUser]), 200),
            ),
            _MemorySecureStore(),
          ),
          _tempCache(),
        );
        addTearDown(repo.close);

        await expectLater(
          repo.getAll(),
          throwsA(
            isA<BadResponseException>().having(
              (e) => e.detail,
              'detail',
              allOf(contains('users:'), contains('String')),
            ),
          ),
        );
      },
    );

    test(
      'maps malformed JSON and wrong field types to BadResponseException',
      () async {
        final invalidJsonRepo = HttpUserRepository(
          ApiClient(
            MockClient((_) async => http.Response('{not-json', 200)),
            _MemorySecureStore(),
          ),
          _tempCache(),
        );
        addTearDown(invalidJsonRepo.close);

        await expectLater(
          invalidJsonRepo.getById(1),
          throwsA(isA<BadResponseException>()),
        );

        final badField = _sampleUserMap(id: 1)..['id'] = '1';
        final wrongTypeRepo = HttpUserRepository(
          ApiClient(
            MockClient((_) async => http.Response(jsonEncode(badField), 200)),
            _MemorySecureStore(),
          ),
          _tempCache(),
        );
        addTearDown(wrongTypeRepo.close);

        await expectLater(
          wrongTypeRepo.getById(1),
          throwsA(
            isA<BadResponseException>().having(
              (e) => e.detail,
              'detail',
              contains('users/1:'),
            ),
          ),
        );
      },
    );

    test('create sends POST with JSON body and expects 201', () async {
      late http.Request captured;
      final client = MockClient((request) async {
        captured = request;
        final sent = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({...sent, 'id': 11}),
          201,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final repo = HttpUserRepository(
        ApiClient(client, _MemorySecureStore('tok_post')),
        _tempCache(),
      );
      addTearDown(repo.close);

      final draft = User.fromJson(_sampleUserMap(id: 0, name: 'Rassul'));
      final created = await repo.create(draft);

      expect(captured.method, 'POST');
      expect(captured.url, Uri.https('jsonplaceholder.typicode.com', '/users'));
      expect(captured.headers['Content-Type'], startsWith('application/json'));
      expect(captured.headers['Accept'], 'application/json');
      expect(captured.headers['Authorization'], 'Bearer tok_post');
      expect(created.id, 11);
      expect(created.name, 'Rassul');
    });
  });
}
