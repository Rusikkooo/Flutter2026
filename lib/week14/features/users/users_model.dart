import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

class UsersModel extends ChangeNotifier {
  UsersModel(this._repo);

  final UserRepository _repo;

  List<User> items = const [];

  /// True when [items] came from the saved file because the network was
  /// unreachable — the screen shows the stale-data banner.
  bool fromCache = false;
  ApiException? error;
  bool loading = false;
  bool saving = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final result = await _repo.getAll();
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (exception) {
      error = exception;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<User?> createUser(User draft) async {
    if (saving) {
      return null;
    }

    saving = true;
    notifyListeners();

    try {
      final created = await _repo.create(draft);
      items = [created, ...items];
      return created;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
