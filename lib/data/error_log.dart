import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Appends uncaught errors to jibiki.log in the app data dir. Local file only.
class ErrorLog {
  static const _maxBytes = 256 * 1024;
  static File? _file;

  /// Hooks the global handlers. [dir] is for tests; default is the app data dir.
  static Future<void> init({Directory? dir}) async {
    try {
      final d = dir ?? await getApplicationSupportDirectory();
      _file = File(p.join(d.path, 'jibiki.log'));
    } catch (e) {
      debugPrint('No log file: $e');
    }
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      write(details.exception, details.stack);
      previous?.call(details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      write(error, stack);
      return false; // still reported to the console
    };
  }

  static void write(Object error, [StackTrace? stack]) {
    final f = _file;
    if (f == null) return;
    try {
      // Start over when full: the log never grows without bound.
      final full = f.existsSync() && f.lengthSync() > _maxBytes;
      f.writeAsStringSync('${DateTime.now().toIso8601String()} $error\n${stack ?? ''}\n',
          mode: full ? FileMode.write : FileMode.append, flush: true);
    } catch (_) {
      // Logging must never throw (e.g. disk full).
    }
  }
}
