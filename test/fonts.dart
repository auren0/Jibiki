import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the bundled fonts (tests otherwise measure with the square test font).
Future<void> loadAppFonts() async {
  for (final family in ['Manrope', 'NotoSansJP']) {
    final bytes = File('assets/fonts/$family.ttf').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}
