// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get readText => 'Read text';

  @override
  String get searchByComponents => 'Search by components';

  @override
  String get favorites => 'Favorites';

  @override
  String get settings => 'Settings';

  @override
  String get searching => 'Searching…';

  @override
  String get noResults => 'No results';

  @override
  String get noResultsHint => 'Try kana, romaji or an English word';

  @override
  String get noResultsLevelHint => 'Try another level or clear the filter';

  @override
  String get searchIdleTitle => 'Search the dictionary';

  @override
  String get searchHint => 'Kanji, kana, romaji, English';

  @override
  String get recent => 'Recent';

  @override
  String get clearHistory => 'Clear history';

  @override
  String get clear => 'Clear';

  @override
  String get handwriting => 'Handwriting';

  @override
  String get closeHandwriting => 'Close handwriting';

  @override
  String get common => 'common';

  @override
  String copied(String text) {
    return 'Copied: $text';
  }

  @override
  String get word => 'Word';

  @override
  String get entryNotFound => 'Entry not found';

  @override
  String get writtenForms => 'Written forms';

  @override
  String get readings => 'Readings';

  @override
  String get meanings => 'Meanings';

  @override
  String get examples => 'Examples';

  @override
  String get kanji => 'Kanji';

  @override
  String get copyWord => 'Copy word';

  @override
  String get copyReading => 'Copy reading';

  @override
  String get copyMeaning => 'Copy meaning';

  @override
  String kanjiNamed(String kanji) {
    return 'Kanji $kanji';
  }

  @override
  String grade(String grade) {
    return 'Grade $grade';
  }

  @override
  String get secondarySchool => 'Secondary school';

  @override
  String get jinmeiyo => 'Jinmeiyō (names)';

  @override
  String kangxiRadical(String radical, String number) {
    return '$radical  (Kangxi radical $number)';
  }

  @override
  String get copyKanji => 'Copy kanji';

  @override
  String get copyMeanings => 'Copy meanings';

  @override
  String get copyReadings => 'Copy readings';

  @override
  String get kanjiNotFound => 'Kanji not found';

  @override
  String get onReading => 'On';

  @override
  String get kunReading => 'Kun';

  @override
  String get radical => 'Radical';

  @override
  String get strokeOrder => 'Stroke order';

  @override
  String wordsWith(String kanji) {
    return 'Words with $kanji';
  }

  @override
  String get commonFirst => 'Common first';

  @override
  String get noneFound => 'None found';

  @override
  String frequencyRank(String rank) {
    return 'Frequency rank $rank';
  }

  @override
  String get noStrokeData => 'No stroke data';

  @override
  String get previousStroke => 'Previous stroke';

  @override
  String get nextStroke => 'Next stroke';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get replay => 'Replay';

  @override
  String get speed => 'Speed';

  @override
  String get loadingComponents => 'Loading components…';

  @override
  String get tapComponents => 'Tap components to find kanji';

  @override
  String get strokesAny => 'any';

  @override
  String strokesFilter(String value) {
    return 'Strokes: $value';
  }

  @override
  String get pickComponents => 'Pick components';

  @override
  String get pickComponentsHint => 'Select the shapes a kanji contains';

  @override
  String get noKanjiMatch => 'No kanji match';

  @override
  String get copyAllText => 'Copy all as text';

  @override
  String get words => 'Words';

  @override
  String get remove => 'Remove';

  @override
  String get noFavoriteWords => 'No favorite words';

  @override
  String get favoriteWordHint => 'Tap the star on a word to save it';

  @override
  String get noFavoriteKanji => 'No favorite kanji';

  @override
  String get favoriteKanjiHint => 'Tap the star on a kanji to save it';

  @override
  String get clipboardEmpty => 'Clipboard is empty';

  @override
  String get pasteOrType => 'Paste or type Japanese text';

  @override
  String get paste => 'Paste';

  @override
  String get readAction => 'Read';

  @override
  String get edit => 'Edit';

  @override
  String get noMatch => 'No match';

  @override
  String get copy => 'Copy';

  @override
  String copyWordValue(String value) {
    return 'Copy word: $value';
  }

  @override
  String copyReadingValue(String value) {
    return 'Copy reading: $value';
  }

  @override
  String get fullEntry => 'Full entry';

  @override
  String get close => 'Close';

  @override
  String get textTitle => 'Text';

  @override
  String get undoStroke => 'Undo stroke';

  @override
  String get clearDrawing => 'Clear drawing';

  @override
  String get handwritingMissing =>
      'Handwriting data is missing. Rebuild the dictionary.';

  @override
  String get drawHint =>
      'Draw a character; candidates appear after each stroke';

  @override
  String get handwritingCanvas => 'Handwriting canvas';

  @override
  String get filterAll => 'All';

  @override
  String get allLevels => 'All levels';

  @override
  String get addFavorite => 'Add to favorites';

  @override
  String get removeFavorite => 'Remove from favorites';

  @override
  String get noExamples => 'No example sentences for this word yet.';

  @override
  String get showFewer => 'Show fewer';

  @override
  String get copySentenceHint => 'Copy sentence (long press: translation)';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeSystemHint => 'Follows the device, live';

  @override
  String get themeLight => 'Light';

  @override
  String get themeLightHint => 'Bright surfaces';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeDarkHint => 'Dark grey surfaces';

  @override
  String get themeOled => 'OLED';

  @override
  String get themeOledHint => 'Pure black, saves battery on OLED screens';

  @override
  String get interfaceLanguage => 'Interface language';

  @override
  String get interfaceLanguageNote =>
      'Menus, buttons and messages. Meanings are set separately below.';

  @override
  String get meaningLanguage => 'Meaning language';

  @override
  String get meaningLanguageNote =>
      'Each selected language gets its own line (English, Deutsch, Русский). Words without it fall back to English. Kanji meanings are always English (KANJIDIC2 has no Russian).';

  @override
  String get glossEnHint => 'English meanings';

  @override
  String get glossDeHint => 'German meanings';

  @override
  String get glossRuHint => 'Russian meanings';

  @override
  String get showReadings => 'Show readings in examples';

  @override
  String get showReadingsHint => 'Kana line under each example sentence';

  @override
  String get dataHeader => 'Data';

  @override
  String get reinstallData => 'Reinstall dictionary data';

  @override
  String get reinstallDataHint =>
      'Copies the dictionary again. History and favorites are kept.';

  @override
  String get reinstallQuestion => 'Reinstall dictionary data?';

  @override
  String get reinstallBody =>
      'This takes a moment. History and favorites are kept.';

  @override
  String get cancel => 'Cancel';

  @override
  String get reinstall => 'Reinstall';

  @override
  String get about => 'About';

  @override
  String get aboutTile => 'About & data licences';

  @override
  String get aboutHeadline => 'Jibiki – offline Japanese dictionary';

  @override
  String aboutVersion(String app, String build, String data) {
    return 'Version $app (build $build)\nDictionary data $data';
  }

  @override
  String get aboutVersionLoading => 'Version …\n';

  @override
  String get aboutJmdict =>
      'Japanese and English dictionary data from the JMdict project, © the Electronic Dictionary Research and Development Group (EDRDG), used under the EDRDG licence (CC BY-SA 4.0). The German and Russian translations in JMdict are under separate copyright held by their compilers. https://www.edrdg.org/wiki/index.php/JMdict-EDICT_Dictionary_Project https://www.edrdg.org/edrdg/licence.html';

  @override
  String get aboutKanjidic =>
      'Kanji data from KANJIDIC2, © EDRDG, used under the EDRDG licence (CC BY-SA 4.0). https://www.edrdg.org/wiki/index.php/KANJIDIC_Project';

  @override
  String get aboutRadk =>
      'Kanji component (radical) decomposition data from the RADKFILE and KRADFILE files, © EDRDG, used under the EDRDG licence (CC BY-SA 4.0). https://www.edrdg.org/krad/kradinf.html';

  @override
  String get aboutKanjivg =>
      'Stroke data from KanjiVG, © Ulrich Apel, licensed under CC BY-SA 3.0. https://kanjivg.tagaini.net';

  @override
  String get aboutJlptHeader => 'JLPT levels';

  @override
  String get aboutJlpt =>
      'The N5-N1 levels are unofficial community lists: the JLPT has published no official vocabulary or kanji lists since 2010, so a level is an estimate. Lists by Jonathan Waller, https://www.tanos.co.uk/jlpt, licensed under Creative Commons Attribution (CC BY); matched to JMdict entries by written form and reading. KANJIDIC2\'s own JLPT field uses the pre-2010 four-level scale and is not used.';

  @override
  String get aboutTatoeba =>
      'Example sentences, their translations and Japanese readings come from the Tatoeba Project (https://tatoeba.org), contributed by the Tatoeba community and licensed under Creative Commons Attribution 2.0 France (CC BY 2.0 FR; some sentences CC0). Sentences are linked to dictionary entries with Tatoeba\'s JMdict word indices.';

  @override
  String get aboutConversionHeader => 'Conversion';

  @override
  String get aboutConversion =>
      'JMdict and KANJIDIC2 were converted to JSON by the jmdict-simplified project (https://github.com/scriptin/jmdict-simplified).';

  @override
  String get aboutLicenceHeader => 'Licence of this data';

  @override
  String get aboutLicence =>
      'The dictionary database bundled in this app is a derivative of the above works and is shared under CC BY-SA terms (the German and Russian translations: see JMdict above).';

  @override
  String get aboutIconsHeader => 'App icons';

  @override
  String get aboutIcons => 'The app icons are the author\'s own work.';

  @override
  String get aboutFontsHeader => 'Fonts';

  @override
  String get aboutFonts =>
      'Manrope and Noto Sans JP, both licensed under the SIL Open Font License 1.1. The full texts are under Open-source licences.';

  @override
  String get aboutSoftwareHeader => 'Software';

  @override
  String get licences => 'Open-source licences';

  @override
  String get noSpace => 'Not enough free space';

  @override
  String get installFailed => 'Could not install the dictionary';

  @override
  String get noSpaceHint =>
      'The dictionary needs about 250 MB. Free some space, then try again.';

  @override
  String installFailedHint(String error) {
    return 'Try again. If it keeps failing, reinstall the app. Details are in jibiki.log.\n\n$error';
  }

  @override
  String get retry => 'Retry';

  @override
  String get preparing => 'Preparing dictionary…';

  @override
  String preparingPercent(String percent) {
    return 'Preparing dictionary… $percent%';
  }

  @override
  String get preparingHint => 'Only needed on first launch and after updates.';

  @override
  String strokes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n strokes',
      one: '$n stroke',
    );
    return '$_temp0';
  }

  @override
  String kanjiCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kanji',
      one: '$n kanji',
    );
    return '$_temp0';
  }

  @override
  String kanjiCountFirst(int n, int shown) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kanji',
      one: '$n kanji',
    );
    return '$_temp0 (first $shown)';
  }

  @override
  String copiedFavorites(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Copied $n favorites',
      one: 'Copied $n favorite',
      zero: 'Nothing to copy',
    );
    return '$_temp0';
  }

  @override
  String showAllExamples(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Show all $n examples',
      one: 'Show $n example',
    );
    return '$_temp0';
  }

  @override
  String get deinfTeForm => 'te-form';

  @override
  String get deinfPast => 'past';

  @override
  String get deinfVolitional => 'volitional';

  @override
  String get deinfImperative => 'imperative';

  @override
  String get deinfConditionalBa => 'conditional (ば)';

  @override
  String get deinfPotential => 'potential';

  @override
  String get deinfPassive => 'passive';

  @override
  String get deinfCausative => 'causative';

  @override
  String get deinfCausativePassive => 'causative-passive';

  @override
  String get deinfPassivePotential => 'passive/potential';

  @override
  String get deinfPotentialColloquial => 'potential (colloquial)';

  @override
  String get deinfNegativeClassical => 'negative (classical)';

  @override
  String get deinfNounSuru => 'noun + する';

  @override
  String get deinfNegative => 'negative';

  @override
  String get deinfAdverbial => 'adverbial';

  @override
  String get deinfConditionalTara => 'conditional (たら)';

  @override
  String get deinfNounForm => 'noun form';

  @override
  String get deinfWantTo => 'want to';

  @override
  String get deinfWithoutDoing => 'without doing';

  @override
  String get deinfNegativeArchaic => 'negative (archaic)';

  @override
  String get deinfTari => 'tari';

  @override
  String get deinfConditionalNara => 'conditional (なら)';

  @override
  String get deinfPolitePastNegative => 'polite past negative';

  @override
  String get deinfPolitePast => 'polite past';

  @override
  String get deinfPoliteNegative => 'polite negative';

  @override
  String get deinfPoliteVolitional => 'polite volitional';

  @override
  String get deinfPoliteTeForm => 'polite te-form';

  @override
  String get deinfPolite => 'polite';

  @override
  String get deinfWhileDoing => 'while doing';

  @override
  String get deinfProgressive => 'progressive';

  @override
  String get deinfProgressiveContracted => 'progressive (contracted)';

  @override
  String get deinfPreparation => 'preparation';

  @override
  String get deinfCompletion => 'completion';

  @override
  String get deinfPreparationContracted => 'preparation (contracted)';

  @override
  String get deinfCompletionContracted => 'completion (contracted)';

  @override
  String get deinfStem => 'stem';

  @override
  String get posN => 'noun';

  @override
  String get posNAdv => 'adverbial noun';

  @override
  String get posNTime => 'temporal noun';

  @override
  String get posNPref => 'noun used as a prefix';

  @override
  String get posNSuf => 'noun used as a suffix';

  @override
  String get posNProper => 'proper noun';

  @override
  String get posPronoun => 'pronoun';

  @override
  String get posAdjI => 'i-adjective';

  @override
  String get posAdjIx => 'i-adjective (いい/よい)';

  @override
  String get posAdjNa => 'na-adjective';

  @override
  String get posAdjNo => 'noun taking の';

  @override
  String get posAdjPn => 'pre-noun adjectival';

  @override
  String get posAdjT => 'taru-adjective';

  @override
  String get posAdjF => 'noun or verb used attributively';

  @override
  String get posAdv => 'adverb';

  @override
  String get posAdvTo => 'adverb taking と';

  @override
  String get posAux => 'auxiliary';

  @override
  String get posAuxV => 'auxiliary verb';

  @override
  String get posAuxAdj => 'auxiliary adjective';

  @override
  String get posConj => 'conjunction';

  @override
  String get posCopula => 'copula';

  @override
  String get posCounter => 'counter';

  @override
  String get posExp => 'expression';

  @override
  String get posInt => 'interjection';

  @override
  String get posNum => 'numeral';

  @override
  String get posPref => 'prefix';

  @override
  String get posSuf => 'suffix';

  @override
  String get posPrt => 'particle';

  @override
  String get posUnc => 'unclassified';

  @override
  String get posV1 => 'ichidan verb';

  @override
  String get posV1S => 'ichidan verb (くれる type)';

  @override
  String get posV5Aru => 'godan verb (ある type)';

  @override
  String get posV5B => 'godan verb in ぶ';

  @override
  String get posV5G => 'godan verb in ぐ';

  @override
  String get posV5K => 'godan verb in く';

  @override
  String get posV5KS => 'godan verb (行く type)';

  @override
  String get posV5M => 'godan verb in む';

  @override
  String get posV5N => 'godan verb in ぬ';

  @override
  String get posV5R => 'godan verb in る';

  @override
  String get posV5RI => 'godan verb in る (irregular)';

  @override
  String get posV5S => 'godan verb in す';

  @override
  String get posV5T => 'godan verb in つ';

  @override
  String get posV5U => 'godan verb in う';

  @override
  String get posV5US => 'godan verb in う (special)';

  @override
  String get posVk => 'irregular verb 来る';

  @override
  String get posVs => 'takes する';

  @override
  String get posVsI => 'する verb';

  @override
  String get posVsS => 'する verb (special)';

  @override
  String get posVsC => 'す verb, precursor of する';

  @override
  String get posVz => 'ずる verb';

  @override
  String get posVi => 'intransitive verb';

  @override
  String get posVt => 'transitive verb';
}
