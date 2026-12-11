abstract final class ProfileKeys {
  /// The avatar's file name inside Documents — not its absolute path.
  /// On iOS the app container path changes on every reinstall/update, so a
  /// stored absolute path would point at nothing; the name is resolved
  /// against `getApplicationDocumentsDirectory()` at startup instead.
  static const avatarFile = 'avatarFile';
  static const email = 'profileEmail';
}
