import 'dart:io';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Copies the bundled SQLite DB to the app data dir on first launch and
/// whenever the bundled version (assets/db/version.txt) changes.
///
/// The DB ships gzipped in ~4 MB parts (assets/db_parts, made by tool/split_db.py) so
/// it is streamed to disk and decompressed without ever holding the whole file in
/// memory. It is written to a temp file and renamed, so an interrupted copy never
/// leaves a half-written DB in place.
class DictionaryDb {
  static const _partsDir = 'assets/db_parts';
  static const versionAsset = 'assets/db/version.txt';

  /// [onProgress] gets 0..1 while installing (not called when already installed).
  /// [force] reinstalls even if the version matches. Only dictionary files are
  /// touched, never user.db. [dir] and [bundle] are for tests.
  static Future<String> prepare({
    void Function(double)? onProgress,
    bool force = false,
    Directory? dir,
    AssetBundle? bundle,
  }) async {
    final assets = bundle ?? rootBundle;
    final target = dir ?? await getApplicationSupportDirectory();
    final dbFile = File(p.join(target.path, 'dictionary.db'));
    final verFile = File(p.join(target.path, 'dictionary.version'));
    final bundled = (await assets.loadString(versionAsset)).trim();
    final installed = await verFile.exists() ? (await verFile.readAsString()).trim() : null;
    if (force || installed != bundled || !await dbFile.exists()) {
      final count = int.parse((await assets.loadString('$_partsDir/parts.txt')).trim());
      final tmp = File('${dbFile.path}.tmp');
      try {
        final out = await tmp.open(mode: FileMode.write); // truncates a leftover
        try {
          onProgress?.call(0);
          await for (final chunk in gzip.decoder.bind(_parts(assets, count, onProgress))) {
            await out.writeFrom(chunk);
          }
        } finally {
          await out.close();
        }
        await tmp.rename(dbFile.path); // replaces an existing file atomically
      } catch (_) {
        // Give the space back (the usual failure is a full disk).
        try {
          if (await tmp.exists()) await tmp.delete();
        } catch (_) {}
        rethrow;
      }
      await verFile.writeAsString(bundled, flush: true);
      onProgress?.call(1);
    }
    return dbFile.path;
  }

  /// ENOSPC (Android/Linux) or ERROR_HANDLE_DISK_FULL / ERROR_DISK_FULL (Windows).
  static bool isDiskFull(Object error) {
    if (error is! FileSystemException) return false;
    final code = error.osError?.errorCode;
    return Platform.isWindows ? code == 39 || code == 112 : code == 28;
  }

  static Stream<List<int>> _parts(AssetBundle assets, int count, void Function(double)? onProgress) async* {
    for (var i = 0; i < count; i++) {
      final part = await assets.load('$_partsDir/p${i.toString().padLeft(3, '0')}.bin');
      yield part.buffer.asUint8List(part.offsetInBytes, part.lengthInBytes);
      onProgress?.call((i + 1) / count);
    }
  }
}
