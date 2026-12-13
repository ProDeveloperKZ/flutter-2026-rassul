import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'user.dart';

class UsersCache {
  UsersCache({Future<Directory> Function()? directoryProvider})
    : _directoryProvider =
          directoryProvider ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directoryProvider;

  Future<File> _file() async {
    final dir = await _directoryProvider();
    final sep = dir.path.endsWith(Platform.pathSeparator)
        ? ''
        : Platform.pathSeparator;
    return File('${dir.path}${sep}users.json');
  }

  Future<void> save(List<User> list) async {
    final file = await _file();
    final encoded = jsonEncode([for (final u in list) u.toJson()]);
    await file.writeAsString(encoded);
  }

  Future<List<User>?> load() async {
    final file = await _file();
    if (!await file.exists()) {
      return null;
    }
    try {
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw) as List<dynamic>;
      return [
        for (final item in decoded) User.fromJson(item as Map<String, dynamic>),
      ];
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
