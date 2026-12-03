import 'user.dart';

/// Where a list came from: the network right now, or the file from the
/// last time the network answered.
typedef UsersResult = ({List<User> items, bool fromCache});

/// The contract a [UsersModel] talks to. It does not know (or care) whether
/// the answer comes from the network, a file or a list built in Dart.
///
/// Every method throws only [ApiException]s — never `http` or `dart:io`
/// errors — so the screen can switch over one sealed type.
abstract interface class UserRepository {
  Future<UsersResult> getAll();

  Future<User> getById(int id);

  Future<User> create(User draft);
}
