import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
    Locale('ru'),
  ];

  /// No description provided for @readText.
  ///
  /// In en, this message translates to:
  /// **'Read text'**
  String get readText;

  /// No description provided for @searchByComponents.
  ///
  /// In en, this message translates to:
  /// **'Search by components'**
  String get searchByComponents;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @searching.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get searching;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @noResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try kana, romaji or an English word'**
  String get noResultsHint;

  /// No description provided for @noResultsLevelHint.
  ///
  /// In en, this message translates to:
  /// **'Try another level or clear the filter'**
  String get noResultsLevelHint;

  /// No description provided for @searchIdleTitle.
  ///
  /// In en, this message translates to:
  /// **'Search the dictionary'**
  String get searchIdleTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Kanji, kana, romaji, English'**
  String get searchHint;

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recent;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get clearHistory;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @handwriting.
  ///
  /// In en, this message translates to:
  /// **'Handwriting'**
  String get handwriting;

  /// No description provided for @closeHandwriting.
  ///
  /// In en, this message translates to:
  /// **'Close handwriting'**
  String get closeHandwriting;

  /// No description provided for @common.
  ///
  /// In en, this message translates to:
  /// **'common'**
  String get common;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied: {text}'**
  String copied(String text);

  /// No description provided for @word.
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get word;

  /// No description provided for @entryNotFound.
  ///
  /// In en, this message translates to:
  /// **'Entry not found'**
  String get entryNotFound;

  /// No description provided for @writtenForms.
  ///
  /// In en, this message translates to:
  /// **'Written forms'**
  String get writtenForms;

  /// No description provided for @readings.
  ///
  /// In en, this message translates to:
  /// **'Readings'**
  String get readings;

  /// No description provided for @meanings.
  ///
  /// In en, this message translates to:
  /// **'Meanings'**
  String get meanings;

  /// No description provided for @examples.
  ///
  /// In en, this message translates to:
  /// **'Examples'**
  String get examples;

  /// No description provided for @kanji.
  ///
  /// In en, this message translates to:
  /// **'Kanji'**
  String get kanji;

  /// No description provided for @copyWord.
  ///
  /// In en, this message translates to:
  /// **'Copy word'**
  String get copyWord;

  /// No description provided for @copyReading.
  ///
  /// In en, this message translates to:
  /// **'Copy reading'**
  String get copyReading;

  /// No description provided for @copyMeaning.
  ///
  /// In en, this message translates to:
  /// **'Copy meaning'**
  String get copyMeaning;

  /// No description provided for @kanjiNamed.
  ///
  /// In en, this message translates to:
  /// **'Kanji {kanji}'**
  String kanjiNamed(String kanji);

  /// No description provided for @grade.
  ///
  /// In en, this message translates to:
  /// **'Grade {grade}'**
  String grade(String grade);

  /// No description provided for @secondarySchool.
  ///
  /// In en, this message translates to:
  /// **'Secondary school'**
  String get secondarySchool;

  /// No description provided for @jinmeiyo.
  ///
  /// In en, this message translates to:
  /// **'Jinmeiyō (names)'**
  String get jinmeiyo;

  /// No description provided for @kangxiRadical.
  ///
  /// In en, this message translates to:
  /// **'{radical}  (Kangxi radical {number})'**
  String kangxiRadical(String radical, String number);

  /// No description provided for @copyKanji.
  ///
  /// In en, this message translates to:
  /// **'Copy kanji'**
  String get copyKanji;

  /// No description provided for @copyMeanings.
  ///
  /// In en, this message translates to:
  /// **'Copy meanings'**
  String get copyMeanings;

  /// No description provided for @copyReadings.
  ///
  /// In en, this message translates to:
  /// **'Copy readings'**
  String get copyReadings;

  /// No description provided for @kanjiNotFound.
  ///
  /// In en, this message translates to:
  /// **'Kanji not found'**
  String get kanjiNotFound;

  /// No description provided for @onReading.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get onReading;

  /// No description provided for @kunReading.
  ///
  /// In en, this message translates to:
  /// **'Kun'**
  String get kunReading;

  /// No description provided for @radical.
  ///
  /// In en, this message translates to:
  /// **'Radical'**
  String get radical;

  /// No description provided for @strokeOrder.
  ///
  /// In en, this message translates to:
  /// **'Stroke order'**
  String get strokeOrder;

  /// No description provided for @wordsWith.
  ///
  /// In en, this message translates to:
  /// **'Words with {kanji}'**
  String wordsWith(String kanji);

  /// No description provided for @commonFirst.
  ///
  /// In en, this message translates to:
  /// **'Common first'**
  String get commonFirst;

  /// No description provided for @noneFound.
  ///
  /// In en, this message translates to:
  /// **'None found'**
  String get noneFound;

  /// No description provided for @frequencyRank.
  ///
  /// In en, this message translates to:
  /// **'Frequency rank {rank}'**
  String frequencyRank(String rank);

  /// No description provided for @noStrokeData.
  ///
  /// In en, this message translates to:
  /// **'No stroke data'**
  String get noStrokeData;

  /// No description provided for @previousStroke.
  ///
  /// In en, this message translates to:
  /// **'Previous stroke'**
  String get previousStroke;

  /// No description provided for @nextStroke.
  ///
  /// In en, this message translates to:
  /// **'Next stroke'**
  String get nextStroke;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @replay.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replay;

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @loadingComponents.
  ///
  /// In en, this message translates to:
  /// **'Loading components…'**
  String get loadingComponents;

  /// No description provided for @tapComponents.
  ///
  /// In en, this message translates to:
  /// **'Tap components to find kanji'**
  String get tapComponents;

  /// No description provided for @strokesAny.
  ///
  /// In en, this message translates to:
  /// **'any'**
  String get strokesAny;

  /// No description provided for @strokesFilter.
  ///
  /// In en, this message translates to:
  /// **'Strokes: {value}'**
  String strokesFilter(String value);

  /// No description provided for @pickComponents.
  ///
  /// In en, this message translates to:
  /// **'Pick components'**
  String get pickComponents;

  /// No description provided for @pickComponentsHint.
  ///
  /// In en, this message translates to:
  /// **'Select the shapes a kanji contains'**
  String get pickComponentsHint;

  /// No description provided for @noKanjiMatch.
  ///
  /// In en, this message translates to:
  /// **'No kanji match'**
  String get noKanjiMatch;

  /// No description provided for @copyAllText.
  ///
  /// In en, this message translates to:
  /// **'Copy all as text'**
  String get copyAllText;

  /// No description provided for @words.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get words;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @noFavoriteWords.
  ///
  /// In en, this message translates to:
  /// **'No favorite words'**
  String get noFavoriteWords;

  /// No description provided for @favoriteWordHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the star on a word to save it'**
  String get favoriteWordHint;

  /// No description provided for @noFavoriteKanji.
  ///
  /// In en, this message translates to:
  /// **'No favorite kanji'**
  String get noFavoriteKanji;

  /// No description provided for @favoriteKanjiHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the star on a kanji to save it'**
  String get favoriteKanjiHint;

  /// No description provided for @clipboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Clipboard is empty'**
  String get clipboardEmpty;

  /// No description provided for @pasteOrType.
  ///
  /// In en, this message translates to:
  /// **'Paste or type Japanese text'**
  String get pasteOrType;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @readAction.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get readAction;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @noMatch.
  ///
  /// In en, this message translates to:
  /// **'No match'**
  String get noMatch;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copyWordValue.
  ///
  /// In en, this message translates to:
  /// **'Copy word: {value}'**
  String copyWordValue(String value);

  /// No description provided for @copyReadingValue.
  ///
  /// In en, this message translates to:
  /// **'Copy reading: {value}'**
  String copyReadingValue(String value);

  /// No description provided for @fullEntry.
  ///
  /// In en, this message translates to:
  /// **'Full entry'**
  String get fullEntry;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @textTitle.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get textTitle;

  /// No description provided for @undoStroke.
  ///
  /// In en, this message translates to:
  /// **'Undo stroke'**
  String get undoStroke;

  /// No description provided for @clearDrawing.
  ///
  /// In en, this message translates to:
  /// **'Clear drawing'**
  String get clearDrawing;

  /// No description provided for @handwritingMissing.
  ///
  /// In en, this message translates to:
  /// **'Handwriting data is missing. Rebuild the dictionary.'**
  String get handwritingMissing;

  /// No description provided for @drawHint.
  ///
  /// In en, this message translates to:
  /// **'Draw a character; candidates appear after each stroke'**
  String get drawHint;

  /// No description provided for @handwritingCanvas.
  ///
  /// In en, this message translates to:
  /// **'Handwriting canvas'**
  String get handwritingCanvas;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @allLevels.
  ///
  /// In en, this message translates to:
  /// **'All levels'**
  String get allLevels;

  /// No description provided for @addFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFavorite;

  /// No description provided for @noExamples.
  ///
  /// In en, this message translates to:
  /// **'No example sentences for this word yet.'**
  String get noExamples;

  /// No description provided for @showFewer.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get showFewer;

  /// No description provided for @copySentenceHint.
  ///
  /// In en, this message translates to:
  /// **'Copy sentence (long press: translation)'**
  String get copySentenceHint;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeSystemHint.
  ///
  /// In en, this message translates to:
  /// **'Follows the device, live'**
  String get themeSystemHint;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeLightHint.
  ///
  /// In en, this message translates to:
  /// **'Bright surfaces'**
  String get themeLightHint;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeDarkHint.
  ///
  /// In en, this message translates to:
  /// **'Dark grey surfaces'**
  String get themeDarkHint;

  /// No description provided for @themeOled.
  ///
  /// In en, this message translates to:
  /// **'OLED'**
  String get themeOled;

  /// No description provided for @themeOledHint.
  ///
  /// In en, this message translates to:
  /// **'Pure black, saves battery on OLED screens'**
  String get themeOledHint;

  /// No description provided for @interfaceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Interface language'**
  String get interfaceLanguage;

  /// No description provided for @interfaceLanguageNote.
  ///
  /// In en, this message translates to:
  /// **'Menus, buttons and messages. Meanings are set separately below.'**
  String get interfaceLanguageNote;

  /// No description provided for @meaningLanguage.
  ///
  /// In en, this message translates to:
  /// **'Meaning language'**
  String get meaningLanguage;

  /// No description provided for @meaningLanguageNote.
  ///
  /// In en, this message translates to:
  /// **'Each selected language gets its own line (English, Deutsch, Русский). Words without it fall back to English. Kanji meanings are always English (KANJIDIC2 has no Russian).'**
  String get meaningLanguageNote;

  /// No description provided for @glossEnHint.
  ///
  /// In en, this message translates to:
  /// **'English meanings'**
  String get glossEnHint;

  /// No description provided for @glossDeHint.
  ///
  /// In en, this message translates to:
  /// **'German meanings'**
  String get glossDeHint;

  /// No description provided for @glossRuHint.
  ///
  /// In en, this message translates to:
  /// **'Russian meanings'**
  String get glossRuHint;

  /// No description provided for @showReadings.
  ///
  /// In en, this message translates to:
  /// **'Show readings in examples'**
  String get showReadings;

  /// No description provided for @showReadingsHint.
  ///
  /// In en, this message translates to:
  /// **'Kana line under each example sentence'**
  String get showReadingsHint;

  /// No description provided for @dataHeader.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataHeader;

  /// No description provided for @reinstallData.
  ///
  /// In en, this message translates to:
  /// **'Reinstall dictionary data'**
  String get reinstallData;

  /// No description provided for @reinstallDataHint.
  ///
  /// In en, this message translates to:
  /// **'Copies the dictionary again. History and favorites are kept.'**
  String get reinstallDataHint;

  /// No description provided for @reinstallQuestion.
  ///
  /// In en, this message translates to:
  /// **'Reinstall dictionary data?'**
  String get reinstallQuestion;

  /// No description provided for @reinstallBody.
  ///
  /// In en, this message translates to:
  /// **'This takes a moment. History and favorites are kept.'**
  String get reinstallBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @reinstall.
  ///
  /// In en, this message translates to:
  /// **'Reinstall'**
  String get reinstall;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutTile.
  ///
  /// In en, this message translates to:
  /// **'About & data licences'**
  String get aboutTile;

  /// No description provided for @aboutHeadline.
  ///
  /// In en, this message translates to:
  /// **'Jibiki – offline Japanese dictionary'**
  String get aboutHeadline;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {app} (build {build})\nDictionary data {data}'**
  String aboutVersion(String app, String build, String data);

  /// No description provided for @aboutVersionLoading.
  ///
  /// In en, this message translates to:
  /// **'Version …\n'**
  String get aboutVersionLoading;

  /// No description provided for @aboutJmdict.
  ///
  /// In en, this message translates to:
  /// **'Japanese and English dictionary data from the JMdict project, © the Electronic Dictionary Research and Development Group (EDRDG), used under the EDRDG licence (CC BY-SA 4.0). The German and Russian translations in JMdict are under separate copyright held by their compilers. https://www.edrdg.org/wiki/index.php/JMdict-EDICT_Dictionary_Project https://www.edrdg.org/edrdg/licence.html'**
  String get aboutJmdict;

  /// No description provided for @aboutKanjidic.
  ///
  /// In en, this message translates to:
  /// **'Kanji data from KANJIDIC2, © EDRDG, used under the EDRDG licence (CC BY-SA 4.0). https://www.edrdg.org/wiki/index.php/KANJIDIC_Project'**
  String get aboutKanjidic;

  /// No description provided for @aboutRadk.
  ///
  /// In en, this message translates to:
  /// **'Kanji component (radical) decomposition data from the RADKFILE and KRADFILE files, © EDRDG, used under the EDRDG licence (CC BY-SA 4.0). https://www.edrdg.org/krad/kradinf.html'**
  String get aboutRadk;

  /// No description provided for @aboutKanjivg.
  ///
  /// In en, this message translates to:
  /// **'Stroke data from KanjiVG, © Ulrich Apel, licensed under CC BY-SA 3.0. https://kanjivg.tagaini.net'**
  String get aboutKanjivg;

  /// No description provided for @aboutJlptHeader.
  ///
  /// In en, this message translates to:
  /// **'JLPT levels'**
  String get aboutJlptHeader;

  /// No description provided for @aboutJlpt.
  ///
  /// In en, this message translates to:
  /// **'The N5-N1 levels are unofficial community lists: the JLPT has published no official vocabulary or kanji lists since 2010, so a level is an estimate. Lists by Jonathan Waller, https://www.tanos.co.uk/jlpt, licensed under Creative Commons Attribution (CC BY); matched to JMdict entries by written form and reading. KANJIDIC2\'s own JLPT field uses the pre-2010 four-level scale and is not used.'**
  String get aboutJlpt;

  /// No description provided for @aboutTatoeba.
  ///
  /// In en, this message translates to:
  /// **'Example sentences, their translations and Japanese readings come from the Tatoeba Project (https://tatoeba.org), contributed by the Tatoeba community and licensed under Creative Commons Attribution 2.0 France (CC BY 2.0 FR; some sentences CC0). Sentences are linked to dictionary entries with Tatoeba\'s JMdict word indices.'**
  String get aboutTatoeba;

  /// No description provided for @aboutConversionHeader.
  ///
  /// In en, this message translates to:
  /// **'Conversion'**
  String get aboutConversionHeader;

  /// No description provided for @aboutConversion.
  ///
  /// In en, this message translates to:
  /// **'JMdict and KANJIDIC2 were converted to JSON by the jmdict-simplified project (https://github.com/scriptin/jmdict-simplified).'**
  String get aboutConversion;

  /// No description provided for @aboutLicenceHeader.
  ///
  /// In en, this message translates to:
  /// **'Licence of this data'**
  String get aboutLicenceHeader;

  /// No description provided for @aboutLicence.
  ///
  /// In en, this message translates to:
  /// **'The dictionary database bundled in this app is a derivative of the above works and is shared under CC BY-SA terms (the German and Russian translations: see JMdict above).'**
  String get aboutLicence;

  /// No description provided for @aboutIconsHeader.
  ///
  /// In en, this message translates to:
  /// **'App icons'**
  String get aboutIconsHeader;

  /// No description provided for @aboutIcons.
  ///
  /// In en, this message translates to:
  /// **'The app icons are the author\'s own work.'**
  String get aboutIcons;

  /// No description provided for @aboutFontsHeader.
  ///
  /// In en, this message translates to:
  /// **'Fonts'**
  String get aboutFontsHeader;

  /// No description provided for @aboutFonts.
  ///
  /// In en, this message translates to:
  /// **'Manrope and Noto Sans JP, both licensed under the SIL Open Font License 1.1. The full texts are under Open-source licences.'**
  String get aboutFonts;

  /// No description provided for @aboutSoftwareHeader.
  ///
  /// In en, this message translates to:
  /// **'Software'**
  String get aboutSoftwareHeader;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get licences;

  /// No description provided for @noSpace.
  ///
  /// In en, this message translates to:
  /// **'Not enough free space'**
  String get noSpace;

  /// No description provided for @installFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not install the dictionary'**
  String get installFailed;

  /// No description provided for @noSpaceHint.
  ///
  /// In en, this message translates to:
  /// **'The dictionary needs about 250 MB. Free some space, then try again.'**
  String get noSpaceHint;

  /// No description provided for @installFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Try again. If it keeps failing, reinstall the app. Details are in jibiki.log.\n\n{error}'**
  String installFailedHint(String error);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @preparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing dictionary…'**
  String get preparing;

  /// No description provided for @preparingPercent.
  ///
  /// In en, this message translates to:
  /// **'Preparing dictionary… {percent}%'**
  String preparingPercent(String percent);

  /// No description provided for @preparingHint.
  ///
  /// In en, this message translates to:
  /// **'Only needed on first launch and after updates.'**
  String get preparingHint;

  /// No description provided for @strokes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} stroke} other{{n} strokes}}'**
  String strokes(int n);

  /// No description provided for @kanjiCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} kanji} other{{n} kanji}}'**
  String kanjiCount(int n);

  /// No description provided for @kanjiCountFirst.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} kanji} other{{n} kanji}} (first {shown})'**
  String kanjiCountFirst(int n, int shown);

  /// No description provided for @copiedFavorites.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Nothing to copy} one{Copied {n} favorite} other{Copied {n} favorites}}'**
  String copiedFavorites(int n);

  /// No description provided for @showAllExamples.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Show {n} example} other{Show all {n} examples}}'**
  String showAllExamples(int n);

  /// No description provided for @deinfTeForm.
  ///
  /// In en, this message translates to:
  /// **'te-form'**
  String get deinfTeForm;

  /// No description provided for @deinfPast.
  ///
  /// In en, this message translates to:
  /// **'past'**
  String get deinfPast;

  /// No description provided for @deinfVolitional.
  ///
  /// In en, this message translates to:
  /// **'volitional'**
  String get deinfVolitional;

  /// No description provided for @deinfImperative.
  ///
  /// In en, this message translates to:
  /// **'imperative'**
  String get deinfImperative;

  /// No description provided for @deinfConditionalBa.
  ///
  /// In en, this message translates to:
  /// **'conditional (ば)'**
  String get deinfConditionalBa;

  /// No description provided for @deinfPotential.
  ///
  /// In en, this message translates to:
  /// **'potential'**
  String get deinfPotential;

  /// No description provided for @deinfPassive.
  ///
  /// In en, this message translates to:
  /// **'passive'**
  String get deinfPassive;

  /// No description provided for @deinfCausative.
  ///
  /// In en, this message translates to:
  /// **'causative'**
  String get deinfCausative;

  /// No description provided for @deinfCausativePassive.
  ///
  /// In en, this message translates to:
  /// **'causative-passive'**
  String get deinfCausativePassive;

  /// No description provided for @deinfPassivePotential.
  ///
  /// In en, this message translates to:
  /// **'passive/potential'**
  String get deinfPassivePotential;

  /// No description provided for @deinfPotentialColloquial.
  ///
  /// In en, this message translates to:
  /// **'potential (colloquial)'**
  String get deinfPotentialColloquial;

  /// No description provided for @deinfNegativeClassical.
  ///
  /// In en, this message translates to:
  /// **'negative (classical)'**
  String get deinfNegativeClassical;

  /// No description provided for @deinfNounSuru.
  ///
  /// In en, this message translates to:
  /// **'noun + する'**
  String get deinfNounSuru;

  /// No description provided for @deinfNegative.
  ///
  /// In en, this message translates to:
  /// **'negative'**
  String get deinfNegative;

  /// No description provided for @deinfAdverbial.
  ///
  /// In en, this message translates to:
  /// **'adverbial'**
  String get deinfAdverbial;

  /// No description provided for @deinfConditionalTara.
  ///
  /// In en, this message translates to:
  /// **'conditional (たら)'**
  String get deinfConditionalTara;

  /// No description provided for @deinfNounForm.
  ///
  /// In en, this message translates to:
  /// **'noun form'**
  String get deinfNounForm;

  /// No description provided for @deinfWantTo.
  ///
  /// In en, this message translates to:
  /// **'want to'**
  String get deinfWantTo;

  /// No description provided for @deinfWithoutDoing.
  ///
  /// In en, this message translates to:
  /// **'without doing'**
  String get deinfWithoutDoing;

  /// No description provided for @deinfNegativeArchaic.
  ///
  /// In en, this message translates to:
  /// **'negative (archaic)'**
  String get deinfNegativeArchaic;

  /// No description provided for @deinfTari.
  ///
  /// In en, this message translates to:
  /// **'tari'**
  String get deinfTari;

  /// No description provided for @deinfConditionalNara.
  ///
  /// In en, this message translates to:
  /// **'conditional (なら)'**
  String get deinfConditionalNara;

  /// No description provided for @deinfPolitePastNegative.
  ///
  /// In en, this message translates to:
  /// **'polite past negative'**
  String get deinfPolitePastNegative;

  /// No description provided for @deinfPolitePast.
  ///
  /// In en, this message translates to:
  /// **'polite past'**
  String get deinfPolitePast;

  /// No description provided for @deinfPoliteNegative.
  ///
  /// In en, this message translates to:
  /// **'polite negative'**
  String get deinfPoliteNegative;

  /// No description provided for @deinfPoliteVolitional.
  ///
  /// In en, this message translates to:
  /// **'polite volitional'**
  String get deinfPoliteVolitional;

  /// No description provided for @deinfPoliteTeForm.
  ///
  /// In en, this message translates to:
  /// **'polite te-form'**
  String get deinfPoliteTeForm;

  /// No description provided for @deinfPolite.
  ///
  /// In en, this message translates to:
  /// **'polite'**
  String get deinfPolite;

  /// No description provided for @deinfWhileDoing.
  ///
  /// In en, this message translates to:
  /// **'while doing'**
  String get deinfWhileDoing;

  /// No description provided for @deinfProgressive.
  ///
  /// In en, this message translates to:
  /// **'progressive'**
  String get deinfProgressive;

  /// No description provided for @deinfProgressiveContracted.
  ///
  /// In en, this message translates to:
  /// **'progressive (contracted)'**
  String get deinfProgressiveContracted;

  /// No description provided for @deinfPreparation.
  ///
  /// In en, this message translates to:
  /// **'preparation'**
  String get deinfPreparation;

  /// No description provided for @deinfCompletion.
  ///
  /// In en, this message translates to:
  /// **'completion'**
  String get deinfCompletion;

  /// No description provided for @deinfPreparationContracted.
  ///
  /// In en, this message translates to:
  /// **'preparation (contracted)'**
  String get deinfPreparationContracted;

  /// No description provided for @deinfCompletionContracted.
  ///
  /// In en, this message translates to:
  /// **'completion (contracted)'**
  String get deinfCompletionContracted;

  /// No description provided for @deinfStem.
  ///
  /// In en, this message translates to:
  /// **'stem'**
  String get deinfStem;

  /// No description provided for @posN.
  ///
  /// In en, this message translates to:
  /// **'noun'**
  String get posN;

  /// No description provided for @posNAdv.
  ///
  /// In en, this message translates to:
  /// **'adverbial noun'**
  String get posNAdv;

  /// No description provided for @posNTime.
  ///
  /// In en, this message translates to:
  /// **'temporal noun'**
  String get posNTime;

  /// No description provided for @posNPref.
  ///
  /// In en, this message translates to:
  /// **'noun used as a prefix'**
  String get posNPref;

  /// No description provided for @posNSuf.
  ///
  /// In en, this message translates to:
  /// **'noun used as a suffix'**
  String get posNSuf;

  /// No description provided for @posNProper.
  ///
  /// In en, this message translates to:
  /// **'proper noun'**
  String get posNProper;

  /// No description provided for @posPronoun.
  ///
  /// In en, this message translates to:
  /// **'pronoun'**
  String get posPronoun;

  /// No description provided for @posAdjI.
  ///
  /// In en, this message translates to:
  /// **'i-adjective'**
  String get posAdjI;

  /// No description provided for @posAdjIx.
  ///
  /// In en, this message translates to:
  /// **'i-adjective (いい/よい)'**
  String get posAdjIx;

  /// No description provided for @posAdjNa.
  ///
  /// In en, this message translates to:
  /// **'na-adjective'**
  String get posAdjNa;

  /// No description provided for @posAdjNo.
  ///
  /// In en, this message translates to:
  /// **'noun taking の'**
  String get posAdjNo;

  /// No description provided for @posAdjPn.
  ///
  /// In en, this message translates to:
  /// **'pre-noun adjectival'**
  String get posAdjPn;

  /// No description provided for @posAdjT.
  ///
  /// In en, this message translates to:
  /// **'taru-adjective'**
  String get posAdjT;

  /// No description provided for @posAdjF.
  ///
  /// In en, this message translates to:
  /// **'noun or verb used attributively'**
  String get posAdjF;

  /// No description provided for @posAdv.
  ///
  /// In en, this message translates to:
  /// **'adverb'**
  String get posAdv;

  /// No description provided for @posAdvTo.
  ///
  /// In en, this message translates to:
  /// **'adverb taking と'**
  String get posAdvTo;

  /// No description provided for @posAux.
  ///
  /// In en, this message translates to:
  /// **'auxiliary'**
  String get posAux;

  /// No description provided for @posAuxV.
  ///
  /// In en, this message translates to:
  /// **'auxiliary verb'**
  String get posAuxV;

  /// No description provided for @posAuxAdj.
  ///
  /// In en, this message translates to:
  /// **'auxiliary adjective'**
  String get posAuxAdj;

  /// No description provided for @posConj.
  ///
  /// In en, this message translates to:
  /// **'conjunction'**
  String get posConj;

  /// No description provided for @posCopula.
  ///
  /// In en, this message translates to:
  /// **'copula'**
  String get posCopula;

  /// No description provided for @posCounter.
  ///
  /// In en, this message translates to:
  /// **'counter'**
  String get posCounter;

  /// No description provided for @posExp.
  ///
  /// In en, this message translates to:
  /// **'expression'**
  String get posExp;

  /// No description provided for @posInt.
  ///
  /// In en, this message translates to:
  /// **'interjection'**
  String get posInt;

  /// No description provided for @posNum.
  ///
  /// In en, this message translates to:
  /// **'numeral'**
  String get posNum;

  /// No description provided for @posPref.
  ///
  /// In en, this message translates to:
  /// **'prefix'**
  String get posPref;

  /// No description provided for @posSuf.
  ///
  /// In en, this message translates to:
  /// **'suffix'**
  String get posSuf;

  /// No description provided for @posPrt.
  ///
  /// In en, this message translates to:
  /// **'particle'**
  String get posPrt;

  /// No description provided for @posUnc.
  ///
  /// In en, this message translates to:
  /// **'unclassified'**
  String get posUnc;

  /// No description provided for @posV1.
  ///
  /// In en, this message translates to:
  /// **'ichidan verb'**
  String get posV1;

  /// No description provided for @posV1S.
  ///
  /// In en, this message translates to:
  /// **'ichidan verb (くれる type)'**
  String get posV1S;

  /// No description provided for @posV5Aru.
  ///
  /// In en, this message translates to:
  /// **'godan verb (ある type)'**
  String get posV5Aru;

  /// No description provided for @posV5B.
  ///
  /// In en, this message translates to:
  /// **'godan verb in ぶ'**
  String get posV5B;

  /// No description provided for @posV5G.
  ///
  /// In en, this message translates to:
  /// **'godan verb in ぐ'**
  String get posV5G;

  /// No description provided for @posV5K.
  ///
  /// In en, this message translates to:
  /// **'godan verb in く'**
  String get posV5K;

  /// No description provided for @posV5KS.
  ///
  /// In en, this message translates to:
  /// **'godan verb (行く type)'**
  String get posV5KS;

  /// No description provided for @posV5M.
  ///
  /// In en, this message translates to:
  /// **'godan verb in む'**
  String get posV5M;

  /// No description provided for @posV5N.
  ///
  /// In en, this message translates to:
  /// **'godan verb in ぬ'**
  String get posV5N;

  /// No description provided for @posV5R.
  ///
  /// In en, this message translates to:
  /// **'godan verb in る'**
  String get posV5R;

  /// No description provided for @posV5RI.
  ///
  /// In en, this message translates to:
  /// **'godan verb in る (irregular)'**
  String get posV5RI;

  /// No description provided for @posV5S.
  ///
  /// In en, this message translates to:
  /// **'godan verb in す'**
  String get posV5S;

  /// No description provided for @posV5T.
  ///
  /// In en, this message translates to:
  /// **'godan verb in つ'**
  String get posV5T;

  /// No description provided for @posV5U.
  ///
  /// In en, this message translates to:
  /// **'godan verb in う'**
  String get posV5U;

  /// No description provided for @posV5US.
  ///
  /// In en, this message translates to:
  /// **'godan verb in う (special)'**
  String get posV5US;

  /// No description provided for @posVk.
  ///
  /// In en, this message translates to:
  /// **'irregular verb 来る'**
  String get posVk;

  /// No description provided for @posVs.
  ///
  /// In en, this message translates to:
  /// **'takes する'**
  String get posVs;

  /// No description provided for @posVsI.
  ///
  /// In en, this message translates to:
  /// **'する verb'**
  String get posVsI;

  /// No description provided for @posVsS.
  ///
  /// In en, this message translates to:
  /// **'する verb (special)'**
  String get posVsS;

  /// No description provided for @posVsC.
  ///
  /// In en, this message translates to:
  /// **'す verb, precursor of する'**
  String get posVsC;

  /// No description provided for @posVz.
  ///
  /// In en, this message translates to:
  /// **'ずる verb'**
  String get posVz;

  /// No description provided for @posVi.
  ///
  /// In en, this message translates to:
  /// **'intransitive verb'**
  String get posVi;

  /// No description provided for @posVt.
  ///
  /// In en, this message translates to:
  /// **'transitive verb'**
  String get posVt;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
