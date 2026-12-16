import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/error_log.dart';
import 'data/search_service.dart';
import 'data/settings.dart';
import 'data/user_db.dart';
import 'ui/app.dart';
import 'ui/boot_page.dart';
import 'ui/search_page.dart';

/// The bundled fonts are under the OFL; show their texts on the licence page.
void registerFontLicences() => LicenseRegistry.addLicense(() async* {
      for (final (name, file) in [('Manrope', 'Manrope'), ('Noto Sans JP', 'NotoSansJP')]) {
        yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString('assets/fonts/OFL-$file.txt'));
      }
    });

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicences();
  await ErrorLog.init();
  final userDb = await UserDb.open(); // small; opened first so the saved theme applies from frame 1
  SearchService? service;
  runApp(JibikiApp(
    settings: AppSettings(userDb),
    home: BootPage(
      onReset: () {
        service?.dispose();
        service = null;
      },
      builder: (path) => SearchPage(service: service ??= SearchService(path), userDb: userDb),
    ),
  ));
}
