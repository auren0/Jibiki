# Third-party data and software

The MIT licence in `LICENSE` covers the source code only. Data, fonts and the icon pack keep their own licences, listed below; the packaged dictionary database is derived from CC BY-SA data. The app icons stay credited to the author.

Summary of what each source's licence asks for. Not legal advice. The same credits are in the app under Settings > About, with "Open-source licences" for package licence texts.

## Data (bundled as `assets/db_parts`, built by `tool/build_db.py`)

The packaged dictionary database is a derivative of the works below and is shared under CC BY-SA terms (exception: see the open point).

| Source | Holder | Licence | Required |
|---|---|---|---|
| JMdict (Japanese, English) | EDRDG | CC BY-SA 4.0 (EDRDG licence) | attribution, licence link, mark changes, share-alike; see EDRDG conditions |
| JMdict German / Russian translations | their compilers | **separate copyright, not covered by the EDRDG licence** | see open point |
| KANJIDIC2 | EDRDG (some fields: third parties) | CC BY-SA 4.0 | as JMdict |
| RADKFILE / KRADFILE | EDRDG | CC BY-SA 4.0 | as JMdict |
| KanjiVG (stroke data, handwriting templates) | Ulrich Apel | CC BY-SA 3.0 | attribution, licence link, share-alike |
| Tatoeba sentences, translations, links, JMdict word indices | Tatoeba contributors | CC BY 2.0 FR (some sentences CC0) | attribution, licence link |
| Tatoeba transcriptions (Japanese readings) | Tatoeba contributors | CC BY 2.0 FR | as above |
| JLPT N5-N1 lists (`tool/data/jlpt_*.tsv`) | Jonathan Waller, https://www.tanos.co.uk/jlpt | CC BY | attribution; unofficial lists |
| App icons | the author | own work | none |

## Fonts (bundled as `assets/fonts`, made by `tool/subset_fonts.py`)

Both under the SIL Open Font License 1.1 (https://openfontlicense.org): keep the copyright and licence text with the fonts, do not sell them by themselves. The texts ship as `assets/fonts/OFL-*.txt` and are shown on the app's licence page. Source: https://github.com/google/fonts (`ofl/manrope`, `ofl/notosansjp`).

| Font | Holder | Changes |
|---|---|---|
| Manrope | The Manrope Project Authors | weight axis limited to 400-700 |
| Noto Sans JP | Adobe (Reserved Font Name 'Source') | glyph subset, weight axis limited to 400-700 |

Tatoeba transcriptions: https://tatoeba.org/en/downloads states "These files are released under CC BY 2.0 FR" for its exports. It names no separate licence for transcriptions (or for links / Japanese indices), and the Terms of Use say individual sentences can carry their own licence. Checked 2026-12-16.

Links: https://www.edrdg.org/edrdg/licence.html, https://creativecommons.org/licenses/by-sa/4.0/, https://creativecommons.org/licenses/by-sa/3.0/, https://creativecommons.org/licenses/by/2.0/fr/, https://kanjivg.tagaini.net

### EDRDG conditions for apps
- Acknowledgement on a screen reachable from a menu ("About"), not only at start-up. Done.
- There must be a procedure for regular updating of the data: see RELEASE.md, "Refresh dictionary data". Ship refreshed releases.
- Donations are suggested if the app earns money.

### Open point before public distribution
The EDRDG licence page (sections 2 and 6) says non-English translations in JMdict are covered by separate copyright held by their compilers, and that anyone distributing apps using that material should obtain approval from those holders. This app ships German and Russian translations. Either obtain that approval or build without them.

### Conversion tool
JMdict and KANJIDIC2 are read from the JSON releases of jmdict-simplified (https://github.com/scriptin/jmdict-simplified). The data keeps the licences above.

## Software

| Category | Packages | Licence | Required |
|---|---|---|---|
| Framework | Flutter, Dart SDK, engine libraries | BSD-3 and others | keep notices (licence page) |
| Direct dependencies | flutter_localizations, intl, material_ui, path, path_provider | BSD-3 | keep copyright and licence text |
| | fluentui_system_icons, kana_kit, sqlite3, sqlite3_flutter_libs | MIT | keep copyright and licence text |
| Transitive dependencies | see `pubspec.lock` | BSD-3; Apache-2.0 (clock, fake_async, material_color_utilities); MIT (yaml) | keep licence texts (and NOTICE files for Apache-2.0) |
| Database engine | SQLite (bundled library) | public domain | none |
| Windows runtime | msvcp140.dll, vcruntime140*.dll | Microsoft Visual C++ Redistributable terms | redistribute unmodified |
| Build only | flutter_lints, flutter_test, Inno Setup | BSD-3 / Inno Setup licence | not part of the app |