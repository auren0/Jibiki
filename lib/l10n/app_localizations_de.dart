// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get readText => 'Text lesen';

  @override
  String get searchByComponents => 'Suche nach Bestandteilen';

  @override
  String get favorites => 'Favoriten';

  @override
  String get settings => 'Einstellungen';

  @override
  String get searching => 'Suche läuft…';

  @override
  String get noResults => 'Keine Ergebnisse';

  @override
  String get noResultsHint => 'Versuche Kana, Rōmaji oder ein englisches Wort';

  @override
  String get noResultsLevelHint =>
      'Wähle eine andere Stufe oder setze den Filter zurück';

  @override
  String get searchIdleTitle => 'Im Wörterbuch suchen';

  @override
  String get searchHint => 'Kana, Kanji oder Englisch';

  @override
  String get recent => 'Zuletzt angesehen';

  @override
  String get clearHistory => 'Verlauf löschen';

  @override
  String get clear => 'Leeren';

  @override
  String get handwriting => 'Handschrift';

  @override
  String get closeHandwriting => 'Handschrift schließen';

  @override
  String get common => 'häufig';

  @override
  String copied(String text) {
    return 'Kopiert: $text';
  }

  @override
  String get word => 'Wort';

  @override
  String get entryNotFound => 'Eintrag nicht gefunden';

  @override
  String get writtenForms => 'Schreibweisen';

  @override
  String get readings => 'Lesungen';

  @override
  String get meanings => 'Bedeutungen';

  @override
  String get examples => 'Beispiele';

  @override
  String get kanji => 'Kanji';

  @override
  String get copyWord => 'Wort kopieren';

  @override
  String get copyReading => 'Lesung kopieren';

  @override
  String get copyMeaning => 'Bedeutung kopieren';

  @override
  String kanjiNamed(String kanji) {
    return 'Kanji $kanji';
  }

  @override
  String grade(String grade) {
    return '$grade. Klasse';
  }

  @override
  String get secondarySchool => 'Weiterführende Schule';

  @override
  String get jinmeiyo => 'Jinmeiyō (Namen)';

  @override
  String kangxiRadical(String radical, String number) {
    return '$radical  (Kangxi-Radikal $number)';
  }

  @override
  String get copyKanji => 'Kanji kopieren';

  @override
  String get copyMeanings => 'Bedeutungen kopieren';

  @override
  String get copyReadings => 'Lesungen kopieren';

  @override
  String get kanjiNotFound => 'Kanji nicht gefunden';

  @override
  String get onReading => 'On';

  @override
  String get kunReading => 'Kun';

  @override
  String get radical => 'Radikal';

  @override
  String get strokeOrder => 'Strichreihenfolge';

  @override
  String wordsWith(String kanji) {
    return 'Wörter mit $kanji';
  }

  @override
  String get commonFirst => 'Häufige zuerst';

  @override
  String get noneFound => 'Nichts gefunden';

  @override
  String frequencyRank(String rank) {
    return 'Häufigkeitsrang $rank';
  }

  @override
  String get noStrokeData => 'Keine Strichdaten';

  @override
  String get previousStroke => 'Vorheriger Strich';

  @override
  String get nextStroke => 'Nächster Strich';

  @override
  String get play => 'Abspielen';

  @override
  String get pause => 'Pause';

  @override
  String get replay => 'Erneut abspielen';

  @override
  String get speed => 'Tempo';

  @override
  String get loadingComponents => 'Bestandteile werden geladen…';

  @override
  String get tapComponents => 'Tippe Bestandteile an, um Kanji zu finden';

  @override
  String get strokesAny => 'beliebig';

  @override
  String strokesFilter(String value) {
    return 'Striche: $value';
  }

  @override
  String get pickComponents => 'Bestandteile wählen';

  @override
  String get pickComponentsHint => 'Wähle die Formen, die im Kanji vorkommen';

  @override
  String get noKanjiMatch => 'Kein passendes Kanji';

  @override
  String get copyAllText => 'Alles als Text kopieren';

  @override
  String get words => 'Wörter';

  @override
  String get remove => 'Entfernen';

  @override
  String get noFavoriteWords => 'Keine Lieblingswörter';

  @override
  String get favoriteWordHint =>
      'Tippe bei einem Wort auf den Stern, um es zu speichern';

  @override
  String get noFavoriteKanji => 'Keine Lieblings-Kanji';

  @override
  String get favoriteKanjiHint =>
      'Tippe bei einem Kanji auf den Stern, um es zu speichern';

  @override
  String get clipboardEmpty => 'Die Zwischenablage ist leer';

  @override
  String get pasteOrType => 'Japanischen Text einfügen oder eingeben';

  @override
  String get paste => 'Einfügen';

  @override
  String get readAction => 'Lesen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get noMatch => 'Kein Treffer';

  @override
  String get copy => 'Kopieren';

  @override
  String copyWordValue(String value) {
    return 'Wort kopieren: $value';
  }

  @override
  String copyReadingValue(String value) {
    return 'Lesung kopieren: $value';
  }

  @override
  String get fullEntry => 'Ganzer Eintrag';

  @override
  String get close => 'Schließen';

  @override
  String get textTitle => 'Text';

  @override
  String get undoStroke => 'Strich rückgängig';

  @override
  String get clearDrawing => 'Zeichnung löschen';

  @override
  String get handwritingMissing =>
      'Handschriftdaten fehlen. Baue das Wörterbuch neu.';

  @override
  String get drawHint =>
      'Zeichne ein Zeichen; nach jedem Strich erscheinen Vorschläge';

  @override
  String get handwritingCanvas => 'Zeichenfläche';

  @override
  String get filterAll => 'Alle';

  @override
  String get allLevels => 'Alle Stufen';

  @override
  String get addFavorite => 'Zu Favoriten hinzufügen';

  @override
  String get removeFavorite => 'Aus Favoriten entfernen';

  @override
  String get noExamples => 'Für dieses Wort gibt es noch keine Beispielsätze.';

  @override
  String get showFewer => 'Weniger anzeigen';

  @override
  String get copySentenceHint => 'Satz kopieren (lang drücken: Übersetzung)';

  @override
  String get theme => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeSystemHint => 'Folgt dem Gerät, sofort';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeLightHint => 'Helle Flächen';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeDarkHint => 'Dunkelgraue Flächen';

  @override
  String get themeOled => 'OLED';

  @override
  String get themeOledHint => 'Reines Schwarz, spart Akku bei OLED-Displays';

  @override
  String get interfaceLanguage => 'Sprache der Oberfläche';

  @override
  String get interfaceLanguageNote =>
      'Menüs, Schaltflächen und Meldungen. Die Sprache der Bedeutungen stellst du unten getrennt ein.';

  @override
  String get meaningLanguage => 'Sprache der Bedeutungen';

  @override
  String get meaningLanguageNote =>
      'Jede gewählte Sprache bekommt eine eigene Zeile (English, Deutsch, Русский). Fehlt sie bei einem Wort, wird Englisch gezeigt. Kanji-Bedeutungen sind immer englisch (KANJIDIC2 hat kein Russisch).';

  @override
  String get glossEnHint => 'Englische Bedeutungen';

  @override
  String get glossDeHint => 'Deutsche Bedeutungen';

  @override
  String get glossRuHint => 'Russische Bedeutungen';

  @override
  String get showReadings => 'Lesungen in Beispielen anzeigen';

  @override
  String get showReadingsHint => 'Kana-Zeile unter jedem Beispielsatz';

  @override
  String get dataHeader => 'Daten';

  @override
  String get reinstallData => 'Wörterbuchdaten neu installieren';

  @override
  String get reinstallDataHint =>
      'Kopiert das Wörterbuch erneut. Verlauf und Favoriten bleiben erhalten.';

  @override
  String get reinstallQuestion => 'Wörterbuchdaten neu installieren?';

  @override
  String get reinstallBody =>
      'Das dauert einen Moment. Verlauf und Favoriten bleiben erhalten.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get reinstall => 'Neu installieren';

  @override
  String get about => 'Über die App';

  @override
  String get aboutTile => 'Über die App und Datenlizenzen';

  @override
  String get aboutHeadline => 'Jibiki – Japanisch-Wörterbuch für offline';

  @override
  String aboutVersion(String app, String build, String data) {
    return 'Version $app (Build $build)\nWörterbuchdaten $data';
  }

  @override
  String get aboutVersionLoading => 'Version …\n';

  @override
  String get aboutJmdict =>
      'Japanische und englische Wörterbuchdaten aus dem JMdict-Projekt, © Electronic Dictionary Research and Development Group (EDRDG), verwendet unter der EDRDG-Lizenz (CC BY-SA 4.0). Die deutschen und russischen Übersetzungen in JMdict unterliegen dem gesonderten Urheberrecht ihrer Verfasser. https://www.edrdg.org/wiki/index.php/JMdict-EDICT_Dictionary_Project https://www.edrdg.org/edrdg/licence.html';

  @override
  String get aboutKanjidic =>
      'Kanji-Daten aus KANJIDIC2, © EDRDG, verwendet unter der EDRDG-Lizenz (CC BY-SA 4.0). https://www.edrdg.org/wiki/index.php/KANJIDIC_Project';

  @override
  String get aboutRadk =>
      'Zerlegung der Kanji in Bestandteile (Radikale) aus RADKFILE und KRADFILE, © EDRDG, verwendet unter der EDRDG-Lizenz (CC BY-SA 4.0). https://www.edrdg.org/krad/kradinf.html';

  @override
  String get aboutKanjivg =>
      'Strichdaten von KanjiVG, © Ulrich Apel, lizenziert unter CC BY-SA 3.0. https://kanjivg.tagaini.net';

  @override
  String get aboutJlptHeader => 'JLPT-Stufen';

  @override
  String get aboutJlpt =>
      'Die Stufen N5–N1 sind inoffizielle Listen aus der Community: Seit 2010 veröffentlicht der JLPT keine offiziellen Vokabel- oder Kanji-Listen, eine Stufe ist also eine Schätzung. Listen von Jonathan Waller, https://www.tanos.co.uk/jlpt, lizenziert unter Creative Commons Namensnennung (CC BY); den JMdict-Einträgen über Schreibweise und Lesung zugeordnet. Das JLPT-Feld von KANJIDIC2 nutzt die alte vierstufige Skala und wird nicht verwendet.';

  @override
  String get aboutTatoeba =>
      'Beispielsätze, ihre Übersetzungen und japanischen Lesungen stammen aus dem Tatoeba-Projekt (https://tatoeba.org), beigetragen von der Tatoeba-Community und lizenziert unter Creative Commons Namensnennung 2.0 Frankreich (CC BY 2.0 FR; einige Sätze CC0). Die Sätze sind über Tatoebas JMdict-Wortindizes mit den Wörterbucheinträgen verknüpft.';

  @override
  String get aboutConversionHeader => 'Konvertierung';

  @override
  String get aboutConversion =>
      'JMdict und KANJIDIC2 wurden vom Projekt jmdict-simplified nach JSON konvertiert (https://github.com/scriptin/jmdict-simplified).';

  @override
  String get aboutLicenceHeader => 'Lizenz dieser Daten';

  @override
  String get aboutLicence =>
      'Die in dieser App enthaltene Wörterbuchdatenbank ist eine Bearbeitung der oben genannten Werke und wird unter CC-BY-SA-Bedingungen weitergegeben (zu den deutschen und russischen Übersetzungen siehe JMdict oben).';

  @override
  String get aboutIconsHeader => 'App-Icons';

  @override
  String get aboutIcons => 'Die App-Icons sind ein eigenes Werk des Autors.';

  @override
  String get aboutFontsHeader => 'Schriftarten';

  @override
  String get aboutFonts =>
      'Manrope und Noto Sans JP, beide unter der SIL Open Font License 1.1. Die vollständigen Texte stehen unter „Open-Source-Lizenzen“.';

  @override
  String get aboutSoftwareHeader => 'Software';

  @override
  String get licences => 'Open-Source-Lizenzen';

  @override
  String get noSpace => 'Nicht genug freier Speicher';

  @override
  String get installFailed => 'Das Wörterbuch konnte nicht installiert werden';

  @override
  String get noSpaceHint =>
      'Das Wörterbuch braucht etwa 250 MB. Gib Speicher frei und versuche es erneut.';

  @override
  String installFailedHint(String error) {
    return 'Versuche es erneut. Wenn es weiter fehlschlägt, installiere die App neu. Details stehen in jibiki.log.\n\n$error';
  }

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get preparing => 'Wörterbuch wird vorbereitet…';

  @override
  String preparingPercent(String percent) {
    return 'Wörterbuch wird vorbereitet… $percent %';
  }

  @override
  String get preparingHint => 'Nur beim ersten Start und nach Updates nötig.';

  @override
  String strokes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Striche',
      one: '$n Strich',
    );
    return '$_temp0';
  }

  @override
  String kanjiCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Kanji',
      one: '$n Kanji',
    );
    return '$_temp0';
  }

  @override
  String kanjiCountFirst(int n, int shown) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Kanji',
      one: '$n Kanji',
    );
    return '$_temp0 (die ersten $shown)';
  }

  @override
  String copiedFavorites(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Favoriten kopiert',
      one: '$n Favorit kopiert',
      zero: 'Nichts zu kopieren',
    );
    return '$_temp0';
  }

  @override
  String showAllExamples(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Alle $n Beispiele anzeigen',
      one: '$n Beispiel anzeigen',
    );
    return '$_temp0';
  }

  @override
  String get deinfTeForm => 'te-Form';

  @override
  String get deinfPast => 'Vergangenheit';

  @override
  String get deinfVolitional => 'Volitional';

  @override
  String get deinfImperative => 'Imperativ';

  @override
  String get deinfConditionalBa => 'Konditional (ば)';

  @override
  String get deinfPotential => 'Potential';

  @override
  String get deinfPassive => 'Passiv';

  @override
  String get deinfCausative => 'Kausativ';

  @override
  String get deinfCausativePassive => 'Kausativ-Passiv';

  @override
  String get deinfPassivePotential => 'Passiv/Potential';

  @override
  String get deinfPotentialColloquial => 'Potential (umgangssprachlich)';

  @override
  String get deinfNegativeClassical => 'Verneinung (klassisch)';

  @override
  String get deinfNounSuru => 'Nomen + する';

  @override
  String get deinfNegative => 'Verneinung';

  @override
  String get deinfAdverbial => 'Adverbialform';

  @override
  String get deinfConditionalTara => 'Konditional (たら)';

  @override
  String get deinfNounForm => 'Nominalform';

  @override
  String get deinfWantTo => 'Wunschform';

  @override
  String get deinfWithoutDoing => 'ohne zu tun';

  @override
  String get deinfNegativeArchaic => 'Verneinung (veraltet)';

  @override
  String get deinfTari => 'tari-Form';

  @override
  String get deinfConditionalNara => 'Konditional (なら)';

  @override
  String get deinfPolitePastNegative => 'höflich, Vergangenheit, verneint';

  @override
  String get deinfPolitePast => 'höflich, Vergangenheit';

  @override
  String get deinfPoliteNegative => 'höflich, verneint';

  @override
  String get deinfPoliteVolitional => 'höflicher Volitional';

  @override
  String get deinfPoliteTeForm => 'höfliche te-Form';

  @override
  String get deinfPolite => 'höflich';

  @override
  String get deinfWhileDoing => 'während';

  @override
  String get deinfProgressive => 'Verlaufsform';

  @override
  String get deinfProgressiveContracted => 'Verlaufsform (verkürzt)';

  @override
  String get deinfPreparation => 'Vorbereitung';

  @override
  String get deinfCompletion => 'Abschluss';

  @override
  String get deinfPreparationContracted => 'Vorbereitung (verkürzt)';

  @override
  String get deinfCompletionContracted => 'Abschluss (verkürzt)';

  @override
  String get deinfStem => 'Stamm';

  @override
  String get posN => 'Nomen';

  @override
  String get posNAdv => 'adverbiales Nomen';

  @override
  String get posNTime => 'Zeitnomen';

  @override
  String get posNPref => 'Nomen als Präfix';

  @override
  String get posNSuf => 'Nomen als Suffix';

  @override
  String get posNProper => 'Eigenname';

  @override
  String get posPronoun => 'Pronomen';

  @override
  String get posAdjI => 'i-Adjektiv';

  @override
  String get posAdjIx => 'i-Adjektiv (いい/よい)';

  @override
  String get posAdjNa => 'na-Adjektiv';

  @override
  String get posAdjNo => 'Nomen mit の';

  @override
  String get posAdjPn => 'pränominales Attribut';

  @override
  String get posAdjT => 'taru-Adjektiv';

  @override
  String get posAdjF => 'attributiv gebraucht';

  @override
  String get posAdv => 'Adverb';

  @override
  String get posAdvTo => 'Adverb mit と';

  @override
  String get posAux => 'Hilfswort';

  @override
  String get posAuxV => 'Hilfsverb';

  @override
  String get posAuxAdj => 'Hilfsadjektiv';

  @override
  String get posConj => 'Konjunktion';

  @override
  String get posCopula => 'Kopula';

  @override
  String get posCounter => 'Zählwort';

  @override
  String get posExp => 'Ausdruck';

  @override
  String get posInt => 'Interjektion';

  @override
  String get posNum => 'Zahlwort';

  @override
  String get posPref => 'Präfix';

  @override
  String get posSuf => 'Suffix';

  @override
  String get posPrt => 'Partikel';

  @override
  String get posUnc => 'nicht eingeordnet';

  @override
  String get posV1 => 'Ichidan-Verb';

  @override
  String get posV1S => 'Ichidan-Verb (Typ くれる)';

  @override
  String get posV5Aru => 'Godan-Verb (Typ ある)';

  @override
  String get posV5B => 'Godan-Verb auf ぶ';

  @override
  String get posV5G => 'Godan-Verb auf ぐ';

  @override
  String get posV5K => 'Godan-Verb auf く';

  @override
  String get posV5KS => 'Godan-Verb (Typ 行く)';

  @override
  String get posV5M => 'Godan-Verb auf む';

  @override
  String get posV5N => 'Godan-Verb auf ぬ';

  @override
  String get posV5R => 'Godan-Verb auf る';

  @override
  String get posV5RI => 'Godan-Verb auf る (unregelmäßig)';

  @override
  String get posV5S => 'Godan-Verb auf す';

  @override
  String get posV5T => 'Godan-Verb auf つ';

  @override
  String get posV5U => 'Godan-Verb auf う';

  @override
  String get posV5US => 'Godan-Verb auf う (Sonderfall)';

  @override
  String get posVk => 'unregelmäßiges Verb 来る';

  @override
  String get posVs => 'bildet Verb mit する';

  @override
  String get posVsI => 'する-Verb';

  @override
  String get posVsS => 'する-Verb (Sonderfall)';

  @override
  String get posVsC => 'す-Verb, Vorläufer von する';

  @override
  String get posVz => 'ずる-Verb';

  @override
  String get posVi => 'intransitives Verb';

  @override
  String get posVt => 'transitives Verb';
}
