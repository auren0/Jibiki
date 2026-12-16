<div align="center">

<img src="docs/icon.png" width="128" alt="Jibiki icon">

# Jibiki

**English** | [Русский](README.ru.md)

Offline Japanese dictionary and kanji reader.

![License: MIT](https://img.shields.io/badge/license-MIT-blue)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20Windows%20%7C%20Linux-3F51B5)
![Flutter](https://img.shields.io/badge/built%20with-Flutter-02569B)

</div>

## Screenshots

| Search | Word | Stroke order | Handwriting |
|---|---|---|---|
| <img src="docs/screenshots/01-search.png" width="200" alt="Search"> | <img src="docs/screenshots/02-word.png" width="200" alt="Word page"> | <img src="docs/screenshots/03-kanji-strokes.png" width="200" alt="Kanji stroke order"> | <img src="docs/screenshots/04-handwriting.png" width="200" alt="Handwriting input"> |
| **Components** | **Text reader** | **Themes** | |
| <img src="docs/screenshots/05-components.png" width="200" alt="Component search"> | <img src="docs/screenshots/06-text-reader.png" width="200" alt="Text reader"> | <img src="docs/screenshots/07-settings-themes.png" width="200" alt="Settings and themes"> | |

## Features

- Works fully offline
- About 220,000 words and 13,000 kanji
- Stroke-order animation
- Handwriting input
- Search by components (radicals)
- JLPT levels (unofficial lists) and level filters
- Example sentences
- Paste-text reader that recognises conjugated forms
- Favorites, history and copy buttons
- Themes: System, Light, Dark, OLED
- Interface in English, Russian and German

## Download

Builds will appear on the [Releases](https://github.com/auren0/jibiki/releases) page. Coming soon.

## Build from source

You need:

- Flutter SDK (Dart 3.14.3 or newer) and Python 3
- Android: Android Studio or the Android SDK
- Windows: Visual Studio with "Desktop development with C++"
- Linux: clang, cmake, ninja, pkg-config, GTK 3 (not yet built or tested; see [RELEASE.md](RELEASE.md))

Clone, then build the dictionary database once. This downloads the source data and writes `assets/db` and `assets/db_parts`.

    git clone https://github.com/auren0/jibiki.git
    cd jibiki
    powershell -ExecutionPolicy Bypass -File tool/setup.ps1   # Windows
    sh tool/setup.sh                                          # Linux

Run and test:

    flutter run
    flutter analyze
    flutter test

Release builds and installers are described in [RELEASE.md](RELEASE.md).

## Data sources and licenses

Meanings are in English, plus German and Russian where the data build includes them. The German and Russian translations have separate copyright holders; see the open point in [THIRD_PARTY.md](THIRD_PARTY.md) before distributing a build.

The dictionary database is derived from CC BY-SA data. Data, fonts and the icon pack have their own licenses, all listed in [THIRD_PARTY.md](THIRD_PARTY.md).

## Roadmap

- First public release
- Build and test on Linux
- Settle the permission question for German and Russian translations

## Contributing

Issues are welcome. To build, follow the steps above. Enable the commit checks with `git config core.hooksPath .githooks`. Keep pull requests focused on one change, use [Conventional Commits](https://www.conventionalcommits.org), and run `flutter analyze` and `flutter test` first.

## License

Source code: [MIT](LICENSE). This does not cover data, fonts or the icon pack. The app icons are the author's own work.

## Acknowledgements

- [EDRDG](https://www.edrdg.org): JMdict, KANJIDIC2, RADKFILE/KRADFILE
- [KanjiVG](https://kanjivg.tagaini.net) by Ulrich Apel
- [Tatoeba](https://tatoeba.org) contributors
- [Jonathan Waller](https://www.tanos.co.uk/jlpt): JLPT lists
- [jmdict-simplified](https://github.com/scriptin/jmdict-simplified)
- Manrope and Noto Sans JP fonts (SIL OFL 1.1)
