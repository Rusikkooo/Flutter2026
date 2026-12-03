import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'profile_keys.dart';

class ProfileModel extends ChangeNotifier {
  ProfileModel(
    this._prefs, {
    this._avatarPath,
    this._email,
    Future<Directory> Function()? documents,
  }) : _documents = documents ?? getApplicationDocumentsDirectory;

  static const avatarFileName = 'avatar.jpg';

  final SharedPreferencesAsync _prefs;
  final Future<Directory> Function() _documents;

  String? _avatarPath;
  String? _email;

  /// Absolute path of the saved photo, or `null` — the screen shows an
  /// initial instead. The feature works without a photo.
  String? get avatarPath => _avatarPath;
  String? get email => _email;

  /// The startup read, done in `main()` before `runApp` like the theme.
  static Future<String?> readAvatarPath(
    SharedPreferencesAsync prefs, {
    Future<Directory> Function()? documents,
  }) async {
    final name = await prefs.getString(ProfileKeys.avatarFile);
    if (name == null) return null;
    final dir = await (documents ?? getApplicationDocumentsDirectory)();
    final file = File('${dir.path}${Platform.pathSeparator}$name');
    return await file.exists() ? file.path : null;
  }

  Future<void> setEmail(String email) async {
    _email = email;
    notifyListeners();
    await _prefs.setString(ProfileKeys.email, email);
  }

  /// Copies the picked file into Documents. The picker's own file usually
  /// lives in a temporary/cache folder the OS may empty at any time.
  Future<void> setAvatar(XFile picked) async {
    final dir = await _documents();
    final dest = File('${dir.path}${Platform.pathSeparator}$avatarFileName');
    await File(picked.path).copy(dest.path);
    // Same path as the old photo: drop the decoded old one from the cache.
    await FileImage(dest).evict();
    _avatarPath = dest.path;
    notifyListeners();
    await _prefs.setString(ProfileKeys.avatarFile, avatarFileName);
  }

  Future<void> removeAvatar() async {
    final path = _avatarPath;
    if (path == null) return;
    _avatarPath = null;
    notifyListeners();
    await _prefs.remove(ProfileKeys.avatarFile);
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}
