import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_model.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  group('UsersModel', () {
    test('load → items from the repository', () async {
      final model = UsersModel(FakeUserRepository());

      await model.load();

      expect(model.items, hasLength(2));
      expect(model.loading, isFalse);
      expect(model.error, isNull);
    });

    test('load → NoConnection sets error', () async {
      final model = UsersModel(FakeUserRepository(fail: true));

      await model.load();

      expect(model.error, isA<NoConnectionException>());
      expect(model.loading, isFalse);
    });

    test('a successful load clears the old error', () async {
      final repo = FakeUserRepository(fail: true);
      final model = UsersModel(repo);
      await model.load();

      repo.fail = false;
      await model.load();

      expect(model.error, isNull);
      expect(model.items, hasLength(2));
    });

    test('createUser puts the new user on top of the list', () async {
      final model = UsersModel(FakeUserRepository());
      await model.load();
      final draft = model.items.last;

      final created = await model.createUser(
        User.fromJson({...draft.toJson(), 'name': 'New User'}),
      );

      expect(model.items.first, created);
      expect(model.items.first.name, 'New User');
      expect(model.items, hasLength(3));
    });
  });
}
