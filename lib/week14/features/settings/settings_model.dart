import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_keys.dart';

/// App settings that survive a restart.
///
/// The initial values are read in `main()` before `runApp`, so the very
/// first frame already has the right theme. This class never reads from
/// disk itself — it only writes.
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs, {required this._dark, this._city, this._devHost});

  final SharedPreferencesAsync _prefs;

  bool _dark;
  String? _city;
  String? _devHost;

  bool get dark => _dark;

  /// `null` means "all cities" — no filter.
  String? get city => _city;

  Future<void> setDark(bool v) async {
    if (v == _dark) return;
    _dark = v;
    notifyListeners(); // the screen first…
    await _prefs.setBool(SettingsKeys.darkMode, v); // …then the disk
  }

  Future<void> setCity(String? c) async {
    if (c == _city) return;
    _city = c;
    notifyListeners();
    if (c == null) {
      await _prefs.remove(SettingsKeys.cityFilter);
    } else {
      await _prefs.setString(SettingsKeys.cityFilter, c);
    }
  }

  /// Debug only: the API host a tester typed in Settings, or `null` for the
  /// one baked in with --dart-define. Used from the next start of the app.
  String? get devHost => _devHost;

  Future<void> setDevHost(String? host) async {
    final h = (host == null || host.trim().isEmpty) ? null : host.trim();
    if (h == _devHost) return;
    _devHost = h;
    notifyListeners();
    if (h == null) {
      await _prefs.remove(SettingsKeys.devApiHost);
    } else {
      await _prefs.setString(SettingsKeys.devApiHost, h);
    }
  }
}
