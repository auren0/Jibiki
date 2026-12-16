[English](README.md) | **Русский**

<div align="center">

<img src="docs/icon.png" width="128" alt="Значок Jibiki">

# Jibiki

Офлайн-словарь японского языка и справочник кандзи.

![Лицензия: MIT](https://img.shields.io/badge/license-MIT-blue)
![Платформы](https://img.shields.io/badge/platforms-Android%20%7C%20Windows%20%7C%20Linux-3F51B5)
![Flutter](https://img.shields.io/badge/built%20with-Flutter-02569B)

</div>

## Скриншоты

| Поиск | Слово | Порядок черт | Рукописный ввод |
|---|---|---|---|
| <img src="docs/screenshots/01-search.png" width="200" alt="Поиск"> | <img src="docs/screenshots/02-word.png" width="200" alt="Страница слова"> | <img src="docs/screenshots/03-kanji-strokes.png" width="200" alt="Порядок черт"> | <img src="docs/screenshots/04-handwriting.png" width="200" alt="Рукописный ввод"> |
| **Компоненты** | **Чтение текста** | **Темы** | |
| <img src="docs/screenshots/05-components.png" width="200" alt="Поиск по компонентам"> | <img src="docs/screenshots/06-text-reader.png" width="200" alt="Чтение текста"> | <img src="docs/screenshots/07-settings-themes.png" width="200" alt="Настройки и темы"> | |

## Возможности

- Полностью работает без интернета
- Около 220 000 слов и 13 000 кандзи
- Анимация порядка черт
- Рукописный ввод
- Поиск по компонентам (ключам)
- Уровни JLPT (неофициальные списки) и фильтры по ним
- Примеры предложений
- Разбор вставленного текста с распознаванием спряжённых форм
- Избранное, история и кнопки копирования
- Темы: системная, светлая, тёмная, OLED
- Интерфейс на английском, русском и немецком

## Скачать

Сборки появятся на странице [Releases](https://github.com/auren0/jibiki/releases). Скоро.

## Сборка из исходников

Понадобятся:

- Flutter SDK (Dart 3.14.3 или новее) и Python 3
- Android: Android Studio или Android SDK
- Windows: Visual Studio с компонентом «Разработка классических приложений на C++»
- Linux: clang, cmake, ninja, pkg-config, GTK 3 (сборка пока не проверялась; см. [RELEASE.md](RELEASE.md))

Клонируйте репозиторий и один раз соберите базу словаря. Скрипт скачает исходные данные и создаст `assets/db` и `assets/db_parts`.

    git clone https://github.com/auren0/jibiki.git
    cd jibiki
    powershell -ExecutionPolicy Bypass -File tool/setup.ps1   # Windows
    sh tool/setup.sh                                          # Linux

Запуск и тесты:

    flutter run
    flutter analyze
    flutter test

Релизные сборки и установщики описаны в [RELEASE.md](RELEASE.md).

## Источники данных и лицензии

Значения даны на английском, а также на немецком и русском там, где они включены в сборку данных. У немецких и русских переводов отдельные правообладатели: перед распространением сборки прочитайте открытый вопрос в [THIRD_PARTY.md](THIRD_PARTY.md).

База словаря получена из данных под лицензией CC BY-SA. У данных, шрифтов и набора иконок собственные лицензии, все они перечислены в [THIRD_PARTY.md](THIRD_PARTY.md).

## Планы

- Первый публичный релиз
- Сборка и проверка на Linux
- Решить вопрос с разрешением на немецкие и русские переводы

## Участие в разработке

Сообщения о проблемах приветствуются. Сборка описана выше. Включите проверки перед коммитом: `git config core.hooksPath .githooks`. Один pull request — одно изменение; используйте [Conventional Commits](https://www.conventionalcommits.org) и сначала запускайте `flutter analyze` и `flutter test`.

## Лицензия

Исходный код: [MIT](LICENSE). Она не распространяется на данные, шрифты и набор иконок. Значки приложения — собственная работа автора.

## Благодарности

- [EDRDG](https://www.edrdg.org): JMdict, KANJIDIC2, RADKFILE/KRADFILE
- [KanjiVG](https://kanjivg.tagaini.net), Ulrich Apel
- Участники [Tatoeba](https://tatoeba.org)
- [Jonathan Waller](https://www.tanos.co.uk/jlpt): списки JLPT
- [jmdict-simplified](https://github.com/scriptin/jmdict-simplified)
- Шрифты Manrope и Noto Sans JP (SIL OFL 1.1)
