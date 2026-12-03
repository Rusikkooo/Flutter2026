import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/new_user_screen.dart';
import 'package:users_api/features/users/http_user_repository.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

import '../../fakes/fake_user_repository.dart';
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

Widget testApp(http.Client client, {FakeUsersCache? cache}) {
  return MultiProvider(
    providers: [
      Provider.value(value: SecureStore()),
      ChangeNotifierProvider(
        create: (_) => SettingsModel(SharedPreferencesAsync(), dark: false),
      ),
      ChangeNotifierProvider(
        create: (_) {
          final model = UsersModel(
            HttpUserRepository(
              ApiClient(client, SecureStore()),
              cache ?? FakeUsersCache(),
            ),
          );
          unawaited(model.load());
          return model;
        },
      ),
    ],
    child: const MaterialApp(home: UsersScreen()),
  );
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('shows loading, users, and user details', (tester) async {
    final response = Completer<http.Response>();
    var requestCount = 0;
    final client = MockClient((_) {
      requestCount++;
      return response.isCompleted
          ? Future.value(http.Response(jsonEncode([sampleUser]), 200))
          : response.future;
    });
    addTearDown(client.close);

    await tester.pumpWidget(testApp(client));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    response.complete(http.Response(jsonEncode([sampleUser]), 200));
    await tester.pumpAndSettle();

    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Sincere@april.biz\nGwenborough'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(requestCount, 2);

    await tester.tap(find.text('Leanne Graham'));
    await tester.pumpAndSettle();

    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Bret'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Coordinates'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Coordinates'), findsOneWidget);
    expect(find.text('-37.3159, 81.1496'), findsOneWidget);
  });

  testWidgets('shows offline error and Retry reloads users', (tester) async {
    var requestCount = 0;
    final client = MockClient((_) async {
      requestCount++;
      if (requestCount == 1) {
        throw const SocketException('No route to host');
      }
      return http.Response(jsonEncode([sampleUser]), 200);
    });
    addTearDown(client.close);

    await tester.pumpWidget(testApp(client));
    await tester.pumpAndSettle();

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(requestCount, 2);
    expect(find.text('Leanne Graham'), findsOneWidget);
  });

  testWidgets('offline with a saved list shows it under the stale banner', (
    tester,
  ) async {
    var online = false;
    final client = MockClient((_) async {
      if (!online) throw const SocketException('airplane mode');
      return http.Response(jsonEncode([sampleUser]), 200);
    });
    addTearDown(client.close);
    final cache = FakeUsersCache([User.fromJson(sampleUser)]);

    await tester.pumpWidget(testApp(client, cache: cache));
    await tester.pumpAndSettle();

    // Offline + cache: the users, and the banner saying so.
    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Saved data · no connection'), findsOneWidget);

    // Retry while still offline keeps both.
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Saved data · no connection'), findsOneWidget);

    // Back online: Retry makes the banner disappear.
    online = true;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Saved data · no connection'), findsNothing);
  });

  testWidgets('shows the same offline view when the request times out', (
    tester,
  ) async {
    final client = MockClient((_) => Completer<http.Response>().future);
    addTearDown(client.close);

    await tester.pumpWidget(testApp(client));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 10));
    await tester.pump();

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('validates new user and submits one POST while saving', (
    tester,
  ) async {
    final postResponse = Completer<http.Response>();
    var postCount = 0;
    final client = MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response(jsonEncode([sampleUser]), 200);
      }
      postCount++;
      return postResponse.future;
    });
    addTearDown(client.close);

    await tester.pumpWidget(testApp(client));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-user')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-user')));
    await tester.pumpAndSettle();
    expect(find.text('Name is required'), findsOneWidget);
    expect(postCount, 0);

    await tester.enterText(find.byKey(const Key('new-user-name')), 'New User');
    await tester.enterText(
      find.byKey(const Key('new-user-username')),
      'newuser',
    );
    await tester.enterText(
      find.byKey(const Key('new-user-email')),
      'new@example.com',
    );
    await tester.tap(find.byKey(const Key('save-user')));
    await tester.pump();

    expect(postCount, 1);
    final saveButton = tester.widget<ElevatedButton>(
      find.byKey(const Key('save-user')),
    );
    expect(saveButton.onPressed, isNull);
    await tester.tap(find.byKey(const Key('save-user')));
    expect(postCount, 1);

    postResponse.complete(
      http.Response(
        jsonEncode({
          ...sampleUser,
          'id': 11,
          'name': 'New User',
          'username': 'newuser',
          'email': 'new@example.com',
          'address': {
            'street': '',
            'suite': '',
            'city': '',
            'zipcode': '',
            'geo': {'lat': '0.0', 'lng': '0.0'},
          },
          'phone': '',
          'website': null,
          'company': {'name': '', 'catchPhrase': '', 'bs': ''},
        }),
        201,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('New User'), findsOneWidget);
    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('New User')).dy,
      lessThan(tester.getTopLeft(find.text('Leanne Graham')).dy),
    );
    expect(find.byType(NewUserScreen), findsNothing);
  });

  testWidgets('keeps new user form open and shows a SnackBar on server error', (
    tester,
  ) async {
    final client = MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response(jsonEncode([sampleUser]), 200);
      }
      return http.Response('server error', 503);
    });
    addTearDown(client.close);

    await tester.pumpWidget(testApp(client));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-user')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('new-user-name')), 'New User');
    await tester.enterText(
      find.byKey(const Key('new-user-username')),
      'newuser',
    );
    await tester.enterText(
      find.byKey(const Key('new-user-email')),
      'new@example.com',
    );
    await tester.tap(find.byKey(const Key('save-user')));
    await tester.pumpAndSettle();

    expect(find.byType(NewUserScreen), findsOneWidget);
    expect(find.text('Server error (503)'), findsOneWidget);
  });

  testWidgets('shows the offline view and Retry', (tester) async {
    // Arrange: the model already failed once, with no network at all.
    final repo = FakeUserRepository(fail: true);
    final model = UsersModel(repo);
    await model.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => SettingsModel(SharedPreferencesAsync(), dark: false),
          ),
          ChangeNotifierProvider.value(value: model),
        ],
        child: const MaterialApp(home: UsersScreen()),
      ),
    );
    expect(find.text('No connection'), findsOneWidget);

    // Act: the next answer is slow, so the spinner has time to show.
    repo.delay = const Duration(seconds: 1);
    await tester.tap(find.text('Retry'));
    await tester.pump();

    // Assert
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('No connection'), findsOneWidget);
  });
}
