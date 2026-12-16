import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../data/dictionary_db.dart';

import 'l10n.dart';
import 'tokens.dart';
import 'widgets.dart';

/// App version/build from the bundled pubspec.yaml, data version from version.txt.
Future<({String version, String build, String data})> loadVersions() async {
  final pubspec = await rootBundle.loadString('pubspec.yaml');
  final v = RegExp(r'^version:\s*([^+\s]+)(?:\+(\S+))?', multiLine: true).firstMatch(pubspec);
  return (
    version: v?[1] ?? '?',
    build: v?[2] ?? '0',
    data: (await rootBundle.loadString(DictionaryDb.versionAsset)).trim(),
  );
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final l = context.l10n;
    Widget h(String s) => Padding(
        padding: const EdgeInsets.only(top: Gap.xl, bottom: Gap.sm), child: Text(s, style: t.titleMedium));
    return Scaffold(
      appBar: AppBar(title: Text(l.about)),
      body: ContentColumn(child: SelectionArea(
        child: ListView(
          padding: Pad.lg,
          children: [
            Text(l.aboutHeadline, style: t.headlineSmall),
            const SizedBox(height: Gap.sm),
            FutureBuilder(
              future: loadVersions(),
              builder: (_, snap) => Text(snap.hasData
                  ? l.aboutVersion(snap.data!.version, snap.data!.build, snap.data!.data)
                  : l.aboutVersionLoading),
            ),
            h('JMdict'),
            Text(l.aboutJmdict),
            h('KANJIDIC2'),
            Text(l.aboutKanjidic),
            h('RADKFILE / KRADFILE'),
            Text(l.aboutRadk),
            h('KanjiVG'),
            Text(l.aboutKanjivg),
            h(l.aboutJlptHeader),
            Text(l.aboutJlpt),
            h('Tatoeba'),
            Text(l.aboutTatoeba),
            h(l.aboutConversionHeader),
            Text(l.aboutConversion),
            h(l.aboutLicenceHeader),
            Text(l.aboutLicence),
            h(l.aboutIconsHeader),
            Text(l.aboutIcons),
            h(l.aboutFontsHeader),
            Text(l.aboutFonts),
            h(l.aboutSoftwareHeader),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: () => showLicensePage(context: context, applicationName: 'Jibiki'),
                child: Text(l.licences),
              ),
            ),
          ],
        ),
      )),
    );
  }
}
