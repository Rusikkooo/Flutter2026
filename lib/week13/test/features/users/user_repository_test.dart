import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/http_user_repository.dart';

import '../../fakes/fake_users_cache.dart';

final sampleUser = <String, dynamic>{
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
    'bs': 'harness real-time e-markets',
  },
};

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  group('ApiClient headers', () {
    test('adds Authorization: Bearer when a token is stored', () async {
      final store = SecureStore();
      await store.saveToken('tok_123');
      late Map<String, String> sent;
      final client = MockClient((request) async {
        sent = request.headers;
        return http.Response(jsonEncode([sampleUser]), 200);
      });

      await HttpUserRepository(
        ApiClient(client, store),
        FakeUsersCache(),
      ).getAll();

      expect(sent['Authorization'], 'Bearer tok_123');
      expect(sent['Accept'], 'application/json');
    });

    test('sends no Authorization header when signed out', () async {
      final store = SecureStore();
      await store.saveToken('tok_123');
      await store.clear();
      late Map<String, String> sent;
      final client = MockClient((request) async {
        sent = request.headers;
        return http.Response(jsonEncode([sampleUser]), 200);
      });

      await HttpUserRepository(
        ApiClient(client, store),
        FakeUsersCache(),
      ).getAll();

      expect(sent.containsKey('Authorization'), isFalse);
    });
  });

  group('UserRepository', () {
    test('gets users and builds a HTTPS URI', () async {
      late Uri requestedUri;
      final client = MockClient((request) async {
        requestedUri = request.url;
        return http.Response(jsonEncode([sampleUser]), 200);
      });
      final repository = HttpUserRepository(
        ApiClient(client, SecureStore()),
        FakeUsersCache(),
      );

      final users = await repository.getAll();

      expect(requestedUri.scheme, 'https');
      expect(requestedUri.host, 'jsonplaceholder.typicode.com');
      expect(requestedUri.path, '/users');
      expect(users.items, [User.fromJson(sampleUser)]);
      expect(users.fromCache, isFalse);
      client.close();
    });

    test('maps 404 to NotFoundException before decoding the body', () async {
      final client = MockClient((_) async => http.Response('{}', 404));
      final repository = HttpUserRepository(
        ApiClient(client, SecureStore()),
        FakeUsersCache(),
      );

      await expectLater(
        repository.getById(999),
        throwsA(isA<NotFoundException>()),
      );
      client.close();
    });

    test('maps 401 and 5xx statuses to their API exceptions', () async {
      final unauthorizedClient = MockClient(
        (_) async => http.Response('unauthorized', 401),
      );
      final unauthorizedRepository = HttpUserRepository(
        ApiClient(unauthorizedClient, SecureStore()),
        FakeUsersCache(),
      );
      await expectLater(
        unauthorizedRepository.getAll(),
        throwsA(isA<UnauthorizedException>()),
      );
      unauthorizedClient.close();

      final serverClient = MockClient(
        (_) async => http.Response('server error', 503),
      );
      final serverRepository = HttpUserRepository(
        ApiClient(serverClient, SecureStore()),
        FakeUsersCache(),
      );
      await expectLater(
        serverRepository.getAll(),
        throwsA(
          isA<ServerException>().having((error) => error.status, 'status', 503),
        ),
      );
      serverClient.close();
    });

    test('maps socket errors to NoConnectionException', () async {
      final client = MockClient(
        (_) => Future.error(const SocketException('No route to host')),
      );
      final repository = HttpUserRepository(
        ApiClient(client, SecureStore()),
        FakeUsersCache(),
      );

      await expectLater(
        repository.getAll(),
        throwsA(isA<NoConnectionException>()),
      );
      client.close();
    });

    test(
      'maps the 10-second request timeout to NoConnectionException',
      () async {
        final client = MockClient((_) => Completer<http.Response>().future);
        final repository = HttpUserRepository(
          ApiClient(client, SecureStore()),
          FakeUsersCache(),
        );

        await expectLater(
          repository.getAll(),
          throwsA(isA<NoConnectionException>()),
        );
        client.close();
      },
    );

    test('maps invalid JSON to BadResponseException', () async {
      final client = MockClient((_) async => http.Response('not json', 200));
      final repository = HttpUserRepository(
        ApiClient(client, SecureStore()),
        FakeUsersCache(),
      );

      await expectLater(
        repository.getAll(),
        throwsA(isA<BadResponseException>()),
      );
      client.close();
    });

    test('maps invalid user fields to BadResponseException', () async {
      final malformedUser = {...sampleUser, 'id': '1'};
      final client = MockClient(
        (_) async => http.Response(jsonEncode([malformedUser]), 200),
      );
      final repository = HttpUserRepository(
        ApiClient(client, SecureStore()),
        FakeUsersCache(),
      );

      await expectLater(
        repository.getAll(),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.detail,
            'detail',
            startsWith('users:'),
          ),
        ),
      );
      client.close();
    });

    test('posts JSON and parses the created user', () async {
      late http.Request request;
      final client = MockClient((incoming) async {
        request = incoming;
        return http.Response(jsonEncode({...sampleUser, 'id': 11}), 201);
      });
      final repository = HttpUserRepository(
        ApiClient(client, SecureStore()),
        FakeUsersCache(),
      );
      final created = await repository.create(User.fromJson(sampleUser));

      expect(request.method, 'POST');
      expect(request.url.path, '/users');
      expect(request.headers['accept'], 'application/json');
      expect(request.headers['content-type'], 'application/json');
      expect(jsonDecode(request.body), sampleUser);
      expect(created.id, 11);
      client.close();
    });
  });

  group('UserRepository offline cache', () {
    final offline = MockClient(
      (_) async => throw const SocketException('airplane mode'),
    );

    test('saves every fresh list into the cache', () async {
      final cache = FakeUsersCache();
      final client = MockClient(
        (_) async => http.Response(jsonEncode([sampleUser]), 200),
      );

      await HttpUserRepository(
        ApiClient(client, SecureStore()),
        cache,
      ).getAll();

      expect(cache.saved, [User.fromJson(sampleUser)]);
    });

    test('returns the saved list with fromCache when offline', () async {
      final cache = FakeUsersCache([User.fromJson(sampleUser)]);
      final repository = HttpUserRepository(
        ApiClient(offline, SecureStore()),
        cache,
      );

      final result = await repository.getAll();

      expect(result.items, [User.fromJson(sampleUser)]);
      expect(result.fromCache, isTrue);
    });

    test('rethrows NoConnectionException when offline with no cache', () {
      final repository = HttpUserRepository(
        ApiClient(offline, SecureStore()),
        FakeUsersCache(),
      );

      expect(repository.getAll(), throwsA(isA<NoConnectionException>()));
    });

    test('does not hide server errors behind the cache', () {
      final client = MockClient((_) async => http.Response('oops', 500));
      final repository = HttpUserRepository(
        ApiClient(client, SecureStore()),
        FakeUsersCache([User.fromJson(sampleUser)]),
      );

      expect(repository.getAll(), throwsA(isA<ServerException>()));
    });
  });

  group('HttpUserRepository status → exception (MockClient)', () {
    HttpUserRepository repoWith(MockClient client) =>
        HttpUserRepository(ApiClient(client, SecureStore()), FakeUsersCache());

    test('404 → NotFoundException', () async {
      final client = MockClient(
        (_) async => http.Response('{"error":"gone"}', 404),
      );

      await expectLater(
        repoWith(client).getById(99),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('500 → ServerException', () async {
      final client = MockClient((_) async => http.Response('boom', 500));

      await expectLater(
        repoWith(client).getById(1),
        throwsA(isA<ServerException>()),
      );
    });

    test('SocketException → NoConnectionException', () async {
      final client = MockClient((_) => throw const SocketException('down'));

      await expectLater(
        repoWith(client).getById(1),
        throwsA(isA<NoConnectionException>()),
      );
    });
  });

  group('HttpUserRepository: the server breaks the contract', () {
    test('"lat" as a number → BadResponseException, not a crash', () async {
      final brokenUser = <String, dynamic>{
        ...sampleUser,
        'address': {
          ...sampleUser['address'] as Map<String, dynamic>,
          'geo': {'lat': -37.3159, 'lng': '81.1496'},
        },
      };
      final client = MockClient(
        (_) async => http.Response(jsonEncode([brokenUser]), 200),
      );
      final repository = HttpUserRepository(
        ApiClient(client, SecureStore()),
        FakeUsersCache(),
      );

      await expectLater(
        repository.getAll(),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.detail,
            'detail',
            allOf(startsWith('users:'), contains("type 'String'")),
          ),
        ),
      );
    });
  });
}
