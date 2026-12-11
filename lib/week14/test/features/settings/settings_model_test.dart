import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:users_api/features/settings/settings_keys.dart';
import 'package:users_api/features/settings/settings_model.dart';

void main() {
  late SharedPreferencesAsync prefs;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    prefs = SharedPreferencesAsync();
  });

  test('setDark notifies before the disk write and persists', () async {
    final model = SettingsModel(prefs, dark: false);
    var notified = false;
    model.addListener(() => notified = true);

    final write = model.setDark(true);
    // The listener already ran synchronously — the screen did not wait.
    expect(notified, isTrue);
    expect(model.dark, isTrue);

    await write;
    expect(await prefs.getBool(SettingsKeys.darkMode), isTrue);
  });

  test('setCity writes the key, and null removes it', () async {
    final model = SettingsModel(prefs, dark: false);

    await model.setCity('Gwenborough');
    expect(await prefs.getString(SettingsKeys.cityFilter), 'Gwenborough');

    await model.setCity(null);
    expect(model.city, isNull);
    expect(await prefs.getString(SettingsKeys.cityFilter), isNull);
  });

  test('a fresh install reads null and falls back to defaults', () async {
    final dark = await prefs.getBool(SettingsKeys.darkMode) ?? false;
    final city = await prefs.getString(SettingsKeys.cityFilter);
    expect(dark, isFalse);
    expect(city, isNull);
  });
}
