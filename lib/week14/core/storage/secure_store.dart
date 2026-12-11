import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The one place in the app that touches the auth token on disk.
///
/// Backed by the iOS Keychain / Android Keystore — never by
/// shared_preferences, which is a plain XML file / plist.
class SecureStore {
  SecureStore([this._storage = const FlutterSecureStorage(mOptions: _macOs)]);

  /// macOS only: the modern "data protection" keychain needs the
  /// `keychain-access-groups` entitlement, and that entitlement needs a paid
  /// Apple development certificate. The legacy (login) keychain is still
  /// encrypted by the OS and works with local "Sign to Run Locally" builds.
  /// iOS and Android are not affected by this option.
  static const _macOs = MacOsOptions(usesDataProtectionKeychain: false);

  static const _tokenKey = 'authToken';

  final FlutterSecureStorage _storage;

  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  /// `null` when there is no token — or when the platform can no longer
  /// decrypt it (e.g. Android after the lock screen was removed). In that
  /// case the broken value is deleted and the user simply signs in again.
  Future<String?> readToken() async {
    try {
      return await _storage.read(key: _tokenKey);
    } on PlatformException {
      await clear();
      return null;
    }
  }

  Future<void> clear() => _storage.delete(key: _tokenKey);
}
