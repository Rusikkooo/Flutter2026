import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/auth/auth_model.dart';
import 'package:users_api/features/auth/invalid_credentials_exception.dart';

void main() {
  late SecureStore store;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    store = SecureStore();
  });

  test('starts signed in when main() found a token', () {
    expect(AuthModel(store, token: 'tok_1').signedIn, isTrue);
    expect(AuthModel(store).signedIn, isFalse);
  });

  test('login with 8+ characters saves a token and signs in', () async {
    final auth = AuthModel(store);

    await auth.login('a@b.kz', '12345678');

    expect(auth.signedIn, isTrue);
    expect(await store.readToken(), 'tok_${'a@b.kz'.hashCode}');
  });

  test('a short password is rejected and nothing is stored', () async {
    final auth = AuthModel(store);

    await expectLater(
      auth.login('a@b.kz', '1234567'),
      throwsA(isA<InvalidCredentialsException>()),
    );

    expect(auth.signedIn, isFalse);
    expect(auth.busy, isFalse);
    expect(await store.readToken(), isNull);
  });

  test('logout deletes the token', () async {
    final auth = AuthModel(store);
    await auth.login('a@b.kz', '12345678');

    await auth.logout();

    expect(auth.signedIn, isFalse);
    expect(await store.readToken(), isNull);
  });
}
