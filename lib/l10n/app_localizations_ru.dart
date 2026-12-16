// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get readText => 'Чтение текста';

  @override
  String get searchByComponents => 'Поиск по компонентам';

  @override
  String get favorites => 'Избранное';

  @override
  String get settings => 'Настройки';

  @override
  String get searching => 'Поиск…';

  @override
  String get noResults => 'Ничего не найдено';

  @override
  String get noResultsHint => 'Попробуйте кану, ромадзи или английское слово';

  @override
  String get noResultsLevelHint =>
      'Выберите другой уровень или сбросьте фильтр';

  @override
  String get searchIdleTitle => 'Поиск в словаре';

  @override
  String get searchHint => 'Кандзи, кана, английский';

  @override
  String get recent => 'Недавние';

  @override
  String get clearHistory => 'Очистить историю';

  @override
  String get clear => 'Очистить';

  @override
  String get handwriting => 'Рукописный ввод';

  @override
  String get closeHandwriting => 'Закрыть рукописный ввод';

  @override
  String get common => 'частое';

  @override
  String copied(String text) {
    return 'Скопировано: $text';
  }

  @override
  String get word => 'Слово';

  @override
  String get entryNotFound => 'Статья не найдена';

  @override
  String get writtenForms => 'Написания';

  @override
  String get readings => 'Чтения';

  @override
  String get meanings => 'Значения';

  @override
  String get examples => 'Примеры';

  @override
  String get kanji => 'Кандзи';

  @override
  String get copyWord => 'Копировать слово';

  @override
  String get copyReading => 'Копировать чтение';

  @override
  String get copyMeaning => 'Копировать значение';

  @override
  String kanjiNamed(String kanji) {
    return 'Кандзи $kanji';
  }

  @override
  String grade(String grade) {
    return '$grade-й класс';
  }

  @override
  String get secondarySchool => 'Средняя школа';

  @override
  String get jinmeiyo => 'Дзиммэйё (для имён)';

  @override
  String kangxiRadical(String radical, String number) {
    return '$radical  (ключ Канси № $number)';
  }

  @override
  String get copyKanji => 'Копировать кандзи';

  @override
  String get copyMeanings => 'Копировать значения';

  @override
  String get copyReadings => 'Копировать чтения';

  @override
  String get kanjiNotFound => 'Кандзи не найден';

  @override
  String get onReading => 'Он';

  @override
  String get kunReading => 'Кун';

  @override
  String get radical => 'Ключ';

  @override
  String get strokeOrder => 'Порядок черт';

  @override
  String wordsWith(String kanji) {
    return 'Слова с $kanji';
  }

  @override
  String get commonFirst => 'Сначала частые';

  @override
  String get noneFound => 'Ничего не найдено';

  @override
  String frequencyRank(String rank) {
    return 'Место по частоте: $rank';
  }

  @override
  String get noStrokeData => 'Нет данных о чертах';

  @override
  String get previousStroke => 'Предыдущая черта';

  @override
  String get nextStroke => 'Следующая черта';

  @override
  String get play => 'Воспроизвести';

  @override
  String get pause => 'Пауза';

  @override
  String get replay => 'Повторить';

  @override
  String get speed => 'Скорость';

  @override
  String get loadingComponents => 'Загрузка компонентов…';

  @override
  String get tapComponents => 'Выбирайте компоненты, чтобы найти кандзи';

  @override
  String get strokesAny => 'любое';

  @override
  String strokesFilter(String value) {
    return 'Черт: $value';
  }

  @override
  String get pickComponents => 'Выберите компоненты';

  @override
  String get pickComponentsHint => 'Отметьте части, из которых состоит кандзи';

  @override
  String get noKanjiMatch => 'Подходящих кандзи нет';

  @override
  String get copyAllText => 'Копировать всё как текст';

  @override
  String get words => 'Слова';

  @override
  String get remove => 'Удалить';

  @override
  String get noFavoriteWords => 'Нет избранных слов';

  @override
  String get favoriteWordHint =>
      'Нажмите звёздочку у слова, чтобы сохранить его';

  @override
  String get noFavoriteKanji => 'Нет избранных кандзи';

  @override
  String get favoriteKanjiHint =>
      'Нажмите звёздочку у кандзи, чтобы сохранить его';

  @override
  String get clipboardEmpty => 'Буфер обмена пуст';

  @override
  String get pasteOrType => 'Вставьте или введите японский текст';

  @override
  String get paste => 'Вставить';

  @override
  String get readAction => 'Читать';

  @override
  String get edit => 'Изменить';

  @override
  String get noMatch => 'Совпадений нет';

  @override
  String get copy => 'Копировать';

  @override
  String copyWordValue(String value) {
    return 'Копировать слово: $value';
  }

  @override
  String copyReadingValue(String value) {
    return 'Копировать чтение: $value';
  }

  @override
  String get fullEntry => 'Вся статья';

  @override
  String get close => 'Закрыть';

  @override
  String get textTitle => 'Текст';

  @override
  String get undoStroke => 'Отменить черту';

  @override
  String get clearDrawing => 'Стереть рисунок';

  @override
  String get handwritingMissing =>
      'Нет данных рукописного ввода. Пересоберите словарь.';

  @override
  String get drawHint =>
      'Нарисуйте знак: варианты появляются после каждой черты';

  @override
  String get handwritingCanvas => 'Поле для рисования';

  @override
  String get filterAll => 'Все';

  @override
  String get allLevels => 'Все уровни';

  @override
  String get addFavorite => 'Добавить в избранное';

  @override
  String get removeFavorite => 'Убрать из избранного';

  @override
  String get noExamples => 'Для этого слова пока нет примеров.';

  @override
  String get showFewer => 'Свернуть';

  @override
  String get copySentenceHint =>
      'Копировать предложение (долгое нажатие: перевод)';

  @override
  String get theme => 'Тема';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeSystemHint => 'Как на устройстве, меняется сразу';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeLightHint => 'Светлый фон';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeDarkHint => 'Тёмно-серый фон';

  @override
  String get themeOled => 'OLED';

  @override
  String get themeOledHint => 'Чистый чёрный, экономит заряд на OLED-экранах';

  @override
  String get interfaceLanguage => 'Язык интерфейса';

  @override
  String get interfaceLanguageNote =>
      'Меню, кнопки и сообщения. Язык значений настраивается отдельно ниже.';

  @override
  String get meaningLanguage => 'Язык значений';

  @override
  String get meaningLanguageNote =>
      'Для каждого выбранного языка — своя строка (English, Deutsch, Русский). Если перевода нет, показывается английский. Значения кандзи всегда на английском (в KANJIDIC2 нет русского).';

  @override
  String get glossEnHint => 'Значения на английском';

  @override
  String get glossDeHint => 'Значения на немецком';

  @override
  String get glossRuHint => 'Значения на русском';

  @override
  String get showReadings => 'Показывать чтения в примерах';

  @override
  String get showReadingsHint => 'Строка каной под каждым примером';

  @override
  String get dataHeader => 'Данные';

  @override
  String get reinstallData => 'Переустановить словарь';

  @override
  String get reinstallDataHint =>
      'Копирует словарь заново. История и избранное сохраняются.';

  @override
  String get reinstallQuestion => 'Переустановить словарь?';

  @override
  String get reinstallBody =>
      'Это займёт немного времени. История и избранное сохраняются.';

  @override
  String get cancel => 'Отмена';

  @override
  String get reinstall => 'Переустановить';

  @override
  String get about => 'О приложении';

  @override
  String get aboutTile => 'О приложении и лицензии данных';

  @override
  String get aboutHeadline => 'Jibiki — офлайн-словарь японского языка';

  @override
  String aboutVersion(String app, String build, String data) {
    return 'Версия $app (сборка $build)\nДанные словаря: $data';
  }

  @override
  String get aboutVersionLoading => 'Версия …\n';

  @override
  String get aboutJmdict =>
      'Японские и английские словарные данные проекта JMdict, © Electronic Dictionary Research and Development Group (EDRDG), используются по лицензии EDRDG (CC BY-SA 4.0). Авторские права на немецкие и русские переводы в JMdict принадлежат отдельно их составителям. https://www.edrdg.org/wiki/index.php/JMdict-EDICT_Dictionary_Project https://www.edrdg.org/edrdg/licence.html';

  @override
  String get aboutKanjidic =>
      'Данные о кандзи из KANJIDIC2, © EDRDG, по лицензии EDRDG (CC BY-SA 4.0). https://www.edrdg.org/wiki/index.php/KANJIDIC_Project';

  @override
  String get aboutRadk =>
      'Данные о разложении кандзи на компоненты из файлов RADKFILE и KRADFILE, © EDRDG, по лицензии EDRDG (CC BY-SA 4.0). https://www.edrdg.org/krad/kradinf.html';

  @override
  String get aboutKanjivg =>
      'Данные о чертах из KanjiVG, © Ulrich Apel, лицензия CC BY-SA 3.0. https://kanjivg.tagaini.net';

  @override
  String get aboutJlptHeader => 'Уровни JLPT';

  @override
  String get aboutJlpt =>
      'Уровни N5–N1 — неофициальные списки сообщества: с 2010 года JLPT не публикует официальных списков слов и кандзи, поэтому уровень приблизителен. Списки: Jonathan Waller, https://www.tanos.co.uk/jlpt, лицензия Creative Commons Attribution (CC BY); сопоставлены со статьями JMdict по написанию и чтению. Собственное поле JLPT в KANJIDIC2 использует старую четырёхуровневую шкалу и не применяется.';

  @override
  String get aboutTatoeba =>
      'Примеры предложений, их переводы и японские чтения взяты из проекта Tatoeba (https://tatoeba.org); они добавлены сообществом Tatoeba и распространяются по лицензии Creative Commons Attribution 2.0 France (CC BY 2.0 FR; часть предложений — CC0). Предложения связаны со статьями словаря с помощью индексов слов JMdict из Tatoeba.';

  @override
  String get aboutConversionHeader => 'Преобразование';

  @override
  String get aboutConversion =>
      'JMdict и KANJIDIC2 преобразованы в JSON проектом jmdict-simplified (https://github.com/scriptin/jmdict-simplified).';

  @override
  String get aboutLicenceHeader => 'Лицензия этих данных';

  @override
  String get aboutLicence =>
      'База данных словаря в этом приложении — производное от перечисленных работ и распространяется на условиях CC BY-SA (о немецких и русских переводах см. JMdict выше).';

  @override
  String get aboutIconsHeader => 'Значки приложения';

  @override
  String get aboutIcons => 'Значки приложения — собственная работа автора.';

  @override
  String get aboutFontsHeader => 'Шрифты';

  @override
  String get aboutFonts =>
      'Manrope и Noto Sans JP, обе по лицензии SIL Open Font License 1.1. Полные тексты — в разделе «Лицензии открытого ПО».';

  @override
  String get aboutSoftwareHeader => 'Программы';

  @override
  String get licences => 'Лицензии открытого ПО';

  @override
  String get noSpace => 'Недостаточно свободного места';

  @override
  String get installFailed => 'Не удалось установить словарь';

  @override
  String get noSpaceHint =>
      'Словарю нужно около 250 МБ. Освободите место и повторите.';

  @override
  String installFailedHint(String error) {
    return 'Повторите попытку. Если ошибка не исчезает, переустановите приложение. Подробности в jibiki.log.\n\n$error';
  }

  @override
  String get retry => 'Повторить';

  @override
  String get preparing => 'Подготовка словаря…';

  @override
  String preparingPercent(String percent) {
    return 'Подготовка словаря… $percent%';
  }

  @override
  String get preparingHint =>
      'Нужно только при первом запуске и после обновлений.';

  @override
  String strokes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n черты',
      many: '$n черт',
      few: '$n черты',
      one: '$n черта',
    );
    return '$_temp0';
  }

  @override
  String kanjiCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n кандзи',
      many: '$n кандзи',
      few: '$n кандзи',
      one: '$n кандзи',
    );
    return '$_temp0';
  }

  @override
  String kanjiCountFirst(int n, int shown) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n кандзи',
      one: '$n кандзи',
    );
    return '$_temp0 (показаны первые $shown)';
  }

  @override
  String copiedFavorites(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Скопировано $n записи',
      many: 'Скопировано $n записей',
      few: 'Скопированы $n записи',
      one: 'Скопирована $n запись',
      zero: 'Нечего копировать',
    );
    return '$_temp0';
  }

  @override
  String showAllExamples(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Показать все $n примера',
      many: 'Показать все $n примеров',
      few: 'Показать все $n примера',
      one: 'Показать $n пример',
    );
    return '$_temp0';
  }

  @override
  String get deinfTeForm => 'те-форма';

  @override
  String get deinfPast => 'прошедшее время';

  @override
  String get deinfVolitional => 'волитив';

  @override
  String get deinfImperative => 'повелительное';

  @override
  String get deinfConditionalBa => 'условное (ば)';

  @override
  String get deinfPotential => 'потенциальный залог';

  @override
  String get deinfPassive => 'страдательный залог';

  @override
  String get deinfCausative => 'побудительный залог';

  @override
  String get deinfCausativePassive => 'побудительно-страдательный';

  @override
  String get deinfPassivePotential => 'страдательный/потенциальный';

  @override
  String get deinfPotentialColloquial => 'потенциальный (разг.)';

  @override
  String get deinfNegativeClassical => 'отрицание (книжн.)';

  @override
  String get deinfNounSuru => 'существительное + する';

  @override
  String get deinfNegative => 'отрицание';

  @override
  String get deinfAdverbial => 'наречная форма';

  @override
  String get deinfConditionalTara => 'условное (たら)';

  @override
  String get deinfNounForm => 'форма существительного';

  @override
  String get deinfWantTo => 'желание (хотеть)';

  @override
  String get deinfWithoutDoing => 'не делая';

  @override
  String get deinfNegativeArchaic => 'отрицание (устар.)';

  @override
  String get deinfTari => 'форма たり';

  @override
  String get deinfConditionalNara => 'условное (なら)';

  @override
  String get deinfPolitePastNegative => 'вежл. прош. отрицание';

  @override
  String get deinfPolitePast => 'вежл. прошедшее';

  @override
  String get deinfPoliteNegative => 'вежл. отрицание';

  @override
  String get deinfPoliteVolitional => 'вежл. волитив';

  @override
  String get deinfPoliteTeForm => 'вежл. те-форма';

  @override
  String get deinfPolite => 'вежливая форма';

  @override
  String get deinfWhileDoing => 'одновременное действие';

  @override
  String get deinfProgressive => 'длительный вид';

  @override
  String get deinfProgressiveContracted => 'длительный вид (стяж.)';

  @override
  String get deinfPreparation => 'заранее (ておく)';

  @override
  String get deinfCompletion => 'завершённость';

  @override
  String get deinfPreparationContracted => 'заранее (стяж.)';

  @override
  String get deinfCompletionContracted => 'завершённость (стяж.)';

  @override
  String get deinfStem => 'основа';

  @override
  String get posN => 'существительное';

  @override
  String get posNAdv => 'наречное существительное';

  @override
  String get posNTime => 'существительное времени';

  @override
  String get posNPref => 'существительное-префикс';

  @override
  String get posNSuf => 'существительное-суффикс';

  @override
  String get posNProper => 'имя собственное';

  @override
  String get posPronoun => 'местоимение';

  @override
  String get posAdjI => 'い-прилагательное';

  @override
  String get posAdjIx => 'い-прилагательное (いい/よい)';

  @override
  String get posAdjNa => 'な-прилагательное';

  @override
  String get posAdjNo => 'существительное с の';

  @override
  String get posAdjPn => 'предименное определение';

  @override
  String get posAdjT => 'たる-прилагательное';

  @override
  String get posAdjF => 'определение перед существительным';

  @override
  String get posAdv => 'наречие';

  @override
  String get posAdvTo => 'наречие с と';

  @override
  String get posAux => 'вспомогательное слово';

  @override
  String get posAuxV => 'вспомогательный глагол';

  @override
  String get posAuxAdj => 'вспомогательное прилагательное';

  @override
  String get posConj => 'союз';

  @override
  String get posCopula => 'связка';

  @override
  String get posCounter => 'счётное слово';

  @override
  String get posExp => 'выражение';

  @override
  String get posInt => 'междометие';

  @override
  String get posNum => 'числительное';

  @override
  String get posPref => 'префикс';

  @override
  String get posSuf => 'суффикс';

  @override
  String get posPrt => 'частица';

  @override
  String get posUnc => 'без категории';

  @override
  String get posV1 => 'глагол II спряжения (итидан)';

  @override
  String get posV1S => 'глагол итидан (тип くれる)';

  @override
  String get posV5Aru => 'глагол годан (тип ある)';

  @override
  String get posV5B => 'глагол годан на ぶ';

  @override
  String get posV5G => 'глагол годан на ぐ';

  @override
  String get posV5K => 'глагол годан на く';

  @override
  String get posV5KS => 'глагол годан (тип 行く)';

  @override
  String get posV5M => 'глагол годан на む';

  @override
  String get posV5N => 'глагол годан на ぬ';

  @override
  String get posV5R => 'глагол годан на る';

  @override
  String get posV5RI => 'глагол годан на る (неправильный)';

  @override
  String get posV5S => 'глагол годан на す';

  @override
  String get posV5T => 'глагол годан на つ';

  @override
  String get posV5U => 'глагол годан на う';

  @override
  String get posV5US => 'глагол годан на う (особый)';

  @override
  String get posVk => 'неправильный глагол 来る';

  @override
  String get posVs => 'образует глагол с する';

  @override
  String get posVsI => 'глагол する';

  @override
  String get posVsS => 'глагол する (особый)';

  @override
  String get posVsC => 'глагол す, предшественник する';

  @override
  String get posVz => 'глагол на ずる';

  @override
  String get posVi => 'непереходный глагол';

  @override
  String get posVt => 'переходный глагол';
}
