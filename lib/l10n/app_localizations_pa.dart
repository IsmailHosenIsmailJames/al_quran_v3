// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Panjabi Punjabi (`pa`).
class AppLocalizationsPa extends AppLocalizations {
  AppLocalizationsPa([String locale = 'pa']) : super(locale);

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
    return '$ayahKey ਲਈ ਤਫਸੀਰ ਉਪਲਬਧ ਨਹੀਂ ਹੈ';
  }

  @override
  String tafsirFoundAt(String anotherAyahLinkKey) {
    return 'ਤਫਸੀਰ ਮਿਲੇਗੀ: $anotherAyahLinkKey';
  }

  @override
  String tafsirJumpTo(String anotherAyahLinkKey) {
    return '$anotherAyahLinkKey ਵੱਲ ਜਾਓ';
  }

  @override
  String get hizb => 'ਹਿਜ਼ਬ';

  @override
  String get juz => 'ਜੁਜ਼';

  @override
  String get page => 'ਸਫ਼ਾ';

  @override
  String get ruku => 'ਰੁਕੂ';

  @override
  String get languageSettings => 'ਭਾਸ਼ਾ ਸੈਟਿੰਗਾਂ';

  @override
  String surahAyah(String surahName, String ayahKey) {
    return '$surahName $ayahKey';
  }

  @override
  String ayahsCount(String count) {
    return '$count ਆਇਤਾਂ';
  }

  @override
  String get saveAndDownload => 'ਸੁਰੱਖਿਅਤ ਕਰੋ ਅਤੇ ਡਾਊਨਲੋਡ ਕਰੋ';

  @override
  String get appSetup => 'App Setup';

  @override
  String get appLanguage => 'ਐਪ ਭਾਸ਼ਾ';

  @override
  String get selectAppLanguage => 'ਐਪ ਭਾਸ਼ਾ ਚੁਣੋ...';

  @override
  String get pleaseSelectOne => 'ਕਿਰਪਾ ਕਰਕੇ ਇੱਕ ਚੁਣੋ';

  @override
  String get quranTranslationLanguage => 'ਕੁਰਾਨ ਅਨੁਵਾਦ ਭਾਸ਼ਾ';

  @override
  String get selectTranslationLanguage => 'ਅਨੁਵਾਦ ਭਾਸ਼ਾ ਚੁਣੋ...';

  @override
  String get quranTranslationBook => 'ਕੁਰਾਨ ਅਨੁਵਾਦ ਕਿਤਾਬ';

  @override
  String get selectTranslationBook => 'ਅਨੁਵਾਦ ਕਿਤਾਬ ਚੁਣੋ...';

  @override
  String get quranTafsirLanguage => 'ਕੁਰਾਨ ਤਫਸੀਰ ਭਾਸ਼ਾ';

  @override
  String get selectTafsirLanguage => 'ਤਫਸੀਰ ਭਾਸ਼ਾ ਚੁਣੋ...';

  @override
  String get quranTafsirBook => 'ਕੁਰਾਨ ਤਫਸੀਰ ਕਿਤਾਬ';

  @override
  String get selectTafsirBook => 'ਤਫਸੀਰ ਕਿਤਾਬ ਚੁਣੋ...';

  @override
  String get quranScriptAndStyle => 'ਕੁਰਾਨ ਸਕ੍ਰਿਪਟ ਅਤੇ ਸਟਾਈਲ';

  @override
  String get justAMoment => 'ਬੱਸ ਇੱਕ ਪਲ...';

  @override
  String processProgress(String processName, String percentage) {
    return '$processName $percentage';
  }

  @override
  String get success => 'ਸਫਲਤਾ';

  @override
  String get retry => 'ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ';

  @override
  String get unableToDownloadResources =>
      'ਸਰੋਤ ਡਾਊਨਲੋਡ ਕਰਨ ਵਿੱਚ ਅਸਮਰੱਥ...\nਕੁਝ ਗਲਤ ਹੋ ਗਿਆ';

  @override
  String get downloadingSegmentedQuranRecitation =>
      'ਸ਼ਬਦ-ਦਰ-ਸ਼ਬਦ ਕੁਰਾਨ ਤਿਲਾਵਤ ਡਾਊਨਲੋਡ ਹੋ ਰਹੀ ਹੈ';

  @override
  String get processingSegmentedQuranRecitation =>
      'ਸ਼ਬਦ-ਦਰ-ਸ਼ਬਦ ਕੁਰਾਨ ਤਿਲਾਵਤ ਤਿਆਰ ਹੋ ਰਹੀ ਹੈ';

  @override
  String get footnote => 'ਹਾਸ਼ੀਆ / ਟਿੱਪਣੀ';

  @override
  String get tafsir => 'ਤਫਸੀਰ';

  @override
  String get wordByWord => 'ਸ਼ਬਦ ਨਾਲ ਸ਼ਬਦ';

  @override
  String get pleaseSelectRequiredOption => 'ਕਿਰਪਾ ਕਰਕੇ ਲੋੜੀਂਦਾ ਵਿਕਲਪ ਚੁਣੋ';

  @override
  String get rememberHomeTab => 'ਹੋਮ ਟੈਬ ਯਾਦ ਰੱਖੋ';

  @override
  String get rememberHomeTabSubtitle =>
      'ਐਪ ਹੋਮ ਸਕ੍ਰੀਨ ਵਿੱਚ ਆਖਰੀ ਖੋਲ੍ਹੀ ਟੈਬ ਨੂੰ ਯਾਦ ਰੱਖੇਗੀ।';

  @override
  String get wakeLock => 'ਸਕ੍ਰੀਨ ਚਾਲੂ ਰੱਖੋ';

  @override
  String get wakeLockSubtitle =>
      'ਪੜ੍ਹਨ ਦੌਰਾਨ ਸਕ੍ਰੀਨ ਨੂੰ ਆਪਣੇ ਆਪ ਬੰਦ ਹੋਣ ਤੋਂ ਰੋਕੋ।';

  @override
  String get settings => 'ਸੈਟਿੰਗਾਂ';

  @override
  String get appTheme => 'ਐਪ ਥੀਮ';

  @override
  String get quranStyle => 'ਕੁਰਾਨ ਸਟਾਈਲ';

  @override
  String get changeTheme => 'ਥੀਮ ਬਦਲੋ';

  @override
  String get verseCount => 'ਆਇਤ ਗਿਣਤੀ: ';

  @override
  String get translation => 'ਅਨੁਵਾਦ';

  @override
  String get tafsirNotFound => 'ਨਹੀਂ ਮਿਲੀ';

  @override
  String get moreInfo => 'ਹੋਰ ਜਾਣਕਾਰੀ';

  @override
  String get playAudio => 'ਆਡੀਓ ਚਲਾਓ';

  @override
  String get preview => 'ਪ੍ਰੀਵਿਊ';

  @override
  String get loading => 'ਲੋਡਿੰਗ...';

  @override
  String get errorFetchingAddress => 'ਪਤਾ ਲੈਣ ਵਿੱਚ ਗਲਤੀ';

  @override
  String get addressNotAvailable => 'ਪਤਾ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get latitude => 'ਲੈਟੀਟਿਊਡ: ';

  @override
  String get longitude => 'ਲੌਂਗੀਟਿਊਡ: ';

  @override
  String get name => 'ਨਾਮ: ';

  @override
  String get location => 'ਸਥਾਨ: ';

  @override
  String get parameters => 'ਪੈਰਾਮੀਟਰ: ';

  @override
  String get selectCalculationMethod => 'ਨਮਾਜ਼ ਸਮਾਂ ਗਣਨਾ ਵਿਧੀ ਚੁਣੋ';

  @override
  String get shareSelectAyahs => 'ਚੁਣੀਆਂ ਆਇਤਾਂ ਸਾਂਝੀਆਂ ਕਰੋ';

  @override
  String get selectionEmpty => 'ਕੋਈ ਆਇਤ ਨਹੀਂ ਚੁਣੀ ਗਈ';

  @override
  String get generatingImagePleaseWait =>
      'ਚਿੱਤਰ ਬਣਾ ਰਿਹਾ ਹੈ... ਕਿਰਪਾ ਕਰਕੇ ਉਡੀਕ ਕਰੋ';

  @override
  String get asImage => 'ਚਿੱਤਰ ਵਜੋਂ';

  @override
  String get asText => 'ਟੈਕਸਟ ਵਜੋਂ';

  @override
  String get playFromSelectedAyah => 'ਚੁਣੀ ਆਇਤ ਤੋਂ ਚਲਾਓ';

  @override
  String get toTafsir => 'ਤਫਸੀਰ ਵੱਲ';

  @override
  String get selectAyah => 'ਆਇਤ ਚੁਣੋ';

  @override
  String get toAyah => 'ਆਇਤ ਵੱਲ';

  @override
  String get searchForASurah => 'ਸੂਰਹ ਖੋਜੋ';

  @override
  String get bugReportTitle => 'ਬੱਗ ਰਿਪੋਰਟ';

  @override
  String get audioCached => 'ਆਡੀਓ ਕੈਸ਼ ਕੀਤੀ ਗਈ';

  @override
  String get others => 'ਹੋਰ';

  @override
  String get quranTranslationAyahOneMustEnabled =>
      'ਕੁਰਾਨ|ਅਨੁਵਾਦ|ਆਇਤ, ਇੱਕ ਨੂੰ ਚਾਲੂ ਕਰਨਾ ਲਾਜ਼ਮੀ ਹੈ';

  @override
  String get quranFontSize => 'ਕੁਰਾਨ ਫੌਂਟ ਸਾਈਜ਼';

  @override
  String get quranLineHeight => 'ਕੁਰਾਨ ਲਾਈਨ ਉਚਾਈ';

  @override
  String get translationAndTafsirFontSize => 'ਅਨੁਵਾਦ ਅਤੇ ਤਫਸੀਰ ਫੌਂਟ ਸਾਈਜ਼';

  @override
  String get quranAyah => 'ਕੁਰਾਨ ਆਇਤ';

  @override
  String get topToolbar => 'ਟਾਪ ਟੂਲਬਾਰ';

  @override
  String get keepOpenWordByWord => 'ਸ਼ਬਦ ਨਾਲ ਸ਼ਬਦ ਖੁੱਲ੍ਹਾ ਰੱਖੋ';

  @override
  String get wordByWordHighlight => 'ਸ਼ਬਦ ਨਾਲ ਸ਼ਬਦ ਹਾਈਲਾਈਟ';

  @override
  String get quranScriptSettings => 'ਕੁਰਾਨ ਸਕ੍ਰਿਪਟ ਸੈਟਿੰਗਾਂ';

  @override
  String surahName(String nameSimple) {
    return '$nameSimple';
  }

  @override
  String get pageNumber => 'ਸਫ਼ਾ: ';

  @override
  String get quranResources => 'ਕੁਰਾਨ ਸਰੋਤ';

  @override
  String alreadySelected(String name) {
    return 'ਭਾਸ਼ਾ \'$name\' ਪਹਿਲਾਂ ਹੀ ਚੁਣੀ ਗਈ ਹੈ।';
  }

  @override
  String get unableToGetCompassData => 'ਕੰਪਾਸ ਡਾਟਾ ਲੈਣ ਵਿੱਚ ਅਸਮਰੱਥ';

  @override
  String get deviceDoesNotHaveSensors => 'ਡਿਵਾਈਸ ਵਿੱਚ ਸੈਂਸਰ ਨਹੀਂ ਹਨ!';

  @override
  String get north => 'ਉੱਤਰ';

  @override
  String get east => 'ਪੂਰਬ';

  @override
  String get south => 'ਦੱਖਣ';

  @override
  String get west => 'ਪੱਛਮ';

  @override
  String get address => 'ਪਤਾ: ';

  @override
  String get change => 'ਬਦਲੋ';

  @override
  String get calculationMethod => 'ਗਣਨਾ ਵਿਧੀ: ';

  @override
  String get downloadPrayerTime => 'ਨਮਾਜ਼ ਸਮਾਂ ਡਾਊਨਲੋਡ ਕਰੋ';

  @override
  String get calculationMethodsListEmpty => 'ਗਣਨਾ ਵਿਧੀਆਂ ਦੀ ਸੂਚੀ ਖਾਲੀ ਹੈ।';

  @override
  String get noCalculationMethodWithLocationData =>
      'ਸਥਾਨ ਡਾਟਾ ਨਾਲ ਕੋਈ ਗਣਨਾ ਵਿਧੀ ਨਹੀਂ ਮਿਲੀ।';

  @override
  String get prayerSettings => 'ਨਮਾਜ਼ ਸੈਟਿੰਗਾਂ';

  @override
  String get reminderSettings => 'ਰਿਮਾਈਂਡਰ ਸੈਟਿੰਗਾਂ';

  @override
  String get adjustReminderTime => 'ਰਿਮਾਈਂਡਰ ਸਮਾਂ ਅਡਜੱਸਟ ਕਰੋ';

  @override
  String get enforceAlarmSound => 'ਅਲਾਰਮ ਦੀ ਆਵਾਜ਼ ਨੂੰ ਲਾਗੂ ਕਰੋ';

  @override
  String get enforceAlarmSoundDescription =>
      'ਜੇ ਚਾਲੂ ਕੀਤਾ ਗਿਆ, ਤਾਂ ਇਹ ਫੀਚਰ ਅਲਾਰਮ ਨੂੰ ਇੱਥੇ ਸੈੱਟ ਵਾਲੀ ਵਾਲੀਊਮ ਤੇ ਚਲਾਏਗਾ, ਭਾਵੇਂ ਤੁਹਾਡੇ ਫੋਨ ਦੀ ਆਵਾਜ਼ ਘੱਟ ਹੋਵੇ। ਇਹ ਯਕੀਨੀ ਬਣਾਉਂਦਾ ਹੈ ਕਿ ਤੁਸੀਂ ਘੱਟ ਫੋਨ ਵਾਲੀਊਮ ਕਰਕੇ ਅਲਾਰਮ ਨੂੰ ਮਿਸ ਨਾ ਕਰੋ।';

  @override
  String get volume => 'ਵਾਲੀਊਮ';

  @override
  String get atPrayerTime => 'ਨਮਾਜ਼ ਸਮੇਂ ਤੇ';

  @override
  String minBefore(int minutes) {
    return '$minutes ਮਿੰਟ ਪਹਿਲਾਂ';
  }

  @override
  String minAfter(int minutes) {
    return '$minutes ਮਿੰਟ ਬਾਅਦ';
  }

  @override
  String prayerTimeIsAt(String prayerName, String prayerTime) {
    return '$prayerName $prayerTime ਤੇ ਹੈ';
  }

  @override
  String itsTimeOf(String prayerName) {
    return '$prayerName ਦਾ ਸਮਾਂ ਹੈ';
  }

  @override
  String get stopTheAdhan => 'ਅਜ਼ਾਨ ਰੋਕੋ';

  @override
  String dateFoundEmpty(String date) {
    return '$date ਖਾਲੀ ਮਿਲੀ';
  }

  @override
  String get today => 'ਅੱਜ';

  @override
  String get left => 'ਬਾਕੀ';

  @override
  String reminderAdded(String prayerName) {
    return '$prayerName ਲਈ ਰਿਮਾਈਂਡਰ ਜੋੜਿਆ ਗਿਆ';
  }

  @override
  String get allowNotificationPermission =>
      'ਇਸ ਫੀਚਰ ਨੂੰ ਵਰਤਣ ਲਈ ਨੋਟੀਫਿਕੇਸ਼ਨ ਪਰਮਿਸ਼ਨ ਨੂੰ ਮਨਜ਼ੂਰ ਕਰੋ';

  @override
  String reminderRemoved(String prayerName) {
    return '$prayerName ਲਈ ਰਿਮਾਈਂਡਰ ਹਟਾਇਆ ਗਿਆ';
  }

  @override
  String get getPrayerTimesAndQibla => 'ਨਮਾਜ਼ ਸਮਾਂ ਅਤੇ ਕਿਬਲਾ ਲਵੋ';

  @override
  String get getPrayerTimesAndQiblaDescription =>
      'ਕਿਸੇ ਵੀ ਦਿੱਤੇ ਸਥਾਨ ਲਈ ਨਮਾਜ਼ ਸਮਾਂ ਅਤੇ ਕਿਬਲਾ ਗਣਨਾ ਕਰੋ।';

  @override
  String get getFromGPS => 'ਜੀਪੀਐੱਸ ਤੋਂ ਲਵੋ';

  @override
  String get or => 'ਜਾਂ';

  @override
  String get selectYourCity => 'ਆਪਣਾ ਸ਼ਹਿਰ ਚੁਣੋ';

  @override
  String get noteAboutGPS =>
      'ਨੋਟ: ਜੇ ਤੁਸੀਂ ਜੀਪੀਐੱਸ ਨੂੰ ਵਰਤਣਾ ਨਹੀਂ ਚਾਹੁੰਦੇ ਜਾਂ ਸੁਰੱਖਿਅਤ ਨਹੀਂ ਮਹਿਸੂਸ ਕਰਦੇ, ਤਾਂ ਤੁਸੀਂ ਆਪਣਾ ਸ਼ਹਿਰ ਚੁਣ ਸਕਦੇ ਹੋ।';

  @override
  String get downloadingLocationResources => 'ਸਥਾਨ ਸਰੋਤ ਡਾਊਨਲੋਡ ਕਰ ਰਿਹਾ ਹੈ...';

  @override
  String get somethingWentWrong => 'ਕੁਝ ਗਲਤ ਹੋ ਗਿਆ';

  @override
  String get selectYourCountry => 'ਆਪਣਾ ਦੇਸ਼ ਚੁਣੋ';

  @override
  String get searchForACountry => 'ਦੇਸ਼ ਖੋਜੋ';

  @override
  String get selectYourAdministrator => 'ਆਪਣਾ ਪ੍ਰਬੰਧਕੀ ਖੇਤਰ ਚੁਣੋ';

  @override
  String get searchForAnAdministrator => 'ਪ੍ਰਬੰਧਕੀ ਖੇਤਰ ਖੋਜੋ';

  @override
  String get searchForACity => 'ਸ਼ਹਿਰ ਖੋਜੋ';

  @override
  String get pleaseEnableLocationService => 'ਕਿਰਪਾ ਕਰਕੇ ਸਥਾਨ ਸੇਵਾ ਚਾਲੂ ਕਰੋ';

  @override
  String get donateUs => 'ਸਾਨੂੰ ਦਾਨ ਕਰੋ';

  @override
  String get underDevelopment => 'ਵਿਕਾਸ ਅਧੀਨ';

  @override
  String get versionLoading => 'ਲੋਡਿੰਗ...';

  @override
  String get alQuran => 'ਅਲ ਕੁਰਾਨ';

  @override
  String get mainMenu => 'ਮੁੱਖ ਮੀਨੂੰ';

  @override
  String get notes => 'ਨੋਟਸ';

  @override
  String get pinned => 'ਪਿੰਨ ਕੀਤੇ';

  @override
  String get jumpToAyah => 'ਆਇਤ ਵੱਲ ਜਾਓ';

  @override
  String get shareMultipleAyah => 'ਕਈ ਆਇਤਾਂ ਸਾਂਝੀਆਂ ਕਰੋ';

  @override
  String get shareThisApp => 'ਇਸ ਐਪ ਨੂੰ ਸਾਂਝਾ ਕਰੋ';

  @override
  String get giveRating => 'ਰੇਟਿੰਗ ਦਿਓ';

  @override
  String get bugReport => 'ਬੱਗ ਰਿਪੋਰਟ';

  @override
  String get privacyPolicy => 'ਪ੍ਰਾਈਵੇਸੀ ਪਾਲਿਸੀ';

  @override
  String get aboutTheApp => 'ਐਪ ਬਾਰੇ';

  @override
  String get resetTheApp => 'ਐਪ ਰੀਸੈੱਟ ਕਰੋ';

  @override
  String get resetAppWarningTitle => 'ਐਪ ਡਾਟਾ ਰੀਸੈੱਟ ਕਰੋ';

  @override
  String get resetAppWarningMessage =>
      'ਕੀ ਤੁਸੀਂ ਐਪ ਨੂੰ ਰੀਸੈੱਟ ਕਰਨਾ ਚਾਹੁੰਦੇ ਹੋ? ਤੁਹਾਡਾ ਸਾਰਾ ਡਾਟਾ ਗੁਆਚ ਜਾਵੇਗਾ, ਅਤੇ ਤੁਹਾਨੂੰ ਐਪ ਨੂੰ ਸ਼ੁਰੂ ਤੋਂ ਸੈੱਟ ਅੱਪ ਕਰਨਾ ਪਵੇਗਾ।';

  @override
  String get cancel => 'ਰੱਦ ਕਰੋ';

  @override
  String get reset => 'ਰੀਸੈੱਟ';

  @override
  String get shareAppSubject => 'ਇਸ ਅਲ ਕੁਰਾਨ ਐਪ ਨੂੰ ਵੇਖੋ!';

  @override
  String shareAppBody(String appLink) {
    return 'ਅੱਸਲਾਮੁ ਅਲੈਕੁਮ! ਰੋਜ਼ਾਨਾ ਪੜ੍ਹਨ ਅਤੇ ਵਿਚਾਰ ਲਈ ਇਸ ਅਲ ਕੁਰਾਨ ਐਪ ਨੂੰ ਵੇਖੋ। ਇਹ ਅੱਲ੍ਹਾ ਦੇ ਸ਼ਬਦਾਂ ਨਾਲ ਜੁੜਨ ਵਿੱਚ ਮਦਦ ਕਰਦੀ ਹੈ। ਇੱਥੇ ਡਾਊਨਲੋਡ ਕਰੋ: $appLink';
  }

  @override
  String get openDrawerTooltip => 'ਡ੍ਰਾਅਰ ਖੋਲ੍ਹੋ';

  @override
  String get quran => 'ਕੁਰਾਨ';

  @override
  String get prayer => 'ਨਮਾਜ਼';

  @override
  String get qibla => 'ਕਿਬਲਾ';

  @override
  String get audio => 'ਆਡੀਓ';

  @override
  String get surah => 'ਸੂਰਹ';

  @override
  String get pages => 'ਸਫ਼ੇ';

  @override
  String get note => 'ਨੋਟ:';

  @override
  String get linkedAyahs => 'ਲਿੰਕ ਕੀਤੀਆਂ ਆਇਤਾਂ:';

  @override
  String get emptyNoteCollection =>
      'ਇਹ ਨੋਟ ਕਲੈਕਸ਼ਨ ਖਾਲੀ ਹੈ।\nਇੱਥੇ ਵੇਖਣ ਲਈ ਕੁਝ ਨੋਟ ਜੋੜੋ।';

  @override
  String get emptyPinnedCollection =>
      'ਇਸ ਕਲੈਕਸ਼ਨ ਵਿੱਚ ਅਜੇ ਕੋਈ ਆਇਤ ਪਿੰਨ ਨਹੀਂ ਕੀਤੀ।\nਇੱਥੇ ਵੇਖਣ ਲਈ ਆਇਤਾਂ ਪਿੰਨ ਕਰੋ।';

  @override
  String get noContentAvailable => 'ਕੋਈ ਸਮੱਗਰੀ ਉਪਲਬਧ ਨਹੀਂ।';

  @override
  String failedToLoadCollections(String error) {
    return 'ਕਲੈਕਸ਼ਨ ਲੋਡ ਕਰਨ ਵਿੱਚ ਅਸਫਲ: $error';
  }

  @override
  String searchByCollectionName(String collectionType) {
    return '$collectionType ਨਾਮ ਨਾਲ ਖੋਜੋ...';
  }

  @override
  String get sortBy => 'ਸੌਰਟ ਕਰੋ';

  @override
  String noCollectionAddedYet(String collectionType) {
    return 'ਅਜੇ ਕੋਈ $collectionType ਨਹੀਂ ਜੋੜਿਆ ਗਿਆ';
  }

  @override
  String pinnedItemsCount(int count) {
    return '$count ਪਿੰਨ ਕੀਤੇ ਆਈਟਮ';
  }

  @override
  String notesCount(int count) {
    return '$count ਨੋਟਸ';
  }

  @override
  String get emptyNameNotAllowed => 'ਖਾਲੀ ਨਾਮ ਮਨਜ਼ੂਰ ਨਹੀਂ';

  @override
  String updatedTo(String collectionName) {
    return '$collectionName ਵਿੱਚ ਅਪਡੇਟ ਕੀਤਾ ਗਿਆ';
  }

  @override
  String get changeName => 'ਨਾਮ ਬਦਲੋ';

  @override
  String get changeColor => 'ਰੰਗ ਬਦਲੋ';

  @override
  String get colorUpdated => 'ਰੰਗ ਅਪਡੇਟ ਕੀਤਾ ਗਿਆ';

  @override
  String collectionDeleted(String collectionName) {
    return '$collectionName ਮਿਟਾਇਆ ਗਿਆ';
  }

  @override
  String get delete => 'ਮਿਟਾਓ';

  @override
  String get save => 'ਸੇਵ';

  @override
  String get collectionNameCannotBeEmpty => 'ਕਲੈਕਸ਼ਨ ਨਾਮ ਖਾਲੀ ਨਹੀਂ ਹੋ ਸਕਦਾ।';

  @override
  String get addedNewCollection => 'ਨਵੀਂ ਕਲੈਕਸ਼ਨ ਜੋੜੀ ਗਈ';

  @override
  String ayahCount(int count) {
    return '$count ਆਇਤ';
  }

  @override
  String get byNameAtoZ => 'ਨਾਮ A-Z';

  @override
  String get byNameZtoA => 'ਨਾਮ Z-A';

  @override
  String get byElementNumberAscending => 'ਐਲੀਮੈਂਟ ਨੰਬਰ ਵਧਦਾ';

  @override
  String get byElementNumberDescending => 'ਐਲੀਮੈਂਟ ਨੰਬਰ ਘਟਦਾ';

  @override
  String get byUpdateDateAscending => 'ਅਪਡੇਟ ਮਿਤੀ ਵਧਦੀ';

  @override
  String get byUpdateDateDescending => 'ਅਪਡੇਟ ਮਿਤੀ ਘਟਦੀ';

  @override
  String get byCreateDateAscending => 'ਬਣਾਉਣ ਮਿਤੀ ਵਧਦੀ';

  @override
  String get byCreateDateDescending => 'ਬਣਾਉਣ ਮਿਤੀ ਘਟਦੀ';

  @override
  String get translationNotFound => 'ਅਨੁਵਾਦ ਨਹੀਂ ਮਿਲਿਆ';

  @override
  String get translationTitle => 'ਅਨੁਵਾਦ:';

  @override
  String get footNoteTitle => 'ਫੁਟ ਨੋਟ:';

  @override
  String get wordByWordTranslation => 'ਸ਼ਬਦ ਨਾਲ ਸ਼ਬਦ ਅਨੁਵਾਦ:';

  @override
  String get tafsirButton => 'ਤਫਸੀਰ';

  @override
  String get shareButton => 'ਸਾਂਝਾ ਕਰੋ';

  @override
  String get addNoteButton => 'ਨੋਟ ਜੋੜੋ';

  @override
  String get pinToCollectionButton => 'ਕਲੈਕਸ਼ਨ ਵਿੱਚ ਪਿੰਨ ਕਰੋ';

  @override
  String get shareAsText => 'ਟੈਕਸਟ ਵਜੋਂ ਸਾਂਝਾ ਕਰੋ';

  @override
  String get copiedWithTafsir => 'ਤਫਸੀਰ ਨਾਲ ਕਾਪੀ ਕੀਤਾ ਗਿਆ';

  @override
  String get shareAsImage => 'ਚਿੱਤਰ ਵਜੋਂ ਸਾਂਝਾ ਕਰੋ';

  @override
  String get shareWithTafsir => 'ਤਫਸੀਰ ਨਾਲ ਸਾਂਝਾ ਕਰੋ';

  @override
  String get notFound => 'ਨਹੀਂ ਮਿਲਿਆ';

  @override
  String get noteContentCannotBeEmpty => 'ਨੋਟ ਸਮੱਗਰੀ ਖਾਲੀ ਨਹੀਂ ਹੋ ਸਕਦੀ।';

  @override
  String get noteSavedSuccessfully => 'ਨੋਟ ਸਫਲਤਾਪੂਰਵਕ ਸੇਵ ਕੀਤਾ ਗਿਆ!';

  @override
  String get selectCollections => 'ਕਲੈਕਸ਼ਨ ਚੁਣੋ';

  @override
  String get addNote => 'ਨੋਟ ਜੋੜੋ';

  @override
  String get writeCollectionName => 'ਕਲੈਕਸ਼ਨ ਨਾਮ ਲਿਖੋ...';

  @override
  String get noCollectionsYetAddANewOne => 'ਅਜੇ ਕੋਈ ਕਲੈਕਸ਼ਨ ਨਹੀਂ। ਨਵੀਂ ਜੋੜੋ!';

  @override
  String get pleaseWriteYourNoteFirst => 'ਕਿਰਪਾ ਕਰਕੇ ਪਹਿਲਾਂ ਆਪਣਾ ਨੋਟ ਲਿਖੋ।';

  @override
  String get noCollectionSelected => 'ਕੋਈ ਕਲੈਕਸ਼ਨ ਚੁਣੀ ਨਹੀਂ ਗਈ';

  @override
  String get saveNote => 'ਨੋਟ ਸੇਵ ਕਰੋ';

  @override
  String get nextSelectCollections => 'ਅਗਲਾ: ਕਲੈਕਸ਼ਨ ਚੁਣੋ';

  @override
  String get addToPinned => 'ਪਿੰਨ ਵਿੱਚ ਜੋੜੋ';

  @override
  String get pinnedSavedSuccessfully => 'ਪਿੰਨ ਸਫਲਤਾਪੂਰਵਕ ਸੇਵ ਕੀਤਾ ਗਿਆ!';

  @override
  String get savePinned => 'ਪਿੰਨ ਸੇਵ ਕਰੋ';

  @override
  String get closeAudioController => 'ਆਡੀਓ ਕੰਟਰੋਲਰ ਬੰਦ ਕਰੋ';

  @override
  String get previous => 'ਪਿਛਲਾ';

  @override
  String get rewind => 'ਰੀਵਾਈਂਡ';

  @override
  String get fastForward => 'ਫਾਸਟ ਫਾਰਵਰਡ';

  @override
  String get playNextAyah => 'ਅਗਲੀ ਆਇਤ ਚਲਾਓ';

  @override
  String get repeat => 'ਦੁਹਰਾਓ';

  @override
  String get playAsPlaylist => 'ਪਲੇਲਿਸਟ ਵਜੋਂ ਚਲਾਓ';

  @override
  String style(String style) {
    return 'ਸਟਾਈਲ: $style';
  }

  @override
  String get stopAndClose => 'ਰੋਕੋ ਅਤੇ ਬੰਦ ਕਰੋ';

  @override
  String get play => 'ਚਲਾਓ';

  @override
  String get pause => 'ਰੋਕੋ';

  @override
  String get selectReciter => 'ਕਾਰੀ ਚੁਣੋ';

  @override
  String source(String source) {
    return 'ਸਰੋਤ: $source';
  }

  @override
  String get newText => 'ਨਵਾਂ';

  @override
  String get more => 'ਹੋਰ: ';

  @override
  String get cacheNotFound => 'ਕੈਸ਼ ਨਹੀਂ ਮਿਲੀ';

  @override
  String get cacheSize => 'ਕੈਸ਼ ਸਾਈਜ਼';

  @override
  String error(String error) {
    return 'ਗਲਤੀ: $error';
  }

  @override
  String get clean => 'ਸਾਫ਼ ਕਰੋ';

  @override
  String get lastModified => 'ਆਖਰੀ ਸੰਸ਼ੋਧਿਤ';

  @override
  String get oneYearAgo => '1 ਸਾਲ ਪਹਿਲਾਂ';

  @override
  String monthsAgo(String number) {
    return '$number ਮਹੀਨੇ ਪਹਿਲਾਂ';
  }

  @override
  String weeksAgo(String number) {
    return '$number ਹਫ਼ਤੇ ਪਹਿਲਾਂ';
  }

  @override
  String daysAgo(String number) {
    return '$number ਦਿਨ ਪਹਿਲਾਂ';
  }

  @override
  String hoursAgo(int hour) {
    return '$hour ਘੰਟੇ ਪਹਿਲਾਂ';
  }

  @override
  String get aboutAlQuran => 'ਅਲ ਕੁਰਾਨ ਬਾਰੇ';

  @override
  String get appFullName => 'ਅਲ ਕੁਰਾਨ (ਤਫਸੀਰ, ਨਮਾਜ਼, ਕਿਬਲਾ, ਆਡੀਓ)';

  @override
  String get appDescription =>
      'ਐਂਡਰਾਇਡ, ਆਈਓਐੱਸ, ਮੈਕਓਐੱਸ, ਵੈੱਬ, ਲਿਨਕਸ ਅਤੇ ਵਿੰਡੋਜ਼ ਲਈ ਇੱਕ ਵਿਆਪਕ ਇਸਲਾਮੀ ਐਪਲੀਕੇਸ਼ਨ, ਜੋ ਕੁਰਾਨ ਪੜ੍ਹਨ ਨਾਲ ਤਫਸੀਰ ਅਤੇ ਕਈ ਅਨੁਵਾਦਾਂ (ਸ਼ਬਦ ਨਾਲ ਸ਼ਬਦ ਸਮੇਤ), ਵਿਸ਼ਵ ਵਿਆਪੀ ਨਮਾਜ਼ ਸਮਾਂ ਨਾਲ ਨੋਟੀਫਿਕੇਸ਼ਨਾਂ, ਕਿਬਲਾ ਕੰਪਾਸ, ਅਤੇ ਸਿੰਕ੍ਰੋਨਾਈਜ਼ਡ ਸ਼ਬਦ ਨਾਲ ਸ਼ਬਦ ਆਡੀਓ ਤਲਾਵਤ ਪ੍ਰਦਾਨ ਕਰਦੀ ਹੈ।';

  @override
  String get dataSourcesNote =>
      'ਨੋਟ: ਕੁਰਾਨ ਟੈਕਸਟ, ਤਫਸੀਰ, ਅਨੁਵਾਦ ਅਤੇ ਆਡੀਓ ਸਰੋਤ ਕੁਰਾਨ.ਕਾਮ, ਏਵਰੀਆਯਾਹ.ਕਾਮ ਅਤੇ ਹੋਰ ਪ੍ਰਮਾਣਿਤ ਓਪਨ ਸਰੋਤਾਂ ਤੋਂ ਲਏ ਗਏ ਹਨ।';

  @override
  String get adFreePromise =>
      'ਇਹ ਐਪ ਅੱਲ੍ਹਾ ਦੀ ਖੁਸ਼ੀ ਲਈ ਬਣਾਈ ਗਈ ਹੈ। ਇਸ ਲਈ, ਇਹ ਪੂਰੀ ਤਰ੍ਹਾਂ ਵਿਗਿਆਪਨ-ਮੁਕਤ ਹੈ ਅਤੇ ਹਮੇਸ਼ਾ ਰਹੇਗੀ।';

  @override
  String get coreFeatures => 'ਮੁੱਖ ਫੀਚਰਾਂ';

  @override
  String get coreFeaturesDescription =>
      'ਅਲ ਕੁਰਾਨ v3 ਨੂੰ ਤੁਹਾਡੀ ਰੋਜ਼ਾਨਾ ਇਸਲਾਮੀ ਅਭਿਆਸਾਂ ਲਈ ਇੱਕ ਅਨਿੱਖੜਵਾਂ ਔਜ਼ਾਰ ਬਣਾਉਣ ਵਾਲੀਆਂ ਮੁੱਖ ਵਿਸ਼ੇਸ਼ਤਾਵਾਂ ਦੀ ਪੜਚੋਲ ਕਰੋ:';

  @override
  String get prayerTimesTitle => 'ਨਮਾਜ਼ ਸਮਾਂ ਅਤੇ ਅਲਰਟਸ';

  @override
  String get prayerTimesDescription =>
      'ਕਿਸੇ ਵੀ ਸਥਾਨ ਲਈ ਵੱਖ ਵੱਖ ਗਣਨਾ ਵਿਧੀਆਂ ਵਰਤ ਕੇ ਸਹੀ ਨਮਾਜ਼ ਸਮਾਂ। ਅਜ਼ਾਨ ਨੋਟੀਫਿਕੇਸ਼ਨਾਂ ਨਾਲ ਰਿਮਾਈਂਡਰ ਸੈੱਟ ਕਰੋ।';

  @override
  String get qiblaDirectionTitle => 'ਕਿਬਲਾ ਦਿਸ਼ਾ';

  @override
  String get qiblaDirectionDescription =>
      'ਸਾਫ਼ ਅਤੇ ਸਹੀ ਕੰਪਾਸ ਵਿਊ ਨਾਲ ਕਿਬਲਾ ਦਿਸ਼ਾ ਆਸਾਨੀ ਨਾਲ ਲੱਭੋ।';

  @override
  String get translationTafsirTitle => 'ਕੁਰਾਨ ਅਨੁਵਾਦ ਅਤੇ ਤਫਸੀਰ';

  @override
  String get translationTafsirDescription =>
      '69 ਭਾਸ਼ਾਵਾਂ ਵਿੱਚ 120+ ਅਨੁਵਾਦ ਕਿਤਾਬਾਂ (ਸ਼ਬਦ ਨਾਲ ਸ਼ਬਦ ਸਮੇਤ), ਅਤੇ 30+ ਤਫਸੀਰ ਕਿਤਾਬਾਂ ਤੱਕ ਪਹੁੰਚ।';

  @override
  String get wordByWordAudioTitle => 'ਸ਼ਬਦ ਨਾਲ ਸ਼ਬਦ ਆਡੀਓ ਅਤੇ ਹਾਈਲਾਈਟਿੰਗ';

  @override
  String get wordByWordAudioDescription =>
      'ਇੱਕ ਡੂੰਘੀ ਸਿੱਖਣ ਅਨੁਭਵ ਲਈ ਸਿੰਕ੍ਰੋਨਾਈਜ਼ਡ ਸ਼ਬਦ ਨਾਲ ਸ਼ਬਦ ਆਡੀਓ ਤਲਾਵਤ ਅਤੇ ਹਾਈਲਾਈਟਿੰਗ ਨਾਲ ਨਾਲ ਚੱਲੋ।';

  @override
  String get ayahAudioRecitationTitle => 'ਆਇਤ ਆਡੀਓ ਤਲਾਵਤ';

  @override
  String get ayahAudioRecitationDescription =>
      '40+ ਪ੍ਰਸਿੱਧ ਰੈਸਾਈਟਰਾਂ ਤੋਂ ਪੂਰੀ ਆਇਤ ਤਲਾਵਤਾਂ ਸੁਣੋ।';

  @override
  String get notesCloudBackupTitle => 'ਨੋਟਸ ਨਾਲ ਕਲਾਊਡ ਬੈਕਅੱਪ';

  @override
  String get notesCloudBackupDescription =>
      'ਨਿੱਜੀ ਨੋਟਸ ਅਤੇ ਵਿਚਾਰ ਸੇਵ ਕਰੋ, ਕਲਾਊਡ ਵਿੱਚ ਸੁਰੱਖਿਅਤ ਬੈਕਅੱਪ (ਫੀਚਰ ਵਿਕਾਸ ਅਧੀਨ/ਜਲਦੀ ਆ ਰਿਹਾ ਹੈ)।';

  @override
  String get crossPlatformSupportTitle => 'ਕਰਾਸ-ਪਲੇਟਫਾਰਮ ਸਪੋਰਟ';

  @override
  String get crossPlatformSupportDescription =>
      'ਐਂਡਰਾਇਡ, ਵੈੱਬ, ਲਿਨਕਸ ਅਤੇ ਵਿੰਡੋਜ਼ ਤੇ ਸਪੋਰਟ ਕੀਤਾ ਗਿਆ।';

  @override
  String get backgroundAudioPlaybackTitle => 'ਬੈਕਗ੍ਰਾਊਂਡ ਆਡੀਓ ਪਲੇਬੈਕ';

  @override
  String get backgroundAudioPlaybackDescription =>
      'ਐਪ ਬੈਕਗ੍ਰਾਊਂਡ ਵਿੱਚ ਹੋਣ ਤੇ ਵੀ ਕੁਰਾਨ ਤਲਾਵਤ ਸੁਣਨਾ ਜਾਰੀ ਰੱਖੋ।';

  @override
  String get audioDataCachingTitle => 'ਆਡੀਓ ਅਤੇ ਡਾਟਾ ਕੈਸ਼ਿੰਗ';

  @override
  String get audioDataCachingDescription =>
      'ਮਜ਼ਬੂਤ ਆਡੀਓ ਅਤੇ ਕੁਰਾਨ ਡਾਟਾ ਕੈਸ਼ਿੰਗ ਨਾਲ ਬਿਹਤਰ ਪਲੇਬੈਕ ਅਤੇ ਆਫਲਾਈਨ ਸਮਰੱਥਾਵਾਂ।';

  @override
  String get minimalisticInterfaceTitle => 'ਮਿਨੀਮਲਿਸਟਿਕ ਅਤੇ ਸਾਫ਼ ਇੰਟਰਫੇਸ';

  @override
  String get minimalisticInterfaceDescription =>
      'ਯੂਜ਼ਰ ਅਨੁਭਵ ਅਤੇ ਪੜ੍ਹਨਯੋਗਤਾ ਤੇ ਧਿਆਨ ਨਾਲ ਆਸਾਨ ਨੈਵੀਗੇਸ਼ਨ ਇੰਟਰਫੇਸ।';

  @override
  String get optimizedPerformanceTitle => 'ਅਨੁਕੂਲਿਤ ਪ੍ਰਦਰਸ਼ਨ ਅਤੇ ਸਾਈਜ਼';

  @override
  String get optimizedPerformanceDescription =>
      'ਇੱਕ ਫੀਚਰ-ਰਿਚ ਐਪਲੀਕੇਸ਼ਨ ਜੋ ਹਲਕੀ ਅਤੇ ਪ੍ਰਦਰਸ਼ਨਸ਼ੀਲ ਬਣਾਈ ਗਈ ਹੈ।';

  @override
  String get languageSupport => 'ਭਾਸ਼ਾ ਸਪੋਰਟ';

  @override
  String get languageSupportDescription =>
      'ਇਹ ਐਪਲੀਕੇਸ਼ਨ ਵਿਸ਼ਵ ਵਿਆਪੀ ਦਰਸ਼ਕਾਂ ਲਈ ਪਹੁੰਚਯੋਗ ਬਣਾਈ ਗਈ ਹੈ ਜਿਸ ਵਿੱਚ ਹੇਠ ਲਿਖੀਆਂ ਭਾਸ਼ਾਵਾਂ ਲਈ ਸਪੋਰਟ ਹੈ (ਅਤੇ ਹੋਰ ਨਿਰੰਤਰ ਜੋੜੀਆਂ ਜਾ ਰਹੀਆਂ ਹਨ):';

  @override
  String get technologyAndResources => 'ਤਕਨਾਲੋਜੀ ਅਤੇ ਸਰੋਤ';

  @override
  String get technologyAndResourcesDescription =>
      'ਇਹ ਐਪ ਅੱਤ ਅਧੁਨਿਕ ਤਕਨਾਲੋਜੀਆਂ ਅਤੇ ਭਰੋਸੇਯੋਗ ਸਰੋਤਾਂ ਨਾਲ ਬਣਾਈ ਗਈ ਹੈ:';

  @override
  String get flutterFrameworkTitle => 'ਫਲੱਟਰ ਫਰੇਮਵਰਕ';

  @override
  String get flutterFrameworkDescription =>
      'ਫਲੱਟਰ ਨਾਲ ਬਣਾਈ ਗਈ ਇੱਕ ਸੁੰਦਰ, ਨੇਟਿਵਲੀ ਕੰਪਾਇਲਡ, ਮਲਟੀ-ਪਲੇਟਫਾਰਮ ਅਨੁਭਵ ਲਈ ਇੱਕ ਸਿੰਗਲ ਕੋਡਬੇਸ ਤੋਂ।';

  @override
  String get advancedAudioEngineTitle => 'ਅਡਵਾਂਸਡ ਆਡੀਓ ਇੰਜਣ';

  @override
  String get advancedAudioEngineDescription =>
      'ਜਸਟ_ਆਡੀਓ ਅਤੇ ਜਸਟ_ਆਡੀਓ_ਬੈਕਗ੍ਰਾਊਂਡ ਫਲੱਟਰ ਪੈਕੇਜਾਂ ਨਾਲ ਸੰਚਾਲਿਤ ਮਜ਼ਬੂਤ ਆਡੀਓ ਪਲੇਬੈਕ ਅਤੇ ਕੰਟਰੋਲ ਲਈ।';

  @override
  String get reliableQuranDataTitle => 'ਭਰੋਸੇਯੋਗ ਕੁਰਾਨ ਡਾਟਾ';

  @override
  String get reliableQuranDataDescription =>
      'ਅਲ ਕੁਰਾਨ ਟੈਕਸਟ, ਅਨੁਵਾਦ, ਤਫਸੀਰ ਅਤੇ ਆਡੀਓ ਪ੍ਰਮਾਣਿਤ ਓਪਨ ਏਪੀਆਈ ਅਤੇ ਡੇਟਾਬੇਸ ਜਿਵੇਂ ਕੁਰਾਨ.ਕਾਮ ਅਤੇ ਏਵਰੀਆਯਾਹ.ਕਾਮ ਤੋਂ ਲਏ ਗਏ ਹਨ।';

  @override
  String get prayerTimeEngineTitle => 'ਨਮਾਜ਼ ਸਮਾਂ ਇੰਜਣ';

  @override
  String get prayerTimeEngineDescription =>
      'ਸਹੀ ਨਮਾਜ਼ ਸਮਾਂ ਲਈ ਸਥਾਪਿਤ ਗਣਨਾ ਵਿਧੀਆਂ ਵਰਤਦਾ ਹੈ। ਨੋਟੀਫਿਕੇਸ਼ਨਾਂ ਫਲੱਟਰ_ਲੋਕਲ_ਨੋਟੀਫਿਕੇਸ਼ਨਾਂ ਅਤੇ ਬੈਕਗ੍ਰਾਊਂਡ ਟਾਸਕਾਂ ਨਾਲ ਸੰਭਾਲੀਆਂ ਜਾਂਦੀਆਂ ਹਨ।';

  @override
  String get crossPlatformSupport => 'ਕਰਾਸ ਪਲੇਟਫਾਰਮ ਸਪੋਰਟ';

  @override
  String get crossPlatformSupportDescription2 =>
      'ਵੱਖ ਵੱਖ ਪਲੇਟਫਾਰਮਾਂ ਤੇ ਸੀਮਲੈੱਸ ਪਹੁੰਚ ਦਾ ਆਨੰਦ ਲਓ:';

  @override
  String get android => 'ਐਂਡਰਾਇਡ';

  @override
  String get ios => 'ਆਈਓਐੱਸ';

  @override
  String get macos => 'ਮੈਕਓਐੱਸ';

  @override
  String get web => 'ਵੈੱਬ';

  @override
  String get linux => 'ਲਿਨਕਸ';

  @override
  String get windows => 'ਵਿੰਡੋਜ਼';

  @override
  String get ourLifetimePromise => 'ਸਾਡਾ ਜੀਵਨ ਭਰ ਦਾ ਵਾਅਦਾ';

  @override
  String get lifetimePromiseDescription =>
      'ਮੈਂ ਨਿੱਜੀ ਤੌਰ \'ਤੇ ਵਾਅਦਾ ਕਰਦਾ ਹਾਂ ਕਿ ਇੰਸ਼ਾ ਅੱਲ੍ਹਾ ਜ਼ਿੰਦਗੀ ਭਰ ਇਸ ਐਪ ਦੀ ਨਿਰੰਤਰ ਦੇਖਭਾਲ ਅਤੇ ਸੁਧਾਰ ਕਰਦਾ ਰਹਾਂਗਾ ਤਾਂ ਜੋ ਇਹ ਉਮਮਾ ਲਈ ਹਮੇਸ਼ਾ ਲਾਹੇਵੰਦ ਰਹੇ।';

  @override
  String get fajr => 'ਫਜਰ';

  @override
  String get sunrise => 'ਸੂਰਜ ਚੜ੍ਹਨਾ';

  @override
  String get noon => 'ਦੁਪਹਿਰ';

  @override
  String get dhuhr => 'ਜ਼ੋਹਰ';

  @override
  String get asr => 'ਅਸਰ';

  @override
  String get sunset => 'ਸੂਰਜ ਡੁੱਬਣਾ';

  @override
  String get maghrib => 'ਮਗਰਿਬ';

  @override
  String get isha => 'ਇਸ਼ਾ';

  @override
  String get midnight => 'ਅੱਧੀ ਰਾਤ';

  @override
  String get alarm => 'ਅਲਾਰਮ';

  @override
  String get notification => 'ਨੋਟੀਫਿਕੇਸ਼ਨ';

  @override
  String formattedAddress(
    String subAdministrativeArea,
    String administrativeArea,
    String country,
  ) {
    return '$subAdministrativeArea, $administrativeArea, $country';
  }

  @override
  String get quranScriptTajweed => 'ਤਜਵੀਦ';

  @override
  String get quranScriptUthmani => 'ਉਥਮਾਨੀ';

  @override
  String get quranScriptIndopak => 'ਇੰਡੋਪਾਕ';

  @override
  String get sajdaAyah => 'ਸਜਦਾ ਆਇਤ';

  @override
  String get required => 'ਲੋੜੀਂਦਾ';

  @override
  String get optional => 'ਵਿਕਲਪੀ';

  @override
  String get notificationScheduleWarning =>
      'ਨੋਟ: ਸ਼ੈਡਿਊਲਡ ਨੋਟੀਫਿਕੇਸ਼ਨ ਜਾਂ ਰਿਮਾਈਂਡਰ ਤੁਹਾਡੇ ਫੋਨ ਦੇ ਓਐੱਸ ਬੈਕਗ੍ਰਾਊਂਡ ਪ੍ਰੋਸੈੱਸ ਪਾਬੰਦੀਆਂ ਕਰਕੇ ਮਿਸ ਹੋ ਸਕਦੇ ਹਨ। ਉਦਾਹਰਣ ਵਜੋਂ: ਵੀਵੋ ਦਾ ਓਰਿਜਿਨ ਓਐੱਸ, ਸੈਮਸੰਗ ਦਾ ਵਨ ਯੂਆਈ, ਓਪੋ ਦਾ ਕਲਰਓਐੱਸ ਆਦਿ ਕਈ ਵਾਰ ਸ਼ੈਡਿਊਲਡ ਨੋਟੀਫਿਕੇਸ਼ਨ ਜਾਂ ਰਿਮਾਈਂਡਰ ਨੂੰ ਮਾਰ ਦਿੰਦੇ ਹਨ। ਕਿਰਪਾ ਕਰਕੇ ਆਪਣੇ ਓਐੱਸ ਸੈਟਿੰਗਾਂ ਨੂੰ ਚੈੱਕ ਕਰੋ ਤਾਂ ਜੋ ਐਪ ਨੂੰ ਬੈਕਗ੍ਰਾਊਂਡ ਪ੍ਰੋਸੈੱਸ ਤੋਂ ਪਾਬੰਦੀ ਨਾ ਲਗਾਈ ਜਾਵੇ।';

  @override
  String get scrollWithRecitation => 'ਤਲਾਵਤ ਨਾਲ ਸਕ੍ਰੌਲ ਕਰੋ';

  @override
  String get quickAccess => 'ਤੇਜ਼ ਪਹੁੰਚ';

  @override
  String get initiallyScrollAyah => 'ਸ਼ੁਰੂ ਵਿੱਚ ਆਇਤ ਵੱਲ ਸਕ੍ਰੌਲ ਕਰੋ';

  @override
  String get tajweedGuide => 'ਤਜਵੀਦ ਗਾਈਡ';

  @override
  String get scrollWithRecitationDesc =>
      'ਚਾਲੂ ਕੀਤੇ ਜਾਣ ਤੇ, ਕੁਰਾਨ ਆਇਤ ਆਡੀਓ ਤਲਾਵਤ ਨਾਲ ਸਿੰਕ ਵਿੱਚ ਆਪਣੇ ਆਪ ਸਕ੍ਰੌਲ ਕਰੇਗੀ।';

  @override
  String get configuration => 'ਕੌਂਫਿਗਰੇਸ਼ਨ';

  @override
  String get restoreFromBackup => 'ਬੈਕਅੱਪ ਤੋਂ ਰੀਸਟੋਰ ਕਰੋ';

  @override
  String get history => 'ਇਤਿਹਾਸ';

  @override
  String get search => 'ਖੋਜ';

  @override
  String get useAudioStream => 'ਆਡੀਓ ਸਟ੍ਰੀਮ ਵਰਤੋ';

  @override
  String get useAudioStreamDesc =>
      'ਡਾਊਨਲੋਡ ਕਰਨ ਦੀ ਬਜਾਏ ਇੰਟਰਨੈੱਟ ਤੋਂ ਸਿੱਧਾ ਆਡੀਓ ਸਟ੍ਰੀਮ ਕਰੋ।';

  @override
  String get notUseAudioStreamDesc =>
      'ਆਫਲਾਈਨ ਵਰਤੋਂ ਲਈ ਆਡੀਓ ਡਾਊਨਲੋਡ ਕਰੋ ਅਤੇ ਡਾਟਾ ਖਪਤ ਘਟਾਓ।';

  @override
  String get audioSettings => 'ਆਡੀਓ ਸੈਟਿੰਗਾਂ';

  @override
  String get playbackSpeed => 'ਪਲੇਬੈਕ ਸਪੀਡ';

  @override
  String get playbackSpeedDesc => 'ਕੁਰਾਨ ਤਲਾਵਤ ਦੀ ਸਪੀਡ ਅਡਜੱਸਟ ਕਰੋ।';

  @override
  String get waitForCurrentDownloadToFinish =>
      'ਕਿਰਪਾ ਕਰਕੇ ਮੌਜੂਦਾ ਡਾਊਨਲੋਡ ਪੂਰਾ ਹੋਣ ਦੀ ਉਡੀਕ ਕਰੋ।';

  @override
  String get areYouSure => 'ਕੀ ਤੁਸੀਂ ਯਕੀਨੀ ਹੋ?';

  @override
  String get checkYourInternetConnection => 'ਆਪਣਾ ਇੰਟਰਨੈੱਟ ਕਨੈਕਸ਼ਨ ਚੈੱਕ ਕਰੋ।';

  @override
  String audioDownloadAlert(int requiredDownload, int totalVersesCount) {
    return '$totalVersesCount ਆਇਤਾਂ ਵਿੱਚੋਂ $requiredDownload ਡਾਊਨਲੋਡ ਕਰਨ ਦੀ ਲੋੜ ਹੈ।';
  }

  @override
  String get download => 'ਡਾਊਨਲੋਡ';

  @override
  String get audioDownload => 'ਆਡੀਓ ਡਾਊਨਲੋਡ';

  @override
  String get am => 'ਸਵੇਰੇ';

  @override
  String get pm => 'ਸ਼ਾਮ ਨੂੰ';

  @override
  String get optimizingQuranScript => 'ਕੁਰਾਨ ਸਕ੍ਰਿਪਟ ਨੂੰ ਅਨੁਕੂਲਿਤ ਕਰ ਰਿਹਾ ਹੈ';

  @override
  String get supportOnGithub => 'GitHub \'ਤੇ ਸਮਰਥਨ';

  @override
  String get forbiddenSalatTimes => 'ਮਨਾਹੀ ਵਾਲੇ ਨਮਾਜ਼ ਦੇ ਸਮੇਂ';

  @override
  String get prayerTimes => 'ਨਮਾਜ਼ ਦੇ ਸਮੇਂ';

  @override
  String get hanafi => 'ਹਨਫੀ';

  @override
  String get shafie => 'ਸ਼ਫਈ';

  @override
  String get suhurEnd => 'ਸੁਹੁਰ ਸਮਾਪਤੀ';

  @override
  String get iftarStart => 'ਇਫਤਾਰ ਸ਼ੁਰੂ';

  @override
  String get tahajjudStart => 'ਤਹਜੁਦ ਸ਼ੁਰੂ';

  @override
  String get tahajjud => 'ਤਹਜੁਦ';

  @override
  String get dhuha => 'ਚਾਸ਼ਤ';

  @override
  String get indopakFont => 'ਇੰਡੋਪਾਕ ਫੋਂਟ';

  @override
  String get uthmaniFont => 'ਉਸਮਾਨੀ ਫੋਂਟ';

  @override
  String get close => 'ਬੰਦ ਕਰੋ';

  @override
  String get goToSettings => 'ਸੈਟਿੰਗਾਂ \'ਤੇ ਜਾਓ';

  @override
  String get scriptSettingsUpdated => 'ਸਕ੍ਰਿਪਟ ਸੈਟਿੰਗਾਂ ਅਪਡੇਟ ਕੀਤੀਆਂ ਗਈਆਂ';

  @override
  String get scriptSettingsUpdatedDescription =>
      'ਅਸੀਂ ਆਪਣੇ ਸਕ੍ਰਿਪਟ ਵਿਕਲਪਾਂ ਨੂੰ ਸਰਲ ਬਣਾਇਆ ਹੈ ਅਤੇ ਹੋਰ ਫੋਂਟ ਸ਼ਾਮਲ ਕੀਤੇ ਹਨ।';

  @override
  String get enterPageNumber => '1 ਤੋਂ 604 ਦੇ ਵਿਚਕਾਰ ਇੱਕ ਪੰਨਾ ਨੰਬਰ ਦਰਜ ਕਰੋ';

  @override
  String get deleteMushafData => 'ਮੁਸਹਾਫ ਡੇਟਾ ਮਿਟਾਓ';

  @override
  String get deleteMushafDataDescription =>
      'ਕੀ ਤੁਸੀਂ ਯਕੀਨੀ ਤੌਰ \'ਤੇ ਸਾਰਾ ਮੁਸਹਾਫ ਡੇਟਾ ਮਿਟਾਉਣਾ ਚਾਹੁੰਦੇ ਹੋ?';

  @override
  String get invalidPage => 'ਅਵੈਧ ਪੰਨਾ (1-604)';

  @override
  String get goToPage => 'ਪੰਨੇ \'ਤੇ ਜਾਓ';

  @override
  String get resources => 'ਸਰੋਤ';

  @override
  String get mushaf => 'ਮੁਸਹਾਫ';

  @override
  String get circleJojomInQuranScript => 'ਕੁਰਾਨ ਸਕ੍ਰਿਪਟ ਵਿੱਚ ਗੋਲ ਜਜ਼ਮ/ਸੁਕੂਨ';

  @override
  String get copy => 'ਕਾਪੀ ਕਰੋ';

  @override
  String get share => 'ਸਾਂਝਾ ਕਰੋ';

  @override
  String get warningMessageOnIndopakTajweedEnable =>
      'ਅਸੀਂ ਕੁਝ ਫੌਂਟਾਂ \'ਤੇ ਇੰਡੋਪਾਕ ਤਜਵੀਦ ਰੰਗ ਵਿੱਚ ਕੁਝ ਰੈਂਡਰਿੰਗ ਸਮੱਸਿਆਵਾਂ ਲੱਭੀਆਂ ਹਨ। ਇਸ ਲਈ, ਤੁਸੀਂ ਸਕ੍ਰਿਪਟ ਰੰਗ ਰੈਂਡਰਿੰਗ ਵਿੱਚ ਅਸੰਗਤੀ ਦੇਖ ਸਕਦੇ ਹੋ। ਕੀ ਤੁਸੀਂ ਨਿਸ਼ਚਤ ਹੋ ਕਿ ਤੁਸੀਂ ਇੰਡੋਪਾਕ \'ਤੇ ਤਜਵੀਦ ਨੂੰ ਲਾਗੂ ਕਰਨਾ ਚਾਹੁੰਦੇ ਹੋ?';

  @override
  String get apply => 'ਲਾਗੂ ਕਰੋ';

  @override
  String get warning => 'ਚੇਤਾਵਨੀ';

  @override
  String get hijri => 'ਹਿਜਰੀ';

  @override
  String get gregorian => 'ਗ੍ਰੈਗੋਰੀਅਨ';

  @override
  String get prayerTimesCalender => 'ਪ੍ਰਾਰਥਨਾ ਦੇ ਸਮੇਂ ਦਾ ਕੈਲੰਡਰ';

  @override
  String get allowLocation => 'ਟਿਕਾਣੇ ਦੀ ਇਜਾਜ਼ਤ ਦਿਓ';

  @override
  String get allowLocationDescription =>
      'ਪ੍ਰਾਰਥਨਾ ਦੇ ਸਮੇਂ ਨੂੰ ਆਪਣੇ ਆਪ ਅਪਡੇਟ ਕਰਦਾ ਹੈ।';

  @override
  String get manualLocation => 'ਮੈਨੁਅਲ ਟਿਕਾਣਾ';

  @override
  String get manualLocationDescription =>
      'ਮੈਨੁਅਲ ਤੌਰ \'ਤੇ ਦੇਸ਼ ਅਤੇ ਸ਼ਹਿਰ ਦੀ ਚੋਣ ਕਰੋ। ਜੇਕਰ ਤੁਸੀਂ ਸ਼ਹਿਰ ਬਦਲਦੇ ਹੋ ਤਾਂ ਤੁਹਾਨੂੰ ਟਿਕਾਣਾ ਅਪਡੇਟ ਕਰਨ ਦੀ ਲੋੜ ਹੈ।';

  @override
  String get selectLocation => 'ਟਿਕਾਣਾ ਚੁਣੋ';

  @override
  String get selectCountry => 'ਦੇਸ਼ ਚੁਣੋ';

  @override
  String get selectCity => 'ਸ਼ਹਿਰ ਚੁਣੋ';

  @override
  String get sunRising => 'ਸੂਰਜ ਚੜ੍ਹਨਾ';

  @override
  String get sunSetting => 'ਸੂਰਜ ਡੁੱਬਣਾ';

  @override
  String get sunTopOfTheHead => 'ਸੂਰਜ ਸਿਰ ਦੇ ਉੱਪਰ';

  @override
  String get salatTime => 'ਪ੍ਰਾਰਥਨਾ ਦਾ ਸਮਾਂ';

  @override
  String get forbiddenSalatTime => 'ਵਰਜਿਤ ਪ੍ਰਾਰਥਨਾ ਦਾ ਸਮਾਂ';

  @override
  String get translationDatabase => 'ਅਨੁਵਾਦ ਡਾਟਾਬੇਸ';

  @override
  String get translationDatabaseSubtitle =>
      'ਚੁਣਿਆ ਗਿਆ ਅਨੁਵਾਦ ਟੈਕਸਟ ਡਾਊਨਲੋਡ ਹੋ ਰਿਹਾ ਹੈ';

  @override
  String get tafsirCommentary => 'ਤਫਸੀਰ';

  @override
  String get tafsirCommentarySubtitle => 'ਤਫਸੀਰ ਸਰੋਤ ਤਿਆਰ ਕੀਤੇ ਜਾ ਰਹੇ ਹਨ';

  @override
  String get wordByWordAnalysis => 'ਸ਼ਬਦ-ਦਰ-ਸ਼ਬਦ ਵਿਸ਼ਲੇਸ਼ਣ';

  @override
  String get wordByWordAnalysisSubtitle => 'ਸ਼ਬਦਾਵਲੀ ਵੰਡ ਤਿਆਰ ਕੀਤੀ ਜਾ ਰਹੀ ਹੈ';

  @override
  String get audioRecitationSegments => 'ਆਡੀਓ ਤਿਲਾਵਤ ਖੰਡ';

  @override
  String get audioRecitationSegmentsSubtitle =>
      'ਆਇਤ ਸਮਾਂ ਖੰਡ ਕੌਂਫਿਗਰ ਕੀਤੇ ਜਾ ਰਹੇ ਹਨ';

  @override
  String get locationQiblaMetadata => 'ਸਥਾਨ ਅਤੇ ਕ਼ਿਬਲਾ ਮੈਟਾਡੇਟਾ';

  @override
  String get locationQiblaMetadataSubtitle =>
      'ਗਲੋਬਲ ਸ਼ਹਿਰ ਦੇ ਸਥਾਨ ਡਾਟਾ ਡਾਊਨਲੋਡ ਹੋ ਰਿਹਾ ਹੈ';

  @override
  String get preparingResources => 'ਸਰੋਤ ਤਿਆਰ ਕੀਤੇ ਜਾ ਰਹੇ ਹਨ...';

  @override
  String get setupCompletedOpeningQuran =>
      'ਸੈੱਟਅੱਪ ਪੂਰਾ ਹੋਇਆ! ਅਲ-ਕੁਰਾਨ ਖੋਲ੍ਹਿਆ ਜਾ ਰਿਹਾ ਹੈ...';

  @override
  String get unexpectedErrorSetup => 'ਸੈੱਟਅੱਪ ਦੌਰਾਨ ਇੱਕ ਅਣਪਛਾਤੀ ਗਲਤੀ ਆਈ।';

  @override
  String get heading => 'ਦਿਸ਼ਾ';

  @override
  String get alignedWithKaaba => 'ਕਾਬਾ ਨਾਲ ਮਿਲਿਆ ਹੋਇਆ';

  @override
  String turnRight(Object degrees) {
    return '$degrees° ਸੱਜੇ ਮੁੜੋ';
  }

  @override
  String turnLeft(Object degrees) {
    return '$degrees° ਖੱਬੇ ਮੁੜੋ';
  }

  @override
  String get streamingAndNetwork => 'ਸਟ੍ਰੀਮਿੰਗ ਅਤੇ ਨੈੱਟਵਰਕ';

  @override
  String get next => 'ਅਗਲਾ';

  @override
  String get now => 'ਹੁਣ';

  @override
  String get current => 'ਮੌਜੂਦਾ';

  @override
  String get active => 'ਸਰਗਰਮ';

  @override
  String get activeNow => 'ਹੁਣ ਸਰਗਰਮ';

  @override
  String get hours => 'ਘੰਟੇ';

  @override
  String get minutes => 'ਮਿੰਟ';

  @override
  String get seconds => 'ਸਕਿੰਟ';

  @override
  String get fastingAndVoluntaryTimes => 'ਰੋਜ਼ਾ ਅਤੇ ਨਫ਼ਲ ਨਮਾਜ਼ ਦਾ ਸਮਾਂ';

  @override
  String get imsak => 'ਇਮਸਾਕ';

  @override
  String get ishraqAndDuha => 'ਇਸ਼ਰਾਕ ਅਤੇ ਚਾਸ਼ਤ';

  @override
  String get lastThirdOfNight => 'ਰਾਤ ਦਾ ਆਖ਼ਰੀ ਤਿਹਾਈ ਹਿੱਸਾ';

  @override
  String get awqatAlNahy => 'ਨਮਾਜ਼ ਦੇ ਮਨਾਹੀ ਵਾਲੇ ਸਮੇਂ';

  @override
  String get forbiddenSunriseDescription =>
      'ਸੂਰਜ ਚੜ੍ਹਨ ਤੋਂ ਲੈ ਕੇ ਇੱਕ ਨੇਜ਼ੇ ਦੀ ਉਚਾਈ ਤੱਕ (~15 ਮਿੰਟ)';

  @override
  String get forbiddenNoonDescription =>
      'ਜਦੋਂ ਸੂਰਜ ਬਿਲਕੁਲ ਸਿਰ \'ਤੇ ਹੋਵੇ ਤੋਂ ਢਲਣ ਤੱਕ (~8 ਮਿੰਟ)';

  @override
  String get forbiddenSunsetDescription =>
      'ਸੂਰਜ ਦੇ ਪੀਲਾ ਹੋਣ ਤੋਂ ਪੂਰੀ ਤਰ੍ਹਾਂ ਡੁੱਬਣ ਤੱਕ (~15 ਮਿੰਟ)';

  @override
  String get forbiddenTimesHadith =>
      'According to authentic Hadith in Sahih Muslim (832), \'Uqbah ibn \'Amir al-Juhani said:\n\n\"There are three times at which the Messenger of Allah (peace and blessings be upon him) forbade us to pray or to bury our dead:\n1. When the sun begins to rise until it is fully risen (~15 mins after sunrise).\n2. When the sun is at its height at midday until it has passed the meridian (~8-10 mins before Dhuhr).\n3. When the sun begins to set until it has completely set (~15 mins before Maghrib).\"';

  @override
  String get readMoreOnIslamQA => 'IslamQA \'ਤੇ ਪੂਰਾ ਫ਼ਤਵਾ ਪੜ੍ਹੋ';

  @override
  String get asrJurisprudence => 'ਅਸਰ ਦਾ ਮਜ਼ਹਬ';

  @override
  String get shafieDescription => 'ਮਿਆਰੀ (ਸ਼ਾਫ਼ਈ, ਮਾਲਿਕੀ, ਹਨਬਲੀ)';

  @override
  String get hanafiDescription => 'ਹਨਫ਼ੀ ਮਜ਼ਹਬ';

  @override
  String get shafieShadow => 'ਮਿਆਰੀ (ਪਰਛਾਵਾਂ 1x)';

  @override
  String get hanafiShadow => 'ਹਨਫ਼ੀ (ਪਰਛਾਵਾਂ 2x)';

  @override
  String get calculationAndJurisprudence => 'ਹਿਸਾਬ ਅਤੇ ਮਜ਼ਹਬ';

  @override
  String get notificationsAndAudio => 'ਸੂਚਨਾਵਾਂ ਅਤੇ ਆਡੀਓ';

  @override
  String get enablePrayerReminders => 'ਨਮਾਜ਼ ਰੀਮਾਈਂਡਰ ਚਾਲੂ ਕਰੋ';

  @override
  String get enablePrayerRemindersDescription =>
      'ਸਾਰੇ ਆਉਣ ਵਾਲੇ ਨਮਾਜ਼ ਸਮੇਂ ਲਈ ਸੂਚਨਾਵਾਂ ਪ੍ਰਾਪਤ ਕਰੋ।';

  @override
  String get adjustReminderTimingDescription =>
      'ਅਸਲ ਨਮਾਜ਼ ਸਮੇਂ ਤੋਂ ਰੀਮਾਈਂਡਰ ਸਮਾਂ (+/- ਮਿੰਟ) ਵਿਵਸਥਿਤ ਕਰੋ।';

  @override
  String get exactTime => 'ਸਹੀ ਸਮਾਂ';

  @override
  String actualTime(String time) {
    return 'ਅਸਲ ਸਮਾਂ: $time';
  }

  @override
  String get jumpToToday => 'ਅੱਜ \'ਤੇ ਜਾਓ';

  @override
  String get dateAndHijri => 'ਮਿਤੀ / ਹਿਜਰੀ';

  @override
  String get selectedLocation => 'ਚੁਣੀ ਗਈ ਥਾਂ';

  @override
  String nextPrayerLabel(String prayerName) {
    return 'ਅਗਲਾ: $prayerName';
  }

  @override
  String currentPrayerLabel(String prayerName) {
    return 'ਹੁਣ: $prayerName';
  }

  @override
  String startsAt(String prayerName, String time) {
    return '$prayerName $time ਸ਼ੁਰੂ ਹੁੰਦਾ ਹੈ';
  }

  @override
  String get continueReading => 'ਪੜ੍ਹਨਾ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get lastRead => 'ਆਖਰੀ ਵਾਰ ਪੜ੍ਹਿਆ';

  @override
  String get resume => 'ਮੁੜ ਸ਼ੁਰੂ ਕਰੋ';

  @override
  String get startReading => 'ਪੜ੍ਹਨਾ ਸ਼ੁਰੂ ਕਰੋ';

  @override
  String get verses => 'ਆਇਤਾਂ';

  @override
  String get ayah => 'ਆਇਤ';

  @override
  String get edit => 'ਸੰਪਾਦਿਤ ਕਰੋ';

  @override
  String get searchAll => 'ਸਾਰੇ';

  @override
  String get searchArabic => 'ਅਰਬੀ';

  @override
  String get searchQuranHint => 'Search Quran, Surah, 2:255, Translation...';

  @override
  String get searchFiltersAndOptions => 'Search Filters & Options';

  @override
  String get exactPhrase => 'ਸਹੀ ਵਾਕੰਸ਼';

  @override
  String surahsFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ਸੂਰਤਾਂ ਮਿਲੀਆਂ',
      one: '1 ਸੂਰਤ ਮਿਲੀ',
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
      other: '$countString ਆਇਤਾਂ ਮਿਲੀਆਂ',
      one: '1 ਆਇਤ ਮਿਲੀ',
    );
    return '$_temp0';
  }

  @override
  String noMatchingSurahs(String query) {
    return 'No Surahs matching \"$query\"';
  }

  @override
  String get noResultsFound => 'No results found';

  @override
  String get trySearchingFor =>
      'Try searching for a Surah name, verse number (e.g. 2:255), or topics';

  @override
  String allSurahsCount(int count) {
    return 'All Surahs ($count)';
  }

  @override
  String activeShortcutsCount(int count) {
    return 'Active Shortcuts ($count)';
  }

  @override
  String get noActiveShortcuts => 'No active shortcuts found';

  @override
  String get customize => 'ਅਨੁਕੂਲਿਤ ਕਰੋ';

  @override
  String get bismillahPreview => 'ਬਿਸਮਿੱਲਾ ਪੂਰਵਦਰਸ਼ਨ';

  @override
  String get tajweedRules => 'ਤਜਵੀਦ ਦੇ ਨਿਯਮ';

  @override
  String get makki => 'ਮੱਕੀ';

  @override
  String get madani => 'ਮਦਨੀ';

  @override
  String get exactPhraseMatch => 'ਸਹੀ ਵਾਕੰਸ਼ ਮੇਲ';

  @override
  String get matchExactWordsDesc => 'ਲਗਾਤਾਰ ਕ੍ਰਮ ਵਿੱਚ ਸਹੀ ਸ਼ਬਦਾਂ ਦਾ ਮੇਲ ਕਰੋ';

  @override
  String get filterBySurah => 'ਸੂਰਤ ਅਨੁਸਾਰ ਫਿਲਟਰ ਕਰੋ';

  @override
  String get all114SurahsEntireQuran => 'ਸਾਰੀਆਂ 114 ਸੂਰਤਾਂ (ਸਾਰਾ ਕੁਰਾਨ)';

  @override
  String get revelationType => 'ਪ੍ਰਕਾਸ਼ ਦੀ ਕਿਸਮ';

  @override
  String get searchInTranslations => 'ਅਨੁਵਾਦਾਂ ਵਿੱਚ ਖੋਜੋ';

  @override
  String get searchInTafsirs => 'ਤਫ਼ਸੀਰ ਵਿੱਚ ਖੋਜੋ';

  @override
  String activeCount(int selected, int total) {
    return '$selected/$total ਸਰਗਰਮ';
  }

  @override
  String get recentSearches => 'ਹਾਲੀਆ ਖੋਜਾਂ';

  @override
  String get clearAll => 'ਸਭ ਸਾਫ਼ ਕਰੋ';

  @override
  String get searchGuideTitle => 'ਪਵਿੱਤਰ ਕੁਰਾਨ ਵਿੱਚ ਖੋਜੋ';

  @override
  String get searchGuideDescription =>
      'ਸੂਰਤ ਦੇ ਨਾਮ, ਆਇਤ ਨੰਬਰ (ਜਿਵੇਂ 2:255), ਜਾਂ ਅਨੁਵਾਦਾਂ ਅਤੇ ਤਫ਼ਸੀਰ ਦੇ ਸ਼ਬਦਾਂ ਦੁਆਰਾ ਖੋਜੋ।';

  @override
  String get madani15Line => '15-ਲਾਈਨ ਮਦਨੀ';

  @override
  String get totalPagesCount => '604 ਪੰਨੇ';

  @override
  String get wordAudio => 'ਸ਼ਬਦ ਆਡੀਓ';

  @override
  String get offlineReady => 'ਆਫ਼ਲਾਈਨ ਤਿਆਰ';

  @override
  String get vectorFonts => 'ਵੈਕਟਰ ਫੌਂਟ';

  @override
  String get madaniMushafLayout => 'ਮਦਨੀ ਮੁਸਹਫ਼ ਖਾਕਾ';

  @override
  String get kfgqpcDescription => 'ਕਿੰਗ ਫ਼ਾਹਦ ਕੁਰਾਨ ਪ੍ਰਿੰਟਿੰਗ ਕੰਪਲੈਕਸ (V4)';

  @override
  String get downloadingMushafPackage => 'ਮੁਸਹਫ਼ ਪੈਕੇਜ ਡਾਊਨਲੋਡ ਹੋ ਰਿਹਾ ਹੈ...';

  @override
  String get extractingAndInstallingData =>
      'ਡੇਟਾ ਕੱਢਿਆ ਅਤੇ ਇੰਸਟਾਲ ਕੀਤਾ ਜਾ ਰਿਹਾ ਹੈ...';

  @override
  String get settingUpOfflinePages => 'ਆਫ਼ਲਾਈਨ ਪੰਨੇ ਸੈੱਟ ਕੀਤੇ ਜਾ ਰਹੇ ਹਨ...';

  @override
  String get fetchingLayoutArchive => 'ਖਾਕਾ ਪੁਰਾਲੇਖ ਪ੍ਰਾਪਤ ਕੀਤਾ ਜਾ ਰਿਹਾ ਹੈ...';

  @override
  String get keepAppOpenDuringDownload =>
      'ਕਿਰਪਾ ਕਰਕੇ ਡਾਊਨਲੋਡ ਪੂਰਾ ਹੋਣ ਤੱਕ ਐਪ ਨੂੰ ਖੁੱਲ੍ਹਾ ਰੱਖੋ।';

  @override
  String get downloadFailed => 'ਡਾਊਨਲੋਡ ਅਸਫਲ ਰਿਹਾ';

  @override
  String get retryDownload => 'ਮੁੜ ਡਾਊਨਲੋਡ ਕਰੋ';

  @override
  String get packageSize => 'ਪੈਕੇਜ ਦਾ ਆਕਾਰ';

  @override
  String get loadingMushafPage => 'ਮੁਸਹਫ਼ ਪੰਨਾ ਲੋਡ ਹੋ ਰਿਹਾ ਹੈ...';

  @override
  String get quickPageJump => 'ਤੁਰੰਤ ਪੰਨਾ ਛਾਲ';

  @override
  String get searchSurahHint => 'ਨਾਮ ਜਾਂ ਨੰਬਰ ਦੁਆਰਾ ਸੂਰਤ ਖੋਜੋ...';

  @override
  String get fullscreen => 'ਪੂਰੀ ਸਕ੍ਰੀਨ';

  @override
  String get back => 'ਵਾਪਸ';

  @override
  String get script => 'ਸਕ੍ਰਿਪਟ';

  @override
  String get muted => 'ਮਿਊਟ';

  @override
  String get alerts => 'ਚੇਤਾਵਨੀਆਂ';

  @override
  String get off => 'ਬੰਦ';

  @override
  String get on => 'ਚਾਲੂ';

  @override
  String get homeAndLockWidgets => 'ਹੋਮ ਅਤੇ ਲੌਕ ਸਕ੍ਰੀਨ ਵਿਜੇਟਸ';

  @override
  String get glanceableWidgets => 'ਇੱਕ ਝਲਕ ਵਿਜੇਟਸ';

  @override
  String get glanceableWidgetsDesc =>
      'ਆਪਣੀ ਹੋਮ ਸਕ੍ਰੀਨ ਅਤੇ ਲੌਕ ਸਕ੍ਰੀਨ \'ਤੇ ਰੋਜ਼ਾਨਾ ਦੀਆਂ ਆਇਤਾਂ ਅਤੇ ਨਮਾਜ਼ ਦੇ ਸਮੇਂ ਪ੍ਰਦਰਸ਼ਿਤ ਕਰੋ।';

  @override
  String get ayahWidgetDisplayMode => 'ਆਇਤ ਵਿਜੇਟ ਡਿਸਪਲੇ ਮੋਡ';

  @override
  String get dailyInspiringAyah => 'ਰੋਜ਼ਾਨਾ ਪ੍ਰੇਰਨਾਦਾਇਕ ਆਇਤ (ਚੁਣੀ ਗਈ)';

  @override
  String get dailyInspiringAyahDesc =>
      '365+ ਚੁਣੀਆਂ ਹੋਈਆਂ ਆਇਤਾਂ ਨਾਲ ਹਰ ਰੋਜ਼ ਅੱਧੀ ਰਾਤ ਨੂੰ ਬਦਲਦਾ ਹੈ।';

  @override
  String get lastReadAyah => 'ਆਖਰੀ ਪੜ੍ਹੀ ਗਈ ਆਇਤ';

  @override
  String get lastReadAyahDesc =>
      'ਇੱਕ ਟੈਪ ਨਾਲ ਪੜ੍ਹਨਾ ਜਾਰੀ ਰੱਖਣ ਲਈ ਤੁਹਾਡੀ ਆਖਰੀ ਸਥਿਤੀ ਨਾਲ ਸਿੰਕ ਹੁੰਦਾ ਹੈ।';

  @override
  String get pinnedCustomVerse => 'ਪਿੰਨ ਕੀਤੀ ਗਈ ਆਇਤ';

  @override
  String get randomDailyAyah => 'ਬੇਤਰਤੀਬ ਰੋਜ਼ਾਨਾ ਆਇਤ';

  @override
  String get randomDailyAyahDesc =>
      'ਨਵੇਂ ਵਿਚਾਰਾਂ ਲਈ ਹਰ ਰੋਜ਼ ਇੱਕ ਬੇਤਰਤੀਬ ਆਇਤ ਚੁਣਦਾ ਹੈ।';

  @override
  String get updateAllWidgetsNow => 'ਸਾਰੇ ਵਿਜੇਟਸ ਹੁਣੇ ਅਪਡੇਟ ਕਰੋ';

  @override
  String get widgetsUpdatedSuccessfully => 'ਵਿਜੇਟਸ ਸਫਲਤਾਪੂਰਵਕ ਅਪਡੇਟ ਹੋ ਗਏ!';

  @override
  String get ayahPinnedToWidgets =>
      'ਆਇਤ ਹੋਮ ਅਤੇ ਲੌਕ ਸਕ੍ਰੀਨ ਵਿਜੇਟਸ \'ਤੇ ਪਿੰਨ ਕੀਤੀ ਗਈ!';

  @override
  String get pinToWidgets => 'ਵਿਜੇਟਸ \'ਤੇ ਪਿੰਨ ਕਰੋ';

  @override
  String get selectPinnedAyah => 'ਪਿੰਨ ਕਰਨ ਲਈ ਆਇਤ ਚੁਣੋ';

  @override
  String get saveAndApplyToWidget => 'ਸੁਰੱਖਿਅਤ ਕਰੋ ਅਤੇ ਵਿਜੇਟ \'ਤੇ ਲਾਗੂ ਕਰੋ';

  @override
  String get howToAddWidgets => 'ਵਿਜੇਟਸ ਕਿਵੇਂ ਸ਼ਾਮਲ ਕਰੀਏ';

  @override
  String get customizeWidgetAyahAndPrayers =>
      'ਵਿਜੇਟ ਆਇਤ ਅਤੇ ਨਮਾਜ਼ ਨੂੰ ਅਨੁਕੂਲਿਤ ਕਰੋ';

  @override
  String get customizeWidgetAyahAndPrayersDesc =>
      'ਰੋਜ਼ਾਨਾ ਚੁਣੀਆਂ ਗਈਆਂ, ਆਖਰੀ ਪੜ੍ਹੀਆਂ ਗਈਆਂ, ਜਾਂ ਪਿੰਨ ਕੀਤੀਆਂ ਆਇਤਾਂ ਵਿੱਚੋਂ ਚੁਣੋ';

  @override
  String get accountAndSync => 'ਖਾਤਾ ਅਤੇ ਕਲਾਉਡ ਸਿੰਕ';

  @override
  String get signIn => 'ਸਾਈਨ ਇਨ';

  @override
  String get signUp => 'ਖਾਤਾ ਬਣਾਓ';

  @override
  String get signOut => 'ਸਾਈਨ ਆਊਟ';

  @override
  String get deleteAccount => 'ਖਾਤਾ ਅਤੇ ਡਾਟਾ ਮਿਟਾਓ';

  @override
  String get deleteAccountTitle => 'ਕੀ ਖਾਤਾ ਮਿਟਾਉਣਾ ਹੈ?';

  @override
  String get deleteAccountWarning =>
      'ਇਹ ਤੁਹਾਡੇ ਖਾਤੇ ਅਤੇ ਕਲਾਉਡ ਤੋਂ ਤੁਹਾਡੇ ਸਾਰੇ ਸਮਕਾਲੀ ਨੋਟਸ, ਬੁੱਕਮਾਰਕਸ ਅਤੇ ਪੜ੍ਹਨ ਦੇ ਇਤਿਹਾਸ ਨੂੰ ਪੱਕੇ ਤੌਰ \'ਤੇ ਮਿਟਾ ਦੇਵੇਗਾ। ਇਸ ਕਾਰਵਾਈ ਨੂੰ ਵਾਪਸ ਨਹੀਂ ਲਿਆ ਜਾ ਸਕਦਾ।';

  @override
  String get deleteAccountConfirm => 'ਹਾਂ, ਸਭ ਕੁਝ ਮਿਟਾਓ';

  @override
  String get syncNow => 'ਹੁਣੇ ਸਿੰਕ ਕਰੋ';

  @override
  String get syncing => 'ਸਿੰਕ ਹੋ ਰਿਹਾ ਹੈ...';

  @override
  String get syncSuccess => 'ਡਾਟਾ ਸਫਲਤਾਪੂਰਵਕ ਸਿੰਕ ਹੋ ਗਿਆ!';

  @override
  String get syncFailed =>
      'ਸਿੰਕ ਅਸਫਲ ਰਿਹਾ। ਕਿਰਪਾ ਕਰਕੇ ਆਪਣਾ ਇੰਟਰਨੈੱਟ ਕਨੈਕਸ਼ਨ ਜਾਂਚੋ।';

  @override
  String get googleSignIn => 'Google ਨਾਲ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get email => 'ਈਮੇਲ ਪਤਾ';

  @override
  String get password => 'ਪਾਸਵਰਡ';

  @override
  String get fullName => 'ਪੂਰਾ ਨਾਮ';

  @override
  String get forgotPassword => 'ਕੀ ਪਾਸਵਰਡ ਭੁੱਲ ਗਏ ਹੋ?';

  @override
  String get sendResetLink => 'ਰੀਸੈੱਟ ਲਿੰਕ ਭੇਜੋ';

  @override
  String get resetPasswordEmailSent =>
      'ਪਾਸਵਰਡ ਰੀਸੈਟ ਲਿੰਕ ਤੁਹਾਡੀ ਈਮੇਲ \'ਤੇ ਭੇਜਿਆ ਗਿਆ ਹੈ!';

  @override
  String get continueAsGuest => 'ਮਹਿਮਾਨ ਵਜੋਂ ਜਾਰੀ ਰੱਖੋ';

  @override
  String get alreadyHaveAccount => 'ਕੀ ਪਹਿਲਾਂ ਹੀ ਖਾਤਾ ਹੈ? ਸਾਈਨ ਇਨ ਕਰੋ';

  @override
  String get dontHaveAccount => 'ਕੀ ਖਾਤਾ ਨਹੀਂ ਹੈ? ਸਾਈਨ ਅੱਪ ਕਰੋ';

  @override
  String get privacyPolicyNotice =>
      'ਜਾਰੀ ਰੱਖ ਕੇ, ਤੁਸੀਂ ਸਾਡੀਆਂ ਸੇਵਾ ਦੀਆਂ ਸ਼ਰਤਾਂ ਅਤੇ ਗੋਪਨੀਯਤਾ ਨੀਤੀ ਨਾਲ ਸਹਿਮਤ ਹੁੰਦੇ ਹੋ।';

  @override
  String get guestUser => 'ਮਹਿਮਾਨ ਉਪਭੋਗਤਾ';

  @override
  String get syncedCloudBackup => 'ਕਲਾਉਡ ਸਿੰਕ੍ਰੋਨਾਈਜ਼ੇਸ਼ਨ';

  @override
  String get syncedCloudBackupDesc =>
      'ਆਪਣੇ ਸਾਰੇ ਡਿਵਾਈਸਾਂ ਵਿੱਚ ਆਪਣੇ ਨੋਟਸ, ਪਿੰਨ ਅਤੇ ਪੜ੍ਹਨ ਦੇ ਇਤਿਹਾਸ ਨੂੰ ਸਿੰਕ ਰੱਖੋ।';

  @override
  String get alHadith => 'ਅਲ ਹਦੀਸ';

  @override
  String get hadithCompanion => 'ਸਾਥੀ';

  @override
  String get hadithCompanionDesc =>
      'ਸਹੀਹ ਅਲ-ਬੁਖਾਰੀ, ਮੁਸਲਿਮ ਅਤੇ ਪ੍ਰਮਾਣਿਕ ਹਦੀਸ ਸੰਗ੍ਰਹਿ।';

  @override
  String get open => 'ਖੋਲ੍ਹੋ';

  @override
  String get install => 'ਇੰਸਟਾਲ';

  @override
  String get companionApps => 'ਸਾਥੀ ਐਪਸ';

  @override
  String get hadithCollectionsBrief => 'ਬੁਖਾਰੀ, ਮੁਸਲਿਮ ਅਤੇ ਹੋਰ';

  @override
  String get explore => 'ਖੋਜੋ';

  @override
  String get ourIslamicCompanionApps => 'ਸਾਡੀਆਂ ਇਸਲਾਮੀ ਸਾਥੀ ਐਪਸ';

  @override
  String get ourIslamicCompanionAppsDesc =>
      'ਮੁਸਲਿਮ ਉਮਾਹ ਲਈ ਪੂਰੀ ਤਰ੍ਹਾਂ ਅੱਲ੍ਹਾ ਦੀ ਖਾਤਰ (ਸਦਕਾ-ਏ-ਜਾਰੀਆ) 100% ਮੁਫਤ ਅਤੇ ਵਿਗਿਆਪਨ-ਮੁਕਤ ਅਨੁਭਵ ਨਾਲ ਵਿਕਸਤ ਕੀਤਾ ਗਿਆ।';

  @override
  String get reminderRingtone => 'ਯਾਦ-ਦਹਾਨੀ ਧੁਨੀ';

  @override
  String get chooseRingtone => 'ਰਿੰਗਟੋਨ ਚੁਣੋ';

  @override
  String get chooseRingtoneDescription =>
      'ਸਿਸਟਮ ਧੁਨੀਆਂ ਜਾਂ ਡਿਵਾਈਸ ਆਡੀਓ ਵਿੱਚੋਂ ਚੁਣੋ';

  @override
  String get defaultSound => 'ਐਪ ਡਿਫੌਲਟ (notification_sound.wav)';

  @override
  String get systemNotification => 'ਸਿਸਟਮ ਡਿਫੌਲਟ ਸੂਚਨਾ';

  @override
  String get systemAlarm => 'ਸਿਸਟਮ ਡਿਫੌਲਟ ਅਲਾਰਮ';

  @override
  String get systemRingtone => 'ਸਿਸਟਮ ਫ਼ੋਨ ਰਿੰਗਟੋਨ';

  @override
  String get previewSound => 'ਧੁਨੀ ਦੀ ਝਲਕ';

  @override
  String get stopPreview => 'ਝਲਕ ਰੋਕੋ';

  @override
  String get testNotification => 'ਟੈਸਟ ਸੂਚਨਾ ਭੇਜੋ';

  @override
  String get testNotificationSent =>
      'ਟੈਸਟ ਸੂਚਨਾ ਭੇਜੀ ਗਈ! ਆਪਣੀਆਂ ਸੂਚਨਾਵਾਂ ਦੀ ਜਾਂਚ ਕਰੋ।';

  @override
  String get quickPresets => 'ਤੁਰੰਤ ਪ੍ਰੀਸੈਟਸ';

  @override
  String get reminderModeOff => 'ਬੰਦ';

  @override
  String get reminderModeNotification => 'ਸੂਚਨਾ';

  @override
  String get reminderModeAlarm => 'ਅਲਾਰਮ';

  @override
  String get testAlarm => 'ਅਲਾਰਮ ਪਰਖੋ';

  @override
  String get testAlarmSent => 'ਫੁੱਲ-ਸਕ੍ਰੀਨ ਅਲਾਰਮ ਟੈਸਟ ਭੇਜਿਆ ਗਿਆ';

  @override
  String get stopAlarm => 'ਅਲਾਰਮ ਰੋਕੋ';

  @override
  String get snooze => 'ਸਨੂਜ਼';

  @override
  String get snoozed10Min => '10 ਮਿੰਟਾਂ ਲਈ ਸਨੂਜ਼ ਕੀਤਾ ਗਿਆ';

  @override
  String get fullScreenAlarmPermission => 'ਫੁੱਲ-ਸਕ੍ਰੀਨ ਅਲਾਰਮ ਆਗਿਆ';

  @override
  String get fullScreenAlarmPermissionDesc =>
      'ਫੋਨ ਲੌਕ ਹੋਣ \'ਤੇ ਅਲਾਰਮ ਨੂੰ ਸਕ੍ਰੀਨ ਜਗਾਉਣ ਦੀ ਆਗਿਆ ਦਿਓ';

  @override
  String get grantPermission => 'ਆਗਿਆ ਦਿਓ';

  @override
  String get adhanSound => 'ਅਜ਼ਾਨ';

  @override
  String get batteryOptimizationTitle => 'ਬੈਟਰੀ ਓਪਟੀਮਾਈਜ਼ੇਸ਼ਨ ਛੋਟ';

  @override
  String get batteryOptimizationDesc =>
      'ਨਮਾਜ਼ ਦੇ ਅਲਾਰਮ ਸਮੇਂ ਸਿਰ ਵੱਜਣ ਲਈ ਐਪ ਨੂੰ ਬੈਕਗ੍ਰਾਊਂਡ ਵਿੱਚ ਚੱਲਣ ਦਿਓ';

  @override
  String get prayerGuidanceSetupTitle => 'ਨਮਾਜ਼ ਰੀਮਾਈਂਡਰ ਗਾਈਡ ਅਤੇ ਸੈੱਟਅੱਪ';

  @override
  String get prayerGuidanceSetupDesc =>
      'ਅਲਾਰਮ, ਅਜ਼ਾਨ ਆਵਾਜ਼ ਅਤੇ ਇਜਾਜ਼ਤਾਂ ਸੈੱਟ ਕਰੋ';

  @override
  String get neverMissAPrayer => 'ਕਦੇ ਵੀ ਨਮਾਜ਼ ਨਾ ਛੱਡੋ';

  @override
  String get prayerGuidanceHeaderDesc =>
      'ਅਜ਼ਾਨ ਵਾਲੇ ਫੁੱਲ-ਸਕ੍ਰੀਨ ਅਲਾਰਮ ਜਾਂ ਹਲਕੇ ਨੋਟੀਫਿਕੇਸ਼ਨਾਂ ਵਿੱਚੋਂ ਚੁਣੋ';

  @override
  String get howRemindersWork => 'ਰੀਮਾਈਂਡਰ ਕਿਵੇਂ ਕੰਮ ਕਰਦੇ ਹਨ';

  @override
  String get fullScreenAlarmModeTitle => 'ਫੁੱਲ-ਸਕ੍ਰੀਨ ਅਲਾਰਮ';

  @override
  String get fullScreenAlarmModeDesc =>
      'ਅਜ਼ਾਨ ਅਤੇ ਸਟਾਪ/ਸਨੂਜ਼ ਨਾਲ ਸਕ੍ਰੀਨ ਨੂੰ ਜਗਾਉਂਦਾ ਹੈ। ਫ਼ਜਰ ਲਈ ਸੰਪੂਰਨ।';

  @override
  String get gentleNotificationModeTitle => 'ਹਲਕਾ ਨੋਟੀਫਿਕੇਸ਼ਨ';

  @override
  String get gentleNotificationModeDesc =>
      'ਆਵਾਜ਼ ਵਾਲਾ ਆਮ ਨੋਟੀਫਿਕੇਸ਼ਨ ਬੈਨਰ। ਕੰਮ ਦੇ ਸਮੇਂ ਲਈ ਵਧੀਆ।';

  @override
  String get presetBalanced => 'ਸੰਤੁਲਿਤ';

  @override
  String get presetBalancedSubtitle => 'ਫ਼ਜਰ ਅਲਾਰਮ ⏰ + ਬਾਕੀ ਨੋਟੀਫਿਕੇਸ਼ਨ 🔔';

  @override
  String get presetAllAlarms => 'ਸਾਰੇ ਅਲਾਰਮ';

  @override
  String get presetAllAlarmsSubtitle => 'ਸਾਰੀਆਂ ਨਮਾਜ਼ਾਂ ਲਈ ਫੁੱਲ-ਸਕ੍ਰੀਨ ਅਲਾਰਮ';

  @override
  String get presetAllNotifications => 'ਸਾਰੇ ਨੋਟੀਫਿਕੇਸ਼ਨ';

  @override
  String get presetAllNotificationsSubtitle => 'ਸਿਰਫ਼ ਹਲਕੇ ਨੋਟੀਫਿਕੇਸ਼ਨ';

  @override
  String get saveAndReturn => 'ਸੰਭਾਲੋ ਅਤੇ ਵਾਪਸ ਜਾਓ';

  @override
  String get saveAndGetStarted => 'ਸੰਭਾਲੋ ਅਤੇ ਸ਼ੁਰੂ ਕਰੋ';

  @override
  String get granted => 'ਆਗਿਆ ਦਿੱਤੀ ਗਈ';

  @override
  String get requiredPermissions => 'ਲੋੜੀਂਦੀਆਂ ਇਜਾਜ਼ਤਾਂ';

  @override
  String get skip => 'ਛੱਡੋ';

  @override
  String get skipForNow => 'ਹੁਣ ਲਈ ਛੱਡੋ';

  @override
  String get exactAlarmPermission => 'ਸਹੀ ਅਲਾਰਮ';

  @override
  String get exactAlarmPermissionDesc => 'ਨਮਾਜ਼ ਦੇ ਸਮੇਂ ਸਹੀ ਸੂਚਨਾਵਾਂ ਭੇਜਦਾ ਹੈ';

  @override
  String get appDefaultTone => 'ਐਪ ਡਿਫੌਲਟ ਟੋਨ';

  @override
  String get systemAlarmTone => 'ਸਿਸਟਮ ਅਲਾਰਮ ਟੋਨ';

  @override
  String get customCoordinatesOrAddress => 'ਕਸਟਮ ਕੋਆਰਡੀਨੇਟ / ਪਤਾ';

  @override
  String get customCoordinatesOrAddressDesc =>
      'ਪਤਾ ਖੋਜੋ ਜਾਂ ਅਕਸ਼ਾਂਸ਼ ਅਤੇ ਦੇਸ਼ਾਂਤਰ ਦਰਜ ਕਰੋ';

  @override
  String get addressOrTownHint => 'ਪਤਾ ਜਾਂ ਸ਼ਹਿਰ ਦਾ ਨਾਮ';

  @override
  String get latitudeRangeLabel => 'ਅਕਸ਼ਾਂਸ਼ (-90..90)';

  @override
  String get longitudeRangeLabel => 'ਦੇਸ਼ਾਂਤਰ (-180..180)';

  @override
  String get optionalCityLabelHint => 'ਵਿਕਲਪਿਕ ਸ਼ਹਿਰ / ਲੇਬਲ';

  @override
  String get invalidLatitudeError =>
      'ਅਕਸ਼ਾਂਸ਼ -90 ਤੋਂ 90 ਦੇ ਵਿਚਕਾਰ ਹੋਣਾ ਚਾਹੀਦਾ ਹੈ';

  @override
  String get invalidLongitudeError =>
      'ਦੇਸ਼ਾਂਤਰ -180 ਤੋਂ 180 ਦੇ ਵਿਚਕਾਰ ਹੋਣਾ ਚਾਹੀਦਾ ਹੈ';

  @override
  String get lowCompassAccuracyCalibration =>
      'ਕੰਪਾਸ ਦੀ ਸ਼ੁੱਧਤਾ ਘੱਟ ਹੈ — ਕੈਲੀਬ੍ਰੇਟ ਕਰਨ ਲਈ ਫ਼ੋਨ ਨੂੰ 8 ਦੇ ਆਕਾਰ ਵਿੱਚ ਘੁਮਾਓ';

  @override
  String get distanceLabel => 'ਦੂਰੀ';
}
