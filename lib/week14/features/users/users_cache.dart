import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'user.dart';

/// The last good users list, kept in a file so it survives a restart
/// and the metro.
///
/// Documents, never Temporary: the OS may empty the temporary/cache
/// directory whenever it likes ("Clear cache" in Android settings, low
/// storage on iOS). Documents is only deleted with the app.
class UsersCache {
  UsersCache({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationDocumentsDirectory;

  static const fileName = 'users.json';

  final Future<Directory> Function() _directory;

  Future<File> _file() async {
    final dir = await _directory();
    // Never a hard-coded path: the folder differs per platform, per
    // install, and on iOS even between launches.
    return File('${dir.path}${Platform.pathSeparator}$fileName');
  }

  Future<void> save(List<User> list) async {
    final file = await _file();
    await file.writeAsString(jsonEncode([for (final u in list) u.toJson()]));
  }

  /// `null` when there is nothing saved yet — or the file cannot be read
  /// back as users (half-written, old format). Either way: no cache.
  Future<List<User>?> load() async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      final raw = jsonDecode(await file.readAsString()) as List<dynamic>;
      return [
        for (final item in raw) User.fromJson(item as Map<String, dynamic>),
      ];
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
