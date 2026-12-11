import 'package:flutter/foundation.dart';

import '../../core/storage/secure_store.dart';
import 'invalid_credentials_exception.dart';

/// Signed in / signed out. The token itself lives only in [SecureStore];
/// this model just knows whether there is one.
class AuthModel extends ChangeNotifier {
  /// [token] is read in `main()` before `runApp`, so a signed-in user
  /// never sees the login screen flash on startup.
  AuthModel(this._store, {String? token}) : _signedIn = token != null;

  final SecureStore _store;

  bool _signedIn;
  bool _busy = false;

  bool get signedIn => _signedIn;
  bool get busy => _busy;

  /// Fake login: any password of 8+ characters "works" after one second.
  Future<void> login(String email, String password) async {
    if (_busy) return;
    _busy = true;
    notifyListeners();
    try {
      await Future<void>.delayed(const Duration(seconds: 1));
      if (password.length < 8) {
        throw const InvalidCredentialsException();
      }
      await _store.saveToken('tok_${email.hashCode}');
      _signedIn = true;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  /// The token is deleted first, then the UI switches — so a crash in
  /// between can never leave a "signed out" screen with a live token.
  Future<void> logout() async {
    await _store.clear();
    _signedIn = false;
    notifyListeners();
  }
}
