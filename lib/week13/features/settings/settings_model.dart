import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_keys.dart';

/// App settings that survive a restart.
///
/// The initial values are read in `main()` before `runApp`, so the very
/// first frame already has the right theme. This class never reads from
/// disk itself — it only writes.
class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs, {required this._dark, this._city});

  final SharedPreferencesAsync _prefs;

  bool _dark;
  String? _city;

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
}
