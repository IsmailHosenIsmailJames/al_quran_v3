// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String tafsirAppBarTitle(
    String nameSimple,
    String nameArabic,
    String ayahKey,
  ) {
    return '$nameSimple ( $nameArabic ) - $ayahKey';
  }

  @override
  String tafsirNotAvailable(String ayahKey) {
    return 'Für $ayahKey ist kein Tafsir verfügbar';
  }

  @override
  String tafsirFoundAt(String anotherAyahLinkKey) {
    return 'Tafsir befindet sich bei: $anotherAyahLinkKey';
  }

  @override
  String tafsirJumpTo(String anotherAyahLinkKey) {
    return 'Springe zu $anotherAyahLinkKey';
  }

  @override
  String get hizb => 'Hizb';

  @override
  String get juz => 'Juz';

  @override
  String get page => 'Seite';

  @override
  String get ruku => 'Ruku';

  @override
  String get languageSettings => 'Spracheinstellungen';

  @override
  String surahAyah(String surahName, String ayahKey) {
    return '$surahName $ayahKey';
  }

  @override
  String ayahsCount(String count) {
    return '$count Verse';
  }

  @override
  String get saveAndDownload => 'Speichern & Herunterladen';

  @override
  String get appSetup => 'App Setup';

  @override
  String get appLanguage => 'App-Sprache';

  @override
  String get selectAppLanguage => 'App-Sprache auswählen...';

  @override
  String get pleaseSelectOne => 'Bitte wähle eine Option';

  @override
  String get quranTranslationLanguage => 'Sprache der Koranübersetzung';

  @override
  String get selectTranslationLanguage => 'Übersetzungssprache auswählen...';

  @override
  String get quranTranslationBook => 'Koran-Übersetzungsbuch';

  @override
  String get selectTranslationBook => 'Übersetzungsbuch auswählen...';

  @override
  String get quranTafsirLanguage => 'Sprache des Tafsir';

  @override
  String get selectTafsirLanguage => 'Tafsir-Sprache auswählen...';

  @override
  String get quranTafsirBook => 'Tafsir-Buch';

  @override
  String get selectTafsirBook => 'Tafsir-Buch auswählen...';

  @override
  String get quranScriptAndStyle => 'Koranschrift & Stil';

  @override
  String get justAMoment => 'Einen Moment bitte...';

  @override
  String processProgress(String processName, String percentage) {
    return '$processName $percentage';
  }

  @override
  String get success => 'Erfolgreich';

  @override
  String get retry => 'Wiederholen';

  @override
  String get unableToDownloadResources =>
      'Ressourcen konnten nicht heruntergeladen werden...\nEtwas ist schiefgelaufen';

  @override
  String get downloadingSegmentedQuranRecitation =>
      'Wort-für-Wort-Koranrezitation wird heruntergeladen';

  @override
  String get processingSegmentedQuranRecitation =>
      'Wort-für-Wort-Koranrezitation wird verarbeitet';

  @override
  String get footnote => 'Fußnote';

  @override
  String get tafsir => 'Tafsir';

  @override
  String get wordByWord => 'Wort für Wort';

  @override
  String get pleaseSelectRequiredOption =>
      'Bitte wähle die erforderliche Option aus';

  @override
  String get rememberHomeTab => 'Start-Tab merken';

  @override
  String get rememberHomeTabSubtitle =>
      'Die App merkt sich den zuletzt geöffneten Tab auf dem Startbildschirm.';

  @override
  String get wakeLock => 'Bildschirm aktiv lassen';

  @override
  String get wakeLockSubtitle =>
      'Verhindert, dass sich der Bildschirm automatisch ausschaltet.';

  @override
  String get settings => 'Einstellungen';

  @override
  String get appTheme => 'App-Design';

  @override
  String get quranStyle => 'Koran-Stil';

  @override
  String get changeTheme => 'Design ändern';

  @override
  String get verseCount => 'Anzahl der Verse: ';

  @override
  String get translation => 'Übersetzung';

  @override
  String get tafsirNotFound => 'Nicht gefunden';

  @override
  String get moreInfo => 'mehr Infos';

  @override
  String get playAudio => 'Audio abspielen';

  @override
  String get preview => 'Vorschau';

  @override
  String get loading => 'Lädt...';

  @override
  String get errorFetchingAddress => 'Fehler beim Abrufen der Adresse';

  @override
  String get addressNotAvailable => 'Adresse nicht verfügbar';

  @override
  String get latitude => 'Breitengrad: ';

  @override
  String get longitude => 'Längengrad: ';

  @override
  String get name => 'Name: ';

  @override
  String get location => 'Standort: ';

  @override
  String get parameters => 'Parameter: ';

  @override
  String get selectCalculationMethod =>
      'Gebetszeit-Berechnungsmethode auswählen';

  @override
  String get shareSelectAyahs => 'Ausgewählte Verse teilen';

  @override
  String get selectionEmpty => 'Keine Verse ausgewählt';

  @override
  String get generatingImagePleaseWait => 'Bild wird erstellt... Bitte warten';

  @override
  String get asImage => 'Als Bild';

  @override
  String get asText => 'Als Text';

  @override
  String get playFromSelectedAyah => 'Ab ausgewähltem Vers abspielen';

  @override
  String get toTafsir => 'Zum Tafsir';

  @override
  String get selectAyah => 'Vers auswählen';

  @override
  String get toAyah => 'Zum Vers';

  @override
  String get searchForASurah => 'Suche eine Sure';

  @override
  String get bugReportTitle => 'Fehlerbericht';

  @override
  String get audioCached => 'Audio zwischengespeichert';

  @override
  String get others => 'Andere';

  @override
  String get quranTranslationAyahOneMustEnabled =>
      'Koran|Übersetzung|Aya, eine Option muss aktiviert sein';

  @override
  String get quranFontSize => 'Schriftgröße des Korans';

  @override
  String get quranLineHeight => 'Zeilenhöhe des Korans';

  @override
  String get translationAndTafsirFontSize =>
      'Schriftgröße für Übersetzung & Tafsir';

  @override
  String get quranAyah => 'Koranvers';

  @override
  String get topToolbar => 'Obere Werkzeugleiste';

  @override
  String get keepOpenWordByWord => 'Wort-für-Wort-Ansicht geöffnet lassen';

  @override
  String get wordByWordHighlight => 'Wort-für-Wort-Hervorhebung';

  @override
  String get quranScriptSettings => 'Einstellungen zur Koranschrift';

  @override
  String surahName(String nameSimple) {
    return '$nameSimple';
  }

  @override
  String get pageNumber => 'Seite: ';

  @override
  String get quranResources => 'Koran-Ressourcen';

  @override
  String alreadySelected(String name) {
    return 'Sprache \'$name\' ist bereits ausgewählt.';
  }

  @override
  String get unableToGetCompassData =>
      'Kompassdaten konnten nicht abgerufen werden';

  @override
  String get deviceDoesNotHaveSensors => 'Gerät hat keine Sensoren!';

  @override
  String get north => 'N';

  @override
  String get east => 'O';

  @override
  String get south => 'S';

  @override
  String get west => 'W';

  @override
  String get address => 'Adresse: ';

  @override
  String get change => 'Ändern';

  @override
  String get calculationMethod => 'Berechnungsmethode: ';

  @override
  String get downloadPrayerTime => 'Gebetszeiten herunterladen';

  @override
  String get calculationMethodsListEmpty =>
      'Die Liste der Berechnungsmethoden ist leer.';

  @override
  String get noCalculationMethodWithLocationData =>
      'Keine Berechnungsmethode mit Standortdaten gefunden.';

  @override
  String get prayerSettings => 'Gebetseinstellungen';

  @override
  String get reminderSettings => 'Erinnerungseinstellungen';

  @override
  String get adjustReminderTime => 'Erinnerungszeit anpassen';

  @override
  String get enforceAlarmSound => 'Alarmton erzwingen';

  @override
  String get enforceAlarmSoundDescription =>
      'Wenn aktiviert, wird der Alarm mit der hier eingestellten Lautstärke abgespielt, auch wenn die Lautstärke deines Telefons niedrig ist. Dies stellt sicher, dass du den Alarm nicht aufgrund geringer Telefonlautstärke verpasst.';

  @override
  String get volume => 'Lautstärke';

  @override
  String get atPrayerTime => 'Zur Gebetszeit';

  @override
  String minBefore(int minutes) {
    return '$minutes Min. vorher';
  }

  @override
  String minAfter(int minutes) {
    return '$minutes Min. nachher';
  }

  @override
  String prayerTimeIsAt(String prayerName, String prayerTime) {
    return '$prayerName ist um $prayerTime';
  }

  @override
  String itsTimeOf(String prayerName) {
    return 'Es ist Zeit für $prayerName';
  }

  @override
  String get stopTheAdhan => 'Adhan stoppen';

  @override
  String dateFoundEmpty(String date) {
    return '$date leer gefunden';
  }

  @override
  String get today => 'Heute';

  @override
  String get left => 'Verbleibend';

  @override
  String reminderAdded(String prayerName) {
    return 'Erinnerung für $prayerName hinzugefügt';
  }

  @override
  String get allowNotificationPermission =>
      'Bitte erlaube Benachrichtigungen, um diese Funktion zu nutzen';

  @override
  String reminderRemoved(String prayerName) {
    return 'Erinnerung für $prayerName entfernt';
  }

  @override
  String get getPrayerTimesAndQibla => 'Gebetszeiten und Qibla abrufen';

  @override
  String get getPrayerTimesAndQiblaDescription =>
      'Berechne Gebetszeiten und Qibla für jeden beliebigen Ort.';

  @override
  String get getFromGPS => 'Von GPS abrufen';

  @override
  String get or => 'Oder';

  @override
  String get selectYourCity => 'Wähle deine Stadt';

  @override
  String get noteAboutGPS =>
      'Hinweis: Wenn du kein GPS verwenden möchtest oder dich nicht sicher fühlst, kannst du deine Stadt auswählen.';

  @override
  String get downloadingLocationResources =>
      'Standort-Ressourcen werden heruntergeladen...';

  @override
  String get somethingWentWrong => 'Etwas ist schiefgelaufen';

  @override
  String get selectYourCountry => 'Wähle dein Land';

  @override
  String get searchForACountry => 'Suche ein Land';

  @override
  String get selectYourAdministrator => 'Wähle dein Bundesland';

  @override
  String get searchForAnAdministrator => 'Suche ein Bundesland';

  @override
  String get searchForACity => 'Suche eine Stadt';

  @override
  String get pleaseEnableLocationService =>
      'Bitte aktiviere die Standortermittlung';

  @override
  String get donateUs => 'Spende für uns';

  @override
  String get underDevelopment => 'In Entwicklung';

  @override
  String get versionLoading => 'Lädt...';

  @override
  String get alQuran => 'Al-Quran';

  @override
  String get mainMenu => 'Hauptmenü';

  @override
  String get notes => 'Notizen';

  @override
  String get pinned => 'Gepinnt';

  @override
  String get jumpToAyah => 'Springe zu Vers';

  @override
  String get shareMultipleAyah => 'Mehrere Verse teilen';

  @override
  String get shareThisApp => 'Diese App teilen';

  @override
  String get giveRating => 'Bewertung abgeben';

  @override
  String get bugReport => 'Fehler melden';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get aboutTheApp => 'Über die App';

  @override
  String get resetTheApp => 'App zurücksetzen';

  @override
  String get resetAppWarningTitle => 'App-Daten zurücksetzen';

  @override
  String get resetAppWarningMessage =>
      'Bist du sicher, dass du die App zurücksetzen möchtest? Alle deine Daten gehen verloren und du musst die App von Anfang an neu einrichten.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get shareAppSubject => 'Schau dir diese Al-Quran-App an!';

  @override
  String shareAppBody(String appLink) {
    return 'Assalamualaikum! Schau dir diese Al-Quran-App zum täglichen Lesen und Nachdenken an. Sie hilft, sich mit den Worten Allahs zu verbinden. Lade sie hier herunter: $appLink';
  }

  @override
  String get openDrawerTooltip => 'Menü öffnen';

  @override
  String get quran => 'Koran';

  @override
  String get prayer => 'Gebet';

  @override
  String get qibla => 'Qibla';

  @override
  String get audio => 'Audio';

  @override
  String get surah => 'Sure';

  @override
  String get pages => 'Seiten';

  @override
  String get note => 'Notiz:';

  @override
  String get linkedAyahs => 'Verlinkte Verse:';

  @override
  String get emptyNoteCollection =>
      'Diese Notizsammlung ist leer.\nFüge Notizen hinzu, um sie hier zu sehen.';

  @override
  String get emptyPinnedCollection =>
      'Noch keine Verse an diese Sammlung angeheftet.\nHeften Sie Verse an, um sie hier zu sehen.';

  @override
  String get noContentAvailable => 'Kein Inhalt verfügbar.';

  @override
  String failedToLoadCollections(String error) {
    return 'Sammlungen konnten nicht geladen werden: $error';
  }

  @override
  String searchByCollectionName(String collectionType) {
    return 'Nach $collectionType-Name suchen...';
  }

  @override
  String get sortBy => 'Sortieren nach';

  @override
  String noCollectionAddedYet(String collectionType) {
    return 'Noch keine $collectionType hinzugefügt';
  }

  @override
  String pinnedItemsCount(int count) {
    return '$count gepinnte Elemente';
  }

  @override
  String notesCount(int count) {
    return '$count Notizen';
  }

  @override
  String get emptyNameNotAllowed => 'Leerer Name nicht erlaubt';

  @override
  String updatedTo(String collectionName) {
    return 'Aktualisiert zu $collectionName';
  }

  @override
  String get changeName => 'Namen ändern';

  @override
  String get changeColor => 'Farbe ändern';

  @override
  String get colorUpdated => 'Farbe aktualisiert';

  @override
  String collectionDeleted(String collectionName) {
    return '$collectionName gelöscht';
  }

  @override
  String get delete => 'Löschen';

  @override
  String get save => 'Speichern';

  @override
  String get collectionNameCannotBeEmpty =>
      'Der Sammlungsname darf nicht leer sein.';

  @override
  String get addedNewCollection => 'Neue Sammlung hinzugefügt';

  @override
  String ayahCount(int count) {
    return '$count Vers';
  }

  @override
  String get byNameAtoZ => 'Name A-Z';

  @override
  String get byNameZtoA => 'Name Z-A';

  @override
  String get byElementNumberAscending => 'Anzahl der Elemente aufsteigend';

  @override
  String get byElementNumberDescending => 'Anzahl der Elemente absteigend';

  @override
  String get byUpdateDateAscending => 'Aktualisierungsdatum aufsteigend';

  @override
  String get byUpdateDateDescending => 'Aktualisierungsdatum absteigend';

  @override
  String get byCreateDateAscending => 'Erstellungsdatum aufsteigend';

  @override
  String get byCreateDateDescending => 'Erstellungsdatum absteigend';

  @override
  String get translationNotFound => 'Übersetzung nicht gefunden';

  @override
  String get translationTitle => 'Übersetzung:';

  @override
  String get footNoteTitle => 'Fußnote:';

  @override
  String get wordByWordTranslation => 'Wort-für-Wort-Übersetzung:';

  @override
  String get tafsirButton => 'Tafsir';

  @override
  String get shareButton => 'Teilen';

  @override
  String get addNoteButton => 'Notiz hinzufügen';

  @override
  String get pinToCollectionButton => 'An Sammlung anheften';

  @override
  String get shareAsText => 'Als Text teilen';

  @override
  String get copiedWithTafsir => 'Mit Tafsir kopiert';

  @override
  String get shareAsImage => 'Als Bild teilen';

  @override
  String get shareWithTafsir => 'Mit Tafsir teilen';

  @override
  String get notFound => 'Nicht gefunden';

  @override
  String get noteContentCannotBeEmpty =>
      'Der Notizinhalt darf nicht leer sein.';

  @override
  String get noteSavedSuccessfully => 'Notiz erfolgreich gespeichert!';

  @override
  String get selectCollections => 'Sammlungen auswählen';

  @override
  String get addNote => 'Notiz hinzufügen';

  @override
  String get writeCollectionName => 'Schreibe den Sammlungsnamen...';

  @override
  String get noCollectionsYetAddANewOne =>
      'Noch keine Sammlungen vorhanden. Füge eine neue hinzu!';

  @override
  String get pleaseWriteYourNoteFirst => 'Bitte schreibe zuerst deine Notiz.';

  @override
  String get noCollectionSelected => 'Keine Sammlung ausgewählt';

  @override
  String get saveNote => 'Notiz speichern';

  @override
  String get nextSelectCollections => 'Weiter: Sammlungen auswählen';

  @override
  String get addToPinned => 'Zu Gepnnten hinzufügen';

  @override
  String get pinnedSavedSuccessfully => 'Gepinnte erfolgreich gespeichert!';

  @override
  String get savePinned => 'Gepinntes speichern';

  @override
  String get closeAudioController => 'Audiosteuerung schließen';

  @override
  String get previous => 'Zurück';

  @override
  String get rewind => 'Zurückspulen';

  @override
  String get fastForward => 'Vorspulen';

  @override
  String get playNextAyah => 'Nächsten Vers abspielen';

  @override
  String get repeat => 'Wiederholen';

  @override
  String get playAsPlaylist => 'Als Wiedergabeliste abspielen';

  @override
  String style(String style) {
    return 'Stil: $style';
  }

  @override
  String get stopAndClose => 'Stopp & Schließen';

  @override
  String get play => 'Abspielen';

  @override
  String get pause => 'Pause';

  @override
  String get selectReciter => 'Rezitator auswählen';

  @override
  String source(String source) {
    return 'Quelle: $source';
  }

  @override
  String get newText => 'Neu';

  @override
  String get more => 'Mehr: ';

  @override
  String get cacheNotFound => 'Cache nicht gefunden';

  @override
  String get cacheSize => 'Cache-Größe';

  @override
  String error(String error) {
    return 'Fehler: $error';
  }

  @override
  String get clean => 'Leeren';

  @override
  String get lastModified => 'Zuletzt geändert';

  @override
  String get oneYearAgo => 'Vor 1 Jahr';

  @override
  String monthsAgo(String number) {
    return 'Vor $number Monaten';
  }

  @override
  String weeksAgo(String number) {
    return 'Vor $number Wochen';
  }

  @override
  String daysAgo(String number) {
    return 'Vor $number Tagen';
  }

  @override
  String hoursAgo(int hour) {
    return 'Vor $hour Stunden';
  }

  @override
  String get aboutAlQuran => 'Über Al-Quran';

  @override
  String get appFullName => 'Al-Quran (Tafsir, Gebet, Qibla, Audio)';

  @override
  String get appDescription =>
      'Eine umfassende islamische Anwendung für Android, iOS, MacOS, Web, Linux und Windows, die das Lesen des Korans mit Tafsir & mehreren Übersetzungen (einschließlich Wort-für-Wort), weltweite Gebetszeiten mit Benachrichtigungen, einen Qibla-Kompass und synchronisierte Wort-für-Wort-Audio-Rezitation bietet.';

  @override
  String get dataSourcesNote =>
      'Hinweis: Korantexte, Tafsir, Übersetzungen und Audioressourcen stammen von Quran.com, Everyayah.com und anderen verifizierten offenen Quellen.';

  @override
  String get adFreePromise =>
      'Diese App wurde entwickelt, um das Wohlgefallen Allahs zu erlangen. Daher ist sie und wird sie immer vollständig werbefrei sein.';

  @override
  String get coreFeatures => 'Kernfunktionen';

  @override
  String get coreFeaturesDescription =>
      'Entdecke die Schlüsselfunktionen, die Al-Quran v3 zu einem unverzichtbaren Werkzeug für deine täglichen islamischen Praktiken machen:';

  @override
  String get prayerTimesTitle => 'Gebetszeiten & Benachrichtigungen';

  @override
  String get prayerTimesDescription =>
      'Genaue Gebetszeiten für jeden Ort weltweit mit verschiedenen Berechnungsmethoden. Richte Erinnerungen mit Adhan-Benachrichtigungen ein.';

  @override
  String get qiblaDirectionTitle => 'Qibla-Richtung';

  @override
  String get qiblaDirectionDescription =>
      'Finde einfach die Qibla-Richtung mit einer klaren und genauen Kompassansicht.';

  @override
  String get translationTafsirTitle => 'Koranübersetzung & Tafsir';

  @override
  String get translationTafsirDescription =>
      'Greife auf über 120 Übersetzungsbücher (einschließlich Wort-für-Wort) in 69 Sprachen und über 30 Tafsir-Bücher zu.';

  @override
  String get wordByWordAudioTitle => 'Wort-für-Wort-Audio & Hervorhebung';

  @override
  String get wordByWordAudioDescription =>
      'Folge der synchronisierten Wort-für-Wort-Audio-Rezitation und Hervorhebung für ein intensives Lernerlebnis.';

  @override
  String get ayahAudioRecitationTitle => 'Audio-Rezitation von Versen';

  @override
  String get ayahAudioRecitationDescription =>
      'Höre vollständige Vers-Rezitationen von über 40 renommierten Rezitatoren.';

  @override
  String get notesCloudBackupTitle => 'Notizen mit Cloud-Backup';

  @override
  String get notesCloudBackupDescription =>
      'Speichere persönliche Notizen und Reflexionen, sicher in der Cloud gesichert (Funktion in Entwicklung/bald verfügbar).';

  @override
  String get crossPlatformSupportTitle =>
      'Plattformübergreifende Unterstützung';

  @override
  String get crossPlatformSupportDescription =>
      'Unterstützt auf Android, Web, Linux und Windows.';

  @override
  String get backgroundAudioPlaybackTitle => 'Hintergrund-Audio-Wiedergabe';

  @override
  String get backgroundAudioPlaybackDescription =>
      'Höre die Koranrezitation weiter, auch wenn die App im Hintergrund ist.';

  @override
  String get audioDataCachingTitle => 'Audio- & Daten-Caching';

  @override
  String get audioDataCachingDescription =>
      'Verbesserte Wiedergabe und Offline-Fähigkeiten durch robustes Caching von Audio- und Korandaten.';

  @override
  String get minimalisticInterfaceTitle =>
      'Minimalistische & saubere Benutzeroberfläche';

  @override
  String get minimalisticInterfaceDescription =>
      'Leicht zu navigierende Benutzeroberfläche mit Fokus auf Benutzererfahrung und Lesbarkeit.';

  @override
  String get optimizedPerformanceTitle => 'Optimierte Leistung & Größe';

  @override
  String get optimizedPerformanceDescription =>
      'Eine funktionsreiche Anwendung, die leichtgewichtig und leistungsstark konzipiert wurde.';

  @override
  String get languageSupport => 'Sprachunterstützung';

  @override
  String get languageSupportDescription =>
      'Diese Anwendung ist so konzipiert, dass sie für ein globales Publikum zugänglich ist und die folgenden Sprachen unterstützt (und weitere werden kontinuierlich hinzugefügt):';

  @override
  String get technologyAndResources => 'Technologie & Ressourcen';

  @override
  String get technologyAndResourcesDescription =>
      'Diese App wurde unter Verwendung modernster Technologien und zuverlässiger Ressourcen entwickelt:';

  @override
  String get flutterFrameworkTitle => 'Flutter Framework';

  @override
  String get flutterFrameworkDescription =>
      'Entwickelt mit Flutter für ein schönes, nativ kompiliertes, plattformübergreifendes Erlebnis aus einer einzigen Codebasis.';

  @override
  String get advancedAudioEngineTitle => 'Fortschrittliche Audio-Engine';

  @override
  String get advancedAudioEngineDescription =>
      'Angetrieben durch die Flutter-Pakete `just_audio` und `just_audio_background` für robuste Audiowiedergabe und -steuerung.';

  @override
  String get reliableQuranDataTitle => 'Zuverlässige Korandaten';

  @override
  String get reliableQuranDataDescription =>
      'Al-Quran-Texte, Übersetzungen, Tafsire und Audiodaten stammen von verifizierten offenen APIs und Datenbanken wie Quran.com & Everyayah.com.';

  @override
  String get prayerTimeEngineTitle => 'Gebetszeiten-Engine';

  @override
  String get prayerTimeEngineDescription =>
      'Verwendet etablierte Berechnungsmethoden für genaue Gebetszeiten. Benachrichtigungen werden von `flutter_local_notifications` und Hintergrundaufgaben verwaltet.';

  @override
  String get crossPlatformSupport => 'Plattformübergreifende Unterstützung';

  @override
  String get crossPlatformSupportDescription2 =>
      'Genieße nahtlosen Zugriff auf verschiedenen Plattformen:';

  @override
  String get android => 'Android';

  @override
  String get ios => 'iOS';

  @override
  String get macos => 'macOS';

  @override
  String get web => 'Web';

  @override
  String get linux => 'Linux';

  @override
  String get windows => 'Windows';

  @override
  String get ourLifetimePromise => 'Unser lebenslanges Versprechen';

  @override
  String get lifetimePromiseDescription =>
      'Ich persönlich verspreche, diese Anwendung mein Leben lang kontinuierlich zu unterstützen und zu warten, In Sha Allah. Mein Ziel ist es sicherzustellen, dass diese App für die Ummah in den kommenden Jahren eine nützliche Ressource bleibt.';

  @override
  String get fajr => 'Fadschr';

  @override
  String get sunrise => 'Sonnenaufgang';

  @override
  String get noon => 'Mittag';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get asr => 'Asr';

  @override
  String get sunset => 'Sonnenuntergang';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Ischa';

  @override
  String get midnight => 'Mitternacht';

  @override
  String get alarm => 'Alarm';

  @override
  String get notification => 'Benachrichtigung';

  @override
  String formattedAddress(
    String subAdministrativeArea,
    String administrativeArea,
    String country,
  ) {
    return '$subAdministrativeArea, $administrativeArea, $country';
  }

  @override
  String get quranScriptTajweed => 'Tadschwīd';

  @override
  String get quranScriptUthmani => 'Uthmani';

  @override
  String get quranScriptIndopak => 'Indo-Pak';

  @override
  String get sajdaAyah => 'Sajda-Vers';

  @override
  String get required => 'Erforderlich';

  @override
  String get optional => 'Optional';

  @override
  String get notificationScheduleWarning =>
      'Hinweis: Geplante Benachrichtigungen oder Erinnerungen können aufgrund von Hintergrundprozessbeschränkungen Ihres Betriebssystems verpasst werden. Zum Beispiel: Origin OS von Vivo, One UI von Samsung, ColorOS von Oppo usw. beenden manchmal geplante Benachrichtigungen oder Erinnerungen. Bitte überprüfen Sie Ihre Betriebssystemeinstellungen, um die App von Hintergrundprozessen auszunehmen.';

  @override
  String get scrollWithRecitation => 'Scrollen mit Rezitation';

  @override
  String get quickAccess => 'Schnellzugriff';

  @override
  String get initiallyScrollAyah => 'Zuerst zu Ayah scrollen';

  @override
  String get tajweedGuide => 'Tajweed-Anleitung';

  @override
  String get scrollWithRecitationDesc =>
      'Wenn aktiviert, wird die Koran-Ayah automatisch synchron mit der Audio-Rezitation gescrollt.';

  @override
  String get configuration => 'Konfiguration';

  @override
  String get restoreFromBackup => 'Aus Backup wiederherstellen';

  @override
  String get history => 'Verlauf';

  @override
  String get search => 'Suchen';

  @override
  String get useAudioStream => 'Audiostream verwenden';

  @override
  String get useAudioStreamDesc =>
      'Audio direkt aus dem Internet streamen, anstatt es herunterzuladen.';

  @override
  String get notUseAudioStreamDesc =>
      'Laden Sie Audio für die Offline-Nutzung herunter und reduzieren Sie den Datenverbrauch.';

  @override
  String get audioSettings => 'Audioeinstellungen';

  @override
  String get playbackSpeed => 'Wiedergabegeschwindigkeit';

  @override
  String get playbackSpeedDesc =>
      'Passen Sie die Geschwindigkeit der Koranrezitation an.';

  @override
  String get waitForCurrentDownloadToFinish =>
      'Bitte warten Sie, bis der aktuelle Download abgeschlossen ist.';

  @override
  String get areYouSure => 'Bist du sicher?';

  @override
  String get checkYourInternetConnection =>
      'Überprüfen Sie Ihre Internetverbindung.';

  @override
  String audioDownloadAlert(int requiredDownload, int totalVersesCount) {
    return 'Muss $requiredDownload von $totalVersesCount Ayahs herunterladen.';
  }

  @override
  String get download => 'Herunterladen';

  @override
  String get audioDownload => 'Audio-Download';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get optimizingQuranScript => 'Optimierung des Koranskripts';

  @override
  String get supportOnGithub => 'Auf GitHub unterstützen';

  @override
  String get forbiddenSalatTimes => 'Verbotene Gebetszeiten';

  @override
  String get prayerTimes => 'Gebetszeiten';

  @override
  String get hanafi => 'Hanafi';

  @override
  String get shafie => 'Shafi\'i';

  @override
  String get suhurEnd => 'Suhur Ende';

  @override
  String get iftarStart => 'Iftar Start';

  @override
  String get tahajjudStart => 'Tahajjud Start';

  @override
  String get tahajjud => 'Tahajjud';

  @override
  String get dhuha => 'Dhuha';

  @override
  String get indopakFont => 'Indopak-Schriftart';

  @override
  String get uthmaniFont => 'Uthmani-Schriftart';

  @override
  String get close => 'Schließen';

  @override
  String get goToSettings => 'Zu den Einstellungen';

  @override
  String get scriptSettingsUpdated => 'Skript-Einstellungen aktualisiert';

  @override
  String get scriptSettingsUpdatedDescription =>
      'Wir haben unsere Skriptoptionen vereinfacht und weitere Schriftarten hinzugefügt.';

  @override
  String get enterPageNumber =>
      'Geben Sie eine Seitenzahl zwischen 1 und 604 ein';

  @override
  String get deleteMushafData => 'Mushaf-Daten löschen';

  @override
  String get deleteMushafDataDescription =>
      'Sind Sie sicher, dass Sie alle Mushaf-Daten löschen möchten?';

  @override
  String get invalidPage => 'Ungültige Seite (1-604)';

  @override
  String get goToPage => 'Gehe zu Seite';

  @override
  String get resources => 'Ressourcen';

  @override
  String get mushaf => 'Mushaf';

  @override
  String get circleJojomInQuranScript =>
      'Kreis Jojom/Sukun in der Koran-Schrift';

  @override
  String get copy => 'Kopieren';

  @override
  String get share => 'Teilen';

  @override
  String get warningMessageOnIndopakTajweedEnable =>
      'Wir haben einige Darstellungsprobleme bei der Indopak-Tajweed-Farbe bei einigen Schriftarten festgestellt. Sie könnten also Inkonsistenzen bei der Skriptfarbdarstellung sehen. Sind Sie sicher, dass Sie Tajweed auf Indopak anwenden möchten?';

  @override
  String get apply => 'Anwenden';

  @override
  String get warning => 'Warnung';

  @override
  String get hijri => 'Hidschri';

  @override
  String get gregorian => 'Gregorianisch';

  @override
  String get prayerTimesCalender => 'Gebetszeitenkalender';

  @override
  String get allowLocation => 'Standort zulassen';

  @override
  String get allowLocationDescription =>
      'Aktualisiert Gebetszeiten automatisch.';

  @override
  String get manualLocation => 'Manueller Standort';

  @override
  String get manualLocationDescription =>
      'Wählen Sie das Land und die Stadt manuell aus. Sie müssen den Standort aktualisieren, wenn Sie die Stadt wechseln.';

  @override
  String get selectLocation => 'Standort auswählen';

  @override
  String get selectCountry => 'Land auswählen';

  @override
  String get selectCity => 'Stadt auswählen';

  @override
  String get sunRising => 'Sonnenaufgang';

  @override
  String get sunSetting => 'Sonnenuntergang';

  @override
  String get sunTopOfTheHead => 'Sonne im Zenit';

  @override
  String get salatTime => 'Gebetszeit';

  @override
  String get forbiddenSalatTime => 'Verbotene Gebetszeit';

  @override
  String get translationDatabase => 'Übersetzungsdatenbank';

  @override
  String get translationDatabaseSubtitle =>
      'Ausgewählter Übersetzungstext wird heruntergeladen';

  @override
  String get tafsirCommentary => 'Tafsir-Kommentar';

  @override
  String get tafsirCommentarySubtitle => 'Tafsir-Ressourcen werden vorbereitet';

  @override
  String get wordByWordAnalysis => 'Wort-für-Wort-Analyse';

  @override
  String get wordByWordAnalysisSubtitle =>
      'Wortschatzanalyse wird eingerichtet';

  @override
  String get audioRecitationSegments => 'Audio-Rezitationssegmente';

  @override
  String get audioRecitationSegmentsSubtitle =>
      'Vers-Timing-Segmente werden konfiguriert';

  @override
  String get locationQiblaMetadata => 'Standort- & Qibla-Metadaten';

  @override
  String get locationQiblaMetadataSubtitle =>
      'Globale Standortdaten werden heruntergeladen';

  @override
  String get preparingResources => 'Ressourcen werden vorbereitet...';

  @override
  String get setupCompletedOpeningQuran =>
      'Einrichtung abgeschlossen! Al-Quran wird geöffnet...';

  @override
  String get unexpectedErrorSetup => 'Unerwarteter Fehler bei der Einrichtung.';

  @override
  String get heading => 'Ausrichtung';

  @override
  String get alignedWithKaaba => 'Ausgerichtet auf die Kaaba';

  @override
  String turnRight(Object degrees) {
    return 'Drehe $degrees° nach rechts';
  }

  @override
  String turnLeft(Object degrees) {
    return 'Drehe $degrees° nach links';
  }

  @override
  String get streamingAndNetwork => 'Streaming & Netzwerk';

  @override
  String get next => 'Nächste';

  @override
  String get now => 'Jetzt';

  @override
  String get current => 'Aktuell';

  @override
  String get active => 'Aktiv';

  @override
  String get activeNow => 'Jetzt aktiv';

  @override
  String get hours => 'Stunden';

  @override
  String get minutes => 'Minuten';

  @override
  String get seconds => 'Sekunden';

  @override
  String get fastingAndVoluntaryTimes => 'Fasten- und freiwillige Gebetszeiten';

  @override
  String get imsak => 'Imsak';

  @override
  String get ishraqAndDuha => 'Ischraq & Duha';

  @override
  String get lastThirdOfNight => 'Letztes Drittel der Nacht';

  @override
  String get awqatAlNahy => 'Verbotene Gebetszeiten (Awqat al-Nahy)';

  @override
  String get forbiddenSunriseDescription =>
      'Vom Sonnenaufgang bis die Sonne um Speerhöhe gestiegen ist (~15 Min.)';

  @override
  String get forbiddenNoonDescription =>
      'Wenn die Sonne im Zenit steht bis zum Beginn des Dhuhr (~8 Min.)';

  @override
  String get forbiddenSunsetDescription =>
      'Wenn die Sonne gelb wird bis zum vollständigen Untergang (~15 Min.)';

  @override
  String get forbiddenTimesHadith =>
      'According to authentic Hadith in Sahih Muslim (832), \'Uqbah ibn \'Amir al-Juhani said:\n\n\"There are three times at which the Messenger of Allah (peace and blessings be upon him) forbade us to pray or to bury our dead:\n1. When the sun begins to rise until it is fully risen (~15 mins after sunrise).\n2. When the sun is at its height at midday until it has passed the meridian (~8-10 mins before Dhuhr).\n3. When the sun begins to set until it has completely set (~15 mins before Maghrib).\"';

  @override
  String get readMoreOnIslamQA => 'Vollständige Fatwa auf IslamQA lesen';

  @override
  String get asrJurisprudence => 'Asr-Rechtsschule (Madhhab)';

  @override
  String get shafieDescription => 'Standard (Schafi\'i, Maliki, Hanbali)';

  @override
  String get hanafiDescription => 'Hanafitische Rechtsschule';

  @override
  String get shafieShadow => 'Standard (Schatten 1x)';

  @override
  String get hanafiShadow => 'Hanafi (Schatten 2x)';

  @override
  String get calculationAndJurisprudence => 'Berechnung & Rechtsschule';

  @override
  String get notificationsAndAudio => 'Benachrichtigungen & Audio';

  @override
  String get enablePrayerReminders => 'Gebetserinnerungen aktivieren';

  @override
  String get enablePrayerRemindersDescription =>
      'Erhalten Sie Benachrichtigungen für alle anstehenden Gebetszeiten.';

  @override
  String get adjustReminderTimingDescription =>
      'Erinnerungszeit anpassen (+/- Minuten zur tatsächlichen Gebetszeit).';

  @override
  String get exactTime => 'Genaue Zeit';

  @override
  String actualTime(String time) {
    return 'Tatsächlich: $time';
  }

  @override
  String get jumpToToday => 'Zu Heute springen';

  @override
  String get dateAndHijri => 'Datum / Hidschri';

  @override
  String get selectedLocation => 'Ausgewählter Ort';

  @override
  String nextPrayerLabel(String prayerName) {
    return 'Nächste: $prayerName';
  }

  @override
  String currentPrayerLabel(String prayerName) {
    return 'Jetzt: $prayerName';
  }

  @override
  String startsAt(String prayerName, String time) {
    return '$prayerName beginnt um $time';
  }

  @override
  String get continueReading => 'Weiterlesen';

  @override
  String get lastRead => 'Zuletzt gelesen';

  @override
  String get resume => 'Fortsetzen';

  @override
  String get startReading => 'Mit dem Lesen beginnen';

  @override
  String get verses => 'Verse';

  @override
  String get ayah => 'Vers';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get searchAll => 'Alle';

  @override
  String get searchArabic => 'Arabisch';

  @override
  String get searchQuranHint => 'Koran, Sure, 2:255, Übersetzung suchen...';

  @override
  String get searchFiltersAndOptions => 'Suchfilter & Optionen';

  @override
  String get exactPhrase => 'Exakte Phrase';

  @override
  String surahsFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Suren gefunden',
      one: '1 Sure gefunden',
    );
    return '$_temp0';
  }

  @override
  String ayahsFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Verse gefunden',
      one: '1 Vers gefunden',
    );
    return '$_temp0';
  }

  @override
  String noMatchingSurahs(String query) {
    return 'Keine Suren gefunden für \"$query\"';
  }

  @override
  String get noResultsFound => 'Keine Ergebnisse gefunden';

  @override
  String get trySearchingFor =>
      'Versuchen Sie nach einem Sure-Namen, einer Versnummer (z. B. 2:255) oder Themen zu suchen';

  @override
  String allSurahsCount(int count) {
    return 'Alle Suren ($count)';
  }

  @override
  String activeShortcutsCount(int count) {
    return 'Aktive Verknüpfungen ($count)';
  }

  @override
  String get noActiveShortcuts => 'Keine aktiven Verknüpfungen gefunden';

  @override
  String get customize => 'Anpassen';

  @override
  String get bismillahPreview => 'Bismillah-Vorschau';

  @override
  String get tajweedRules => 'Tadschwid-Regeln';

  @override
  String get makki => 'Mekkanisch';

  @override
  String get madani => 'Medinensisch';

  @override
  String get exactPhraseMatch => 'Exakte Phrasenübereinstimmung';

  @override
  String get matchExactWordsDesc =>
      'Exakte Wörter in fortlaufender Reihenfolge abgleichen';

  @override
  String get filterBySurah => 'Nach Sure filtern';

  @override
  String get all114SurahsEntireQuran => 'Alle 114 Suren (Gesamter Koran)';

  @override
  String get revelationType => 'Offenbarungsort';

  @override
  String get searchInTranslations => 'In Übersetzungen suchen';

  @override
  String get searchInTafsirs => 'In Tafsiren suchen';

  @override
  String activeCount(int selected, int total) {
    return '$selected/$total aktiv';
  }

  @override
  String get recentSearches => 'Letzte Suchanfragen';

  @override
  String get clearAll => 'Alles löschen';

  @override
  String get searchGuideTitle => 'Im Heiligen Koran suchen';

  @override
  String get searchGuideDescription =>
      'Suchen Sie nach Sure-Namen, Versangabe (z. B. 2:255) oder Wörtern in Übersetzungen und Tafsir.';

  @override
  String get madani15Line => '15-Zeilen Madani';

  @override
  String get totalPagesCount => '604 Seiten';

  @override
  String get wordAudio => 'Wort-Audio';

  @override
  String get offlineReady => 'Offline bereit';

  @override
  String get vectorFonts => 'Vektorschriftarten';

  @override
  String get madaniMushafLayout => 'Madani-Mushaf-Layout';

  @override
  String get kfgqpcDescription =>
      'König-Fahd-Komplex zum Drucken des Korans (V4)';

  @override
  String get downloadingMushafPackage => 'Mushaf-Paket wird heruntergeladen...';

  @override
  String get extractingAndInstallingData =>
      'Daten werden extrahiert und installiert...';

  @override
  String get settingUpOfflinePages => 'Offline-Seiten werden eingerichtet...';

  @override
  String get fetchingLayoutArchive => 'Layout-Archiv wird abgerufen...';

  @override
  String get keepAppOpenDuringDownload =>
      'Bitte lassen Sie die App geöffnet, bis der Download abgeschlossen ist.';

  @override
  String get downloadFailed => 'Download fehlgeschlagen';

  @override
  String get retryDownload => 'Download wiederholen';

  @override
  String get packageSize => 'Paketgröße';

  @override
  String get loadingMushafPage => 'Mushaf-Seite wird geladen...';

  @override
  String get quickPageJump => 'Schneller Seitensprung';

  @override
  String get searchSurahHint => 'Sure nach Name oder Nummer suchen...';

  @override
  String get fullscreen => 'Vollbild';

  @override
  String get back => 'Zurück';

  @override
  String get script => 'Schrift';

  @override
  String get muted => 'Stumm';

  @override
  String get alerts => 'Benachrichtigungen';

  @override
  String get off => 'Aus';

  @override
  String get on => 'Ein';

  @override
  String get homeAndLockWidgets => 'Start- & Sperrbildschirm-Widgets';

  @override
  String get glanceableWidgets => 'Widgets auf einen Blick';

  @override
  String get glanceableWidgetsDesc =>
      'Tägliche Verse und Gebetszeiten auf Ihrem Start- und Sperrbildschirm anzeigen.';

  @override
  String get ayahWidgetDisplayMode => 'Anzeigemodus des Vers-Widgets';

  @override
  String get dailyInspiringAyah => 'Täglicher inspirierender Vers (Ausgewählt)';

  @override
  String get dailyInspiringAyahDesc =>
      'Wechselt jeden Tag um Mitternacht mit über 365 tiefgründigen Versen.';

  @override
  String get lastReadAyah => 'Zuletzt gelesener Vers';

  @override
  String get lastReadAyahDesc =>
      'Synchronisiert sich mit Ihrer letzten Leseposition für die Fortsetzung mit einem Fingertipp.';

  @override
  String get pinnedCustomVerse => 'Angehefteter individueller Vers';

  @override
  String get randomDailyAyah => 'Zufälliger täglicher Vers';

  @override
  String get randomDailyAyahDesc =>
      'Wählt jeden Tag einen zufälligen Vers für neue Reflexionen aus.';

  @override
  String get updateAllWidgetsNow => 'Alle Widgets jetzt aktualisieren';

  @override
  String get widgetsUpdatedSuccessfully => 'Widgets erfolgreich aktualisiert!';

  @override
  String get ayahPinnedToWidgets =>
      'Vers an Start- & Sperrbildschirm-Widgets angeheftet!';

  @override
  String get pinToWidgets => 'An Widgets anheften';

  @override
  String get selectPinnedAyah => 'Anzuheftenden Vers auswählen';

  @override
  String get saveAndApplyToWidget => 'Speichern & auf Widget anwenden';

  @override
  String get howToAddWidgets => 'So fügen Sie Widgets hinzu';

  @override
  String get customizeWidgetAyahAndPrayers =>
      'Widget-Verse und Gebete anpassen';

  @override
  String get customizeWidgetAyahAndPrayersDesc =>
      'Wählen Sie zwischen täglich ausgewählten, zuletzt gelesenen oder angehefteten Versen';

  @override
  String get accountAndSync => 'Konto & Cloud-Synchronisierung';

  @override
  String get signIn => 'Anmelden';

  @override
  String get signUp => 'Konto erstellen';

  @override
  String get signOut => 'Abmelden';

  @override
  String get deleteAccount => 'Konto & Daten löschen';

  @override
  String get deleteAccountTitle => 'Konto löschen?';

  @override
  String get deleteAccountWarning =>
      'Dadurch werden Ihr Konto und alle synchronisierten Notizen, Lesezeichen und Ihr Leseverlauf dauerhaft aus der Cloud gelöscht. Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get deleteAccountConfirm => 'Ja, alles löschen';

  @override
  String get syncNow => 'Jetzt synchronisieren';

  @override
  String get syncing => 'Synchronisierung...';

  @override
  String get syncSuccess => 'Daten erfolgreich synchronisiert!';

  @override
  String get syncFailed =>
      'Synchronisierung fehlgeschlagen. Bitte überprüfen Sie Ihre Internetverbindung.';

  @override
  String get googleSignIn => 'Mit Google fortfahren';

  @override
  String get email => 'E-Mail-Adresse';

  @override
  String get password => 'Passwort';

  @override
  String get fullName => 'Vollständiger Name';

  @override
  String get forgotPassword => 'Passwort vergessen?';

  @override
  String get sendResetLink => 'Link zum Zurücksetzen senden';

  @override
  String get resetPasswordEmailSent =>
      'Link zum Zurücksetzen des Passworts wurde an Ihre E-Mail gesendet!';

  @override
  String get continueAsGuest => 'Als Gast fortfahren';

  @override
  String get alreadyHaveAccount => 'Bereits ein Konto? Anmelden';

  @override
  String get dontHaveAccount => 'Noch kein Konto? Registrieren';

  @override
  String get privacyPolicyNotice =>
      'Indem Sie fortfahren, stimmen Sie unseren Nutzungsbedingungen und Datenschutzbestimmungen zu.';

  @override
  String get guestUser => 'Gastbenutzer';

  @override
  String get syncedCloudBackup => 'Cloud-Synchronisierung';

  @override
  String get syncedCloudBackupDesc =>
      'Halten Sie Ihre Notizen, Pins und Ihren Leseverlauf auf allen Ihren Geräten synchron.';

  @override
  String get alHadith => 'Al Hadith';

  @override
  String get hadithCompanion => 'Begleiter';

  @override
  String get hadithCompanionDesc =>
      'Sahih al-Bukhari, Muslim & authentische Hadith-Sammlungen.';

  @override
  String get open => 'Öffnen';

  @override
  String get install => 'Installieren';

  @override
  String get companionApps => 'Begleitende Apps';

  @override
  String get hadithCollectionsBrief => 'Bukhari, Muslim & mehr';

  @override
  String get explore => 'Erkunden';

  @override
  String get ourIslamicCompanionApps => 'Unsere islamischen Begleit-Apps';

  @override
  String get ourIslamicCompanionAppsDesc =>
      'Ausschließlich um Allahs willen (Sadaqah Jariyah) entwickelt, mit einer 100% kostenlosen und werbefreien Erfahrung für die muslimische Ummah.';

  @override
  String get reminderRingtone => 'Erinnerungston';

  @override
  String get chooseRingtone => 'Klingelton wählen';

  @override
  String get chooseRingtoneDescription =>
      'Wählen Sie aus Systemtönen oder Gerätedateien';

  @override
  String get defaultSound => 'App-Standard (notification_sound.wav)';

  @override
  String get systemNotification => 'Systemstandard-Benachrichtigung';

  @override
  String get systemAlarm => 'Systemstandard-Alarm';

  @override
  String get systemRingtone => 'System-Telefonklingelton';

  @override
  String get previewSound => 'Ton anhören';

  @override
  String get stopPreview => 'Wiedergabe stoppen';

  @override
  String get testNotification => 'Testbenachrichtigung senden';

  @override
  String get testNotificationSent =>
      'Testbenachrichtigung gesendet! Überprüfen Sie Ihre Benachrichtigungen.';

  @override
  String get quickPresets => 'Schnellauswahl';

  @override
  String get reminderModeOff => 'Aus';

  @override
  String get reminderModeNotification => 'Benachrichtigung';

  @override
  String get reminderModeAlarm => 'Wecker';

  @override
  String get testAlarm => 'Wecker testen';

  @override
  String get testAlarmSent => 'Vollbild-Alarmtest gesendet';

  @override
  String get stopAlarm => 'Wecker stoppen';

  @override
  String get snooze => 'Schlummern';

  @override
  String get snoozed10Min => 'Für 10 Minuten geschlummert';

  @override
  String get fullScreenAlarmPermission => 'Vollbild-Alarm-Berechtigung';

  @override
  String get fullScreenAlarmPermissionDesc =>
      'Erlauben Sie dem Wecker, den Bildschirm bei gesperrtem Telefon zu aktivieren';

  @override
  String get grantPermission => 'Berechtigung erteilen';

  @override
  String get adhanSound => 'Authentischer Adhan';

  @override
  String get batteryOptimizationTitle => 'Ausnahme von Akku-Optimierung';

  @override
  String get batteryOptimizationDesc =>
      'Ermöglichen Sie der App, im Hintergrund zu laufen, um pünktliche Gebetsalarme sicherzustellen';

  @override
  String get prayerGuidanceSetupTitle =>
      'Gebetserinnerungs-Leitfaden & Einrichtung';

  @override
  String get prayerGuidanceSetupDesc =>
      'Weckalarme, Adhan-Ton und Berechtigungen konfigurieren';

  @override
  String get neverMissAPrayer => 'Verpassen Sie kein Gebet';

  @override
  String get prayerGuidanceHeaderDesc =>
      'Wählen Sie zwischen Vollbild-Alarmen mit Adhan oder sanften Benachrichtigungen';

  @override
  String get howRemindersWork => 'Wie Erinnerungen funktionieren';

  @override
  String get fullScreenAlarmModeTitle => 'Vollbild-Alarm';

  @override
  String get fullScreenAlarmModeDesc =>
      'Aktiviert den Bildschirm über dem Sperrbildschirm mit Adhan, Kalligrafie und Stopp/Schlummern. Perfekt für Fadschr.';

  @override
  String get gentleNotificationModeTitle => 'Sanfte Benachrichtigung';

  @override
  String get gentleNotificationModeDesc =>
      'Standard-Banner mit Ton. Unaufdringlich und ideal für Arbeitszeiten.';

  @override
  String get presetBalanced => 'Ausgewogen';

  @override
  String get presetBalancedSubtitle =>
      'Fadschr-Wecker ⏰ + Andere Benachrichtigung 🔔';

  @override
  String get presetAllAlarms => 'Alle Alarme';

  @override
  String get presetAllAlarmsSubtitle => 'Vollbild-Alarm für alle Gebete';

  @override
  String get presetAllNotifications => 'Alle Benachrichtigungen';

  @override
  String get presetAllNotificationsSubtitle =>
      'Nur sanfte Banner-Benachrichtigungen';

  @override
  String get saveAndReturn => 'Speichern & Zurück';

  @override
  String get saveAndGetStarted => 'Speichern & Loslegen';

  @override
  String get granted => 'Gewährt';

  @override
  String get requiredPermissions => 'Erforderliche Berechtigungen';

  @override
  String get skip => 'Überspringen';

  @override
  String get skipForNow => 'Vorerst überspringen';

  @override
  String get exactAlarmPermission => 'Genaue Alarme';

  @override
  String get exactAlarmPermissionDesc =>
      'Löst Benachrichtigungen genau zu den Gebetszeiten aus';

  @override
  String get appDefaultTone => 'Standard-App-Ton';

  @override
  String get systemAlarmTone => 'Systemalarm-Ton';

  @override
  String get customCoordinatesOrAddress =>
      'Benutzerdefinierte Koordinaten / Adresse';

  @override
  String get customCoordinatesOrAddressDesc =>
      'Adresse suchen oder Breiten- und Längengrad eingeben';

  @override
  String get addressOrTownHint => 'Adresse oder Ortsname';

  @override
  String get latitudeRangeLabel => 'Breite (-90..90)';

  @override
  String get longitudeRangeLabel => 'Länge (-180..180)';

  @override
  String get optionalCityLabelHint => 'Optionale Stadt / Bezeichnung';

  @override
  String get invalidLatitudeError =>
      'Der Breitengrad muss zwischen -90 und 90 liegen';

  @override
  String get invalidLongitudeError =>
      'Der Längengrad muss zwischen -180 und 180 liegen';

  @override
  String get lowCompassAccuracyCalibration =>
      'Geringe Kompassgenauigkeit — Telefon in einer 8er-Bewegung kalibrieren';

  @override
  String get distanceLabel => 'Entfernung';
}
