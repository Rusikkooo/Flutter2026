/// Keys used in shared_preferences. Kept in one place so a typo
/// in one call cannot silently read a different key.
abstract final class SettingsKeys {
  static const darkMode = 'darkMode';
  static const cityFilter = 'cityFilter';

  /// Debug builds only — see the developer tile in Settings.
  static const devApiHost = 'devApiHost';
}
