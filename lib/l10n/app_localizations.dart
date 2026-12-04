import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_az.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_kk.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_ms.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_ps.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sw.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_ur.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('az'),
    Locale('bn'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fa'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('kk'),
    Locale('ko'),
    Locale('ms'),
    Locale('pa'),
    Locale('ps'),
    Locale('pt'),
    Locale('ru'),
    Locale('sw'),
    Locale('ta'),
    Locale('tr'),
    Locale('ur'),
    Locale('vi'),
    Locale('zh'),
  ];

  /// No description provided for @tafsirAppBarTitle.
  ///
  /// In en, this message translates to:
  /// **'{nameSimple} ( {nameArabic} ) - {ayahKey}'**
  String tafsirAppBarTitle(
    String nameSimple,
    String nameArabic,
    String ayahKey,
  );

  /// No description provided for @tafsirNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Tafsir is not available for {ayahKey}'**
  String tafsirNotAvailable(String ayahKey);

  /// No description provided for @tafsirFoundAt.
  ///
  /// In en, this message translates to:
  /// **'Tafsir will found at : {anotherAyahLinkKey}'**
  String tafsirFoundAt(String anotherAyahLinkKey);

  /// No description provided for @tafsirJumpTo.
  ///
  /// In en, this message translates to:
  /// **'Jump to {anotherAyahLinkKey}'**
  String tafsirJumpTo(String anotherAyahLinkKey);

  /// No description provided for @hizb.
  ///
  /// In en, this message translates to:
  /// **'Hizb'**
  String get hizb;

  /// No description provided for @juz.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get juz;

  /// No description provided for @page.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get page;

  /// No description provided for @ruku.
  ///
  /// In en, this message translates to:
  /// **'Ruku'**
  String get ruku;

  /// No description provided for @languageSettings.
  ///
  /// In en, this message translates to:
  /// **'Language Settings'**
  String get languageSettings;

  /// No description provided for @surahAyah.
  ///
  /// In en, this message translates to:
  /// **'{surahName} {ayahKey}'**
  String surahAyah(String surahName, String ayahKey);

  /// No description provided for @ayahsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Ayahs'**
  String ayahsCount(String count);

  /// No description provided for @saveAndDownload.
  ///
  /// In en, this message translates to:
  /// **'Save & Download'**
  String get saveAndDownload;

  /// No description provided for @appSetup.
  ///
  /// In en, this message translates to:
  /// **'App Setup'**
  String get appSetup;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @selectAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select app language...'**
  String get selectAppLanguage;

  /// No description provided for @pleaseSelectOne.
  ///
  /// In en, this message translates to:
  /// **'Please select one'**
  String get pleaseSelectOne;

  /// No description provided for @quranTranslationLanguage.
  ///
  /// In en, this message translates to:
  /// **'Quran Translation Language'**
  String get quranTranslationLanguage;

  /// No description provided for @selectTranslationLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select translation language...'**
  String get selectTranslationLanguage;

  /// No description provided for @quranTranslationBook.
  ///
  /// In en, this message translates to:
  /// **'Quran Translation Book'**
  String get quranTranslationBook;

  /// No description provided for @selectTranslationBook.
  ///
  /// In en, this message translates to:
  /// **'Select translation book...'**
  String get selectTranslationBook;

  /// No description provided for @quranTafsirLanguage.
  ///
  /// In en, this message translates to:
  /// **'Quran Tafsir Language'**
  String get quranTafsirLanguage;

  /// No description provided for @selectTafsirLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select tafsir language...'**
  String get selectTafsirLanguage;

  /// No description provided for @quranTafsirBook.
  ///
  /// In en, this message translates to:
  /// **'Quran Tafsir Book'**
  String get quranTafsirBook;

  /// No description provided for @selectTafsirBook.
  ///
  /// In en, this message translates to:
  /// **'Select tafsir book...'**
  String get selectTafsirBook;

  /// No description provided for @quranScriptAndStyle.
  ///
  /// In en, this message translates to:
  /// **'Quran Script & Style'**
  String get quranScriptAndStyle;

  /// No description provided for @justAMoment.
  ///
  /// In en, this message translates to:
  /// **'Just a moment...'**
  String get justAMoment;

  /// No description provided for @processProgress.
  ///
  /// In en, this message translates to:
  /// **'{processName} {percentage}'**
  String processProgress(String processName, String percentage);

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @unableToDownloadResources.
  ///
  /// In en, this message translates to:
  /// **'Unable to download resources...\nSomething went wrong'**
  String get unableToDownloadResources;

  /// No description provided for @downloadingSegmentedQuranRecitation.
  ///
  /// In en, this message translates to:
  /// **'Downloading Segmented Quran Recitation'**
  String get downloadingSegmentedQuranRecitation;

  /// No description provided for @processingSegmentedQuranRecitation.
  ///
  /// In en, this message translates to:
  /// **'Processing Segmented Quran Recitation'**
  String get processingSegmentedQuranRecitation;

  /// No description provided for @footnote.
  ///
  /// In en, this message translates to:
  /// **'Footnote'**
  String get footnote;

  /// No description provided for @tafsir.
  ///
  /// In en, this message translates to:
  /// **'Tafsir'**
  String get tafsir;

  /// No description provided for @wordByWord.
  ///
  /// In en, this message translates to:
  /// **'Word by Word'**
  String get wordByWord;

  /// No description provided for @pleaseSelectRequiredOption.
  ///
  /// In en, this message translates to:
  /// **'Please select required option'**
  String get pleaseSelectRequiredOption;

  /// No description provided for @rememberHomeTab.
  ///
  /// In en, this message translates to:
  /// **'Remember Home Tab'**
  String get rememberHomeTab;

  /// No description provided for @rememberHomeTabSubtitle.
  ///
  /// In en, this message translates to:
  /// **'App will remember the last opened tab in the home screen.'**
  String get rememberHomeTabSubtitle;

  /// No description provided for @wakeLock.
  ///
  /// In en, this message translates to:
  /// **'Wake Lock'**
  String get wakeLock;

  /// No description provided for @wakeLockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Prevent the screen from turning off automatically.'**
  String get wakeLockSubtitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appTheme.
  ///
  /// In en, this message translates to:
  /// **'App Theme'**
  String get appTheme;

  /// No description provided for @quranStyle.
  ///
  /// In en, this message translates to:
  /// **'Quran Style'**
  String get quranStyle;

  /// No description provided for @changeTheme.
  ///
  /// In en, this message translates to:
  /// **'Change Theme'**
  String get changeTheme;

  /// No description provided for @verseCount.
  ///
  /// In en, this message translates to:
  /// **'Verse Count: '**
  String get verseCount;

  /// No description provided for @translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation;

  /// No description provided for @tafsirNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not Found'**
  String get tafsirNotFound;

  /// No description provided for @moreInfo.
  ///
  /// In en, this message translates to:
  /// **'more info'**
  String get moreInfo;

  /// No description provided for @playAudio.
  ///
  /// In en, this message translates to:
  /// **'Play Audio'**
  String get playAudio;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @errorFetchingAddress.
  ///
  /// In en, this message translates to:
  /// **'Error fetching address'**
  String get errorFetchingAddress;

  /// No description provided for @addressNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Address not available'**
  String get addressNotAvailable;

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude: '**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude: '**
  String get longitude;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name: '**
  String get name;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location: '**
  String get location;

  /// No description provided for @parameters.
  ///
  /// In en, this message translates to:
  /// **'Parameters: '**
  String get parameters;

  /// No description provided for @selectCalculationMethod.
  ///
  /// In en, this message translates to:
  /// **'Select Calculation Method'**
  String get selectCalculationMethod;

  /// No description provided for @shareSelectAyahs.
  ///
  /// In en, this message translates to:
  /// **'Share Select Ayahs'**
  String get shareSelectAyahs;

  /// No description provided for @selectionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Selection Empty'**
  String get selectionEmpty;

  /// No description provided for @generatingImagePleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Generating Image... Please Wait'**
  String get generatingImagePleaseWait;

  /// No description provided for @asImage.
  ///
  /// In en, this message translates to:
  /// **'As Image'**
  String get asImage;

  /// No description provided for @asText.
  ///
  /// In en, this message translates to:
  /// **'As Text'**
  String get asText;

  /// No description provided for @playFromSelectedAyah.
  ///
  /// In en, this message translates to:
  /// **'Play From Selected Ayah'**
  String get playFromSelectedAyah;

  /// No description provided for @toTafsir.
  ///
  /// In en, this message translates to:
  /// **'To Tafsir'**
  String get toTafsir;

  /// No description provided for @selectAyah.
  ///
  /// In en, this message translates to:
  /// **'Select Ayah'**
  String get selectAyah;

  /// No description provided for @toAyah.
  ///
  /// In en, this message translates to:
  /// **'To Ayah'**
  String get toAyah;

  /// No description provided for @searchForASurah.
  ///
  /// In en, this message translates to:
  /// **'Search for a surah'**
  String get searchForASurah;

  /// No description provided for @bugReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Bug Report'**
  String get bugReportTitle;

  /// No description provided for @audioCached.
  ///
  /// In en, this message translates to:
  /// **'Audio Cached'**
  String get audioCached;

  /// No description provided for @others.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get others;

  /// No description provided for @quranTranslationAyahOneMustEnabled.
  ///
  /// In en, this message translates to:
  /// **'Quran|Translation|Ayah, One Must Enabled'**
  String get quranTranslationAyahOneMustEnabled;

  /// No description provided for @quranFontSize.
  ///
  /// In en, this message translates to:
  /// **'Quran Font Size'**
  String get quranFontSize;

  /// No description provided for @quranLineHeight.
  ///
  /// In en, this message translates to:
  /// **'Quran Line Height'**
  String get quranLineHeight;

  /// No description provided for @translationAndTafsirFontSize.
  ///
  /// In en, this message translates to:
  /// **'Translation & Tafsir Font Size'**
  String get translationAndTafsirFontSize;

  /// No description provided for @quranAyah.
  ///
  /// In en, this message translates to:
  /// **'Quran Ayah'**
  String get quranAyah;

  /// No description provided for @topToolbar.
  ///
  /// In en, this message translates to:
  /// **'Top Toolbar'**
  String get topToolbar;

  /// No description provided for @keepOpenWordByWord.
  ///
  /// In en, this message translates to:
  /// **'Keep Open Word By Word'**
  String get keepOpenWordByWord;

  /// No description provided for @wordByWordHighlight.
  ///
  /// In en, this message translates to:
  /// **'Word By Word Highlight'**
  String get wordByWordHighlight;

  /// No description provided for @quranScriptSettings.
  ///
  /// In en, this message translates to:
  /// **'Quran Script Settings'**
  String get quranScriptSettings;

  /// No description provided for @surahName.
  ///
  /// In en, this message translates to:
  /// **'{nameSimple}'**
  String surahName(String nameSimple);

  /// No description provided for @pageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page: '**
  String get pageNumber;

  /// No description provided for @quranResources.
  ///
  /// In en, this message translates to:
  /// **'Quran Resources'**
  String get quranResources;

  /// No description provided for @alreadySelected.
  ///
  /// In en, this message translates to:
  /// **'Language \'{name}\' is already selected.'**
  String alreadySelected(String name);

  /// No description provided for @unableToGetCompassData.
  ///
  /// In en, this message translates to:
  /// **'Unable to get compass data'**
  String get unableToGetCompassData;

  /// No description provided for @deviceDoesNotHaveSensors.
  ///
  /// In en, this message translates to:
  /// **'Device does not have sensors !'**
  String get deviceDoesNotHaveSensors;

  /// No description provided for @north.
  ///
  /// In en, this message translates to:
  /// **'N'**
  String get north;

  /// No description provided for @east.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get east;

  /// No description provided for @south.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get south;

  /// No description provided for @west.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get west;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address: '**
  String get address;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @calculationMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation Method: '**
  String get calculationMethod;

  /// No description provided for @downloadPrayerTime.
  ///
  /// In en, this message translates to:
  /// **'Download Prayer Time'**
  String get downloadPrayerTime;

  /// No description provided for @calculationMethodsListEmpty.
  ///
  /// In en, this message translates to:
  /// **'The list of calculation methods is empty.'**
  String get calculationMethodsListEmpty;

  /// No description provided for @noCalculationMethodWithLocationData.
  ///
  /// In en, this message translates to:
  /// **'Could not find any calculation method with location data.'**
  String get noCalculationMethodWithLocationData;

  /// No description provided for @prayerSettings.
  ///
  /// In en, this message translates to:
  /// **'Prayer Settings'**
  String get prayerSettings;

  /// No description provided for @reminderSettings.
  ///
  /// In en, this message translates to:
  /// **'Reminder Settings'**
  String get reminderSettings;

  /// No description provided for @adjustReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Adjust Reminder Time'**
  String get adjustReminderTime;

  /// No description provided for @enforceAlarmSound.
  ///
  /// In en, this message translates to:
  /// **'Enforce Alarm\'s Sound'**
  String get enforceAlarmSound;

  /// No description provided for @enforceAlarmSoundDescription.
  ///
  /// In en, this message translates to:
  /// **'If enabled, This feature will play the alarm at the volume set here, even if your phone\'s sound is low. This ensures you don\'t miss the alarm due to low phone volume.'**
  String get enforceAlarmSoundDescription;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @atPrayerTime.
  ///
  /// In en, this message translates to:
  /// **'At prayer time'**
  String get atPrayerTime;

  /// No description provided for @minBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before'**
  String minBefore(int minutes);

  /// No description provided for @minAfter.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min after'**
  String minAfter(int minutes);

  /// No description provided for @prayerTimeIsAt.
  ///
  /// In en, this message translates to:
  /// **'{prayerName} is at {prayerTime}'**
  String prayerTimeIsAt(String prayerName, String prayerTime);

  /// No description provided for @itsTimeOf.
  ///
  /// In en, this message translates to:
  /// **'It\'s time of {prayerName}'**
  String itsTimeOf(String prayerName);

  /// No description provided for @stopTheAdhan.
  ///
  /// In en, this message translates to:
  /// **'Stop the Adhan'**
  String get stopTheAdhan;

  /// No description provided for @dateFoundEmpty.
  ///
  /// In en, this message translates to:
  /// **'{date} Found Empty'**
  String dateFoundEmpty(String date);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @left.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get left;

  /// No description provided for @reminderAdded.
  ///
  /// In en, this message translates to:
  /// **'Reminder for {prayerName} added'**
  String reminderAdded(String prayerName);

  /// No description provided for @allowNotificationPermission.
  ///
  /// In en, this message translates to:
  /// **'Please allow notification permission to use this feature'**
  String get allowNotificationPermission;

  /// No description provided for @reminderRemoved.
  ///
  /// In en, this message translates to:
  /// **'Reminder for {prayerName} removed'**
  String reminderRemoved(String prayerName);

  /// No description provided for @getPrayerTimesAndQibla.
  ///
  /// In en, this message translates to:
  /// **'Get Prayer Times and Qibla'**
  String get getPrayerTimesAndQibla;

  /// No description provided for @getPrayerTimesAndQiblaDescription.
  ///
  /// In en, this message translates to:
  /// **'Calculate Prayer Times and Qibla for Any Given Location.'**
  String get getPrayerTimesAndQiblaDescription;

  /// No description provided for @getFromGPS.
  ///
  /// In en, this message translates to:
  /// **'Get form GPS'**
  String get getFromGPS;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get or;

  /// No description provided for @selectYourCity.
  ///
  /// In en, this message translates to:
  /// **'Select you City'**
  String get selectYourCity;

  /// No description provided for @noteAboutGPS.
  ///
  /// In en, this message translates to:
  /// **'Note: If you don\'t want to use GPS or not feel secure, you can select your city.'**
  String get noteAboutGPS;

  /// No description provided for @downloadingLocationResources.
  ///
  /// In en, this message translates to:
  /// **'Downloading location resources...'**
  String get downloadingLocationResources;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @selectYourCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Your Country'**
  String get selectYourCountry;

  /// No description provided for @searchForACountry.
  ///
  /// In en, this message translates to:
  /// **'Search for a country'**
  String get searchForACountry;

  /// No description provided for @selectYourAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Select Your Administrator'**
  String get selectYourAdministrator;

  /// No description provided for @searchForAnAdministrator.
  ///
  /// In en, this message translates to:
  /// **'Search for a administrator'**
  String get searchForAnAdministrator;

  /// No description provided for @searchForACity.
  ///
  /// In en, this message translates to:
  /// **'Search for a city'**
  String get searchForACity;

  /// No description provided for @pleaseEnableLocationService.
  ///
  /// In en, this message translates to:
  /// **'Please enable location service'**
  String get pleaseEnableLocationService;

  /// No description provided for @donateUs.
  ///
  /// In en, this message translates to:
  /// **'Donate Us'**
  String get donateUs;

  /// No description provided for @underDevelopment.
  ///
  /// In en, this message translates to:
  /// **'Under development'**
  String get underDevelopment;

  /// No description provided for @versionLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get versionLoading;

  /// No description provided for @alQuran.
  ///
  /// In en, this message translates to:
  /// **'Al Quran'**
  String get alQuran;

  /// No description provided for @mainMenu.
  ///
  /// In en, this message translates to:
  /// **'Main Menu'**
  String get mainMenu;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinned;

  /// No description provided for @jumpToAyah.
  ///
  /// In en, this message translates to:
  /// **'Jump to Ayah'**
  String get jumpToAyah;

  /// No description provided for @shareMultipleAyah.
  ///
  /// In en, this message translates to:
  /// **'Share Multiple Ayah'**
  String get shareMultipleAyah;

  /// No description provided for @shareThisApp.
  ///
  /// In en, this message translates to:
  /// **'Share this App'**
  String get shareThisApp;

  /// No description provided for @giveRating.
  ///
  /// In en, this message translates to:
  /// **'Give Rating'**
  String get giveRating;

  /// No description provided for @bugReport.
  ///
  /// In en, this message translates to:
  /// **'Bug Report'**
  String get bugReport;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @aboutTheApp.
  ///
  /// In en, this message translates to:
  /// **'About the App'**
  String get aboutTheApp;

  /// No description provided for @resetTheApp.
  ///
  /// In en, this message translates to:
  /// **'Reset the App'**
  String get resetTheApp;

  /// No description provided for @resetAppWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset App Data'**
  String get resetAppWarningTitle;

  /// No description provided for @resetAppWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reset the app? All your data will be lost, and you will need to set up the app from the beginning.'**
  String get resetAppWarningMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @shareAppSubject.
  ///
  /// In en, this message translates to:
  /// **'Check out this Al Quran App!'**
  String get shareAppSubject;

  /// No description provided for @shareAppBody.
  ///
  /// In en, this message translates to:
  /// **'Assalamualaikum! Check out this Al Quran app for daily reading and reflection. It helps connect with Allah\'s words. Download here: {appLink}'**
  String shareAppBody(String appLink);

  /// No description provided for @openDrawerTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open Drawer'**
  String get openDrawerTooltip;

  /// No description provided for @quran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get quran;

  /// No description provided for @prayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get prayer;

  /// No description provided for @qibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qibla;

  /// No description provided for @audio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get audio;

  /// No description provided for @surah.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get surah;

  /// No description provided for @pages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get pages;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note:'**
  String get note;

  /// No description provided for @linkedAyahs.
  ///
  /// In en, this message translates to:
  /// **'Linked Ayahs:'**
  String get linkedAyahs;

  /// No description provided for @emptyNoteCollection.
  ///
  /// In en, this message translates to:
  /// **'This note collection is empty.\nAdd some notes to see them here.'**
  String get emptyNoteCollection;

  /// No description provided for @emptyPinnedCollection.
  ///
  /// In en, this message translates to:
  /// **'No Ayahs pinned to this collection yet.\nPin Ayahs to see them here.'**
  String get emptyPinnedCollection;

  /// No description provided for @noContentAvailable.
  ///
  /// In en, this message translates to:
  /// **'No content available.'**
  String get noContentAvailable;

  /// No description provided for @failedToLoadCollections.
  ///
  /// In en, this message translates to:
  /// **'Failed to load collections: {error}'**
  String failedToLoadCollections(String error);

  /// No description provided for @searchByCollectionName.
  ///
  /// In en, this message translates to:
  /// **'Search By {collectionType} Name...'**
  String searchByCollectionName(String collectionType);

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @noCollectionAddedYet.
  ///
  /// In en, this message translates to:
  /// **'No {collectionType} added yet'**
  String noCollectionAddedYet(String collectionType);

  /// No description provided for @pinnedItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pinned items'**
  String pinnedItemsCount(int count);

  /// No description provided for @notesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} notes'**
  String notesCount(int count);

  /// No description provided for @emptyNameNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Empty name not allowed'**
  String get emptyNameNotAllowed;

  /// No description provided for @updatedTo.
  ///
  /// In en, this message translates to:
  /// **'Updated to {collectionName}'**
  String updatedTo(String collectionName);

  /// No description provided for @changeName.
  ///
  /// In en, this message translates to:
  /// **'Change Name'**
  String get changeName;

  /// No description provided for @changeColor.
  ///
  /// In en, this message translates to:
  /// **'Change Color'**
  String get changeColor;

  /// No description provided for @colorUpdated.
  ///
  /// In en, this message translates to:
  /// **'Color updated'**
  String get colorUpdated;

  /// No description provided for @collectionDeleted.
  ///
  /// In en, this message translates to:
  /// **'{collectionName} Deleted'**
  String collectionDeleted(String collectionName);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @collectionNameCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Collection name cannot be empty.'**
  String get collectionNameCannotBeEmpty;

  /// No description provided for @addedNewCollection.
  ///
  /// In en, this message translates to:
  /// **'Added New Collection'**
  String get addedNewCollection;

  /// No description provided for @ayahCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Ayah'**
  String ayahCount(int count);

  /// No description provided for @byNameAtoZ.
  ///
  /// In en, this message translates to:
  /// **'Name A-Z'**
  String get byNameAtoZ;

  /// No description provided for @byNameZtoA.
  ///
  /// In en, this message translates to:
  /// **'Name Z-A'**
  String get byNameZtoA;

  /// No description provided for @byElementNumberAscending.
  ///
  /// In en, this message translates to:
  /// **'Element Number Ascending'**
  String get byElementNumberAscending;

  /// No description provided for @byElementNumberDescending.
  ///
  /// In en, this message translates to:
  /// **'Element Number Descending'**
  String get byElementNumberDescending;

  /// No description provided for @byUpdateDateAscending.
  ///
  /// In en, this message translates to:
  /// **'Update Date Ascending'**
  String get byUpdateDateAscending;

  /// No description provided for @byUpdateDateDescending.
  ///
  /// In en, this message translates to:
  /// **'Update Date Descending'**
  String get byUpdateDateDescending;

  /// No description provided for @byCreateDateAscending.
  ///
  /// In en, this message translates to:
  /// **'Create Date Ascending'**
  String get byCreateDateAscending;

  /// No description provided for @byCreateDateDescending.
  ///
  /// In en, this message translates to:
  /// **'Create Date Descending'**
  String get byCreateDateDescending;

  /// No description provided for @translationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Translation Not Found'**
  String get translationNotFound;

  /// No description provided for @translationTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation:'**
  String get translationTitle;

  /// No description provided for @footNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Foot Note:'**
  String get footNoteTitle;

  /// No description provided for @wordByWordTranslation.
  ///
  /// In en, this message translates to:
  /// **'Word by Word Translation:'**
  String get wordByWordTranslation;

  /// No description provided for @tafsirButton.
  ///
  /// In en, this message translates to:
  /// **'Tafsir'**
  String get tafsirButton;

  /// No description provided for @shareButton.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareButton;

  /// No description provided for @addNoteButton.
  ///
  /// In en, this message translates to:
  /// **'Add Note'**
  String get addNoteButton;

  /// No description provided for @pinToCollectionButton.
  ///
  /// In en, this message translates to:
  /// **'Pin to Collection'**
  String get pinToCollectionButton;

  /// No description provided for @shareAsText.
  ///
  /// In en, this message translates to:
  /// **'Share as Text'**
  String get shareAsText;

  /// No description provided for @copiedWithTafsir.
  ///
  /// In en, this message translates to:
  /// **'Copied with Tafsir'**
  String get copiedWithTafsir;

  /// No description provided for @shareAsImage.
  ///
  /// In en, this message translates to:
  /// **'Share as Image'**
  String get shareAsImage;

  /// No description provided for @shareWithTafsir.
  ///
  /// In en, this message translates to:
  /// **'Share with Tafsir'**
  String get shareWithTafsir;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFound;

  /// No description provided for @noteContentCannotBeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Note content cannot be empty.'**
  String get noteContentCannotBeEmpty;

  /// No description provided for @noteSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Note saved successfully!'**
  String get noteSavedSuccessfully;

  /// No description provided for @selectCollections.
  ///
  /// In en, this message translates to:
  /// **'Select Collections'**
  String get selectCollections;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add Note'**
  String get addNote;

  /// No description provided for @writeCollectionName.
  ///
  /// In en, this message translates to:
  /// **'Write collection name...'**
  String get writeCollectionName;

  /// No description provided for @noCollectionsYetAddANewOne.
  ///
  /// In en, this message translates to:
  /// **'No collections yet. Add a new one!'**
  String get noCollectionsYetAddANewOne;

  /// No description provided for @pleaseWriteYourNoteFirst.
  ///
  /// In en, this message translates to:
  /// **'Please write your note first.'**
  String get pleaseWriteYourNoteFirst;

  /// No description provided for @noCollectionSelected.
  ///
  /// In en, this message translates to:
  /// **'No Collection selected'**
  String get noCollectionSelected;

  /// No description provided for @saveNote.
  ///
  /// In en, this message translates to:
  /// **'Save Note'**
  String get saveNote;

  /// No description provided for @nextSelectCollections.
  ///
  /// In en, this message translates to:
  /// **'Next: Select Collections'**
  String get nextSelectCollections;

  /// No description provided for @addToPinned.
  ///
  /// In en, this message translates to:
  /// **'Add To Pinned'**
  String get addToPinned;

  /// No description provided for @pinnedSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Pinned saved successfully!'**
  String get pinnedSavedSuccessfully;

  /// No description provided for @savePinned.
  ///
  /// In en, this message translates to:
  /// **'Save Pinned'**
  String get savePinned;

  /// No description provided for @closeAudioController.
  ///
  /// In en, this message translates to:
  /// **'Close Audio Controller'**
  String get closeAudioController;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @rewind.
  ///
  /// In en, this message translates to:
  /// **'Rewind'**
  String get rewind;

  /// No description provided for @fastForward.
  ///
  /// In en, this message translates to:
  /// **'Fast Forward'**
  String get fastForward;

  /// No description provided for @playNextAyah.
  ///
  /// In en, this message translates to:
  /// **'Play Next Ayah'**
  String get playNextAyah;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @playAsPlaylist.
  ///
  /// In en, this message translates to:
  /// **'Play As Playlist'**
  String get playAsPlaylist;

  /// No description provided for @style.
  ///
  /// In en, this message translates to:
  /// **'Style: {style}'**
  String style(String style);

  /// No description provided for @stopAndClose.
  ///
  /// In en, this message translates to:
  /// **'Stop & Close'**
  String get stopAndClose;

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

  /// No description provided for @selectReciter.
  ///
  /// In en, this message translates to:
  /// **'Select Reciter'**
  String get selectReciter;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String source(String source);

  /// No description provided for @newText.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newText;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @cacheNotFound.
  ///
  /// In en, this message translates to:
  /// **'Cache Not Found'**
  String get cacheNotFound;

  /// No description provided for @cacheSize.
  ///
  /// In en, this message translates to:
  /// **'Cache Size'**
  String get cacheSize;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String error(String error);

  /// No description provided for @clean.
  ///
  /// In en, this message translates to:
  /// **'Clean'**
  String get clean;

  /// No description provided for @lastModified.
  ///
  /// In en, this message translates to:
  /// **'Last Modified'**
  String get lastModified;

  /// No description provided for @oneYearAgo.
  ///
  /// In en, this message translates to:
  /// **'1 Year ago'**
  String get oneYearAgo;

  /// No description provided for @monthsAgo.
  ///
  /// In en, this message translates to:
  /// **'{number} Months ago'**
  String monthsAgo(String number);

  /// No description provided for @weeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{number} Weeks ago'**
  String weeksAgo(String number);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{number} Days ago'**
  String daysAgo(String number);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hour} Hours ago'**
  String hoursAgo(int hour);

  /// No description provided for @aboutAlQuran.
  ///
  /// In en, this message translates to:
  /// **'About Al Quran'**
  String get aboutAlQuran;

  /// No description provided for @appFullName.
  ///
  /// In en, this message translates to:
  /// **'Al Quran (Tafsir, Prayer, Qibla, Audio)'**
  String get appFullName;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'A comprehensive Islamic application for Android, iOS, MacOS, Web, Linux and Windows, offering Quran reading with Tafsir & multiple translations (including word-by-word), worldwide prayer times with notifications, Qibla compass, and synchronized word-by-word audio recitation.'**
  String get appDescription;

  /// No description provided for @dataSourcesNote.
  ///
  /// In en, this message translates to:
  /// **'Note: Quran texts, Tafsir, translations, and audio resources are sourced from Quran.com, Everyayah.com, and other verified open sources.'**
  String get dataSourcesNote;

  /// No description provided for @adFreePromise.
  ///
  /// In en, this message translates to:
  /// **'This app has been built to seek the pleasure of Allah. Therefore, it is and always will be completely Ad-Free.'**
  String get adFreePromise;

  /// No description provided for @coreFeatures.
  ///
  /// In en, this message translates to:
  /// **'Core Features'**
  String get coreFeatures;

  /// No description provided for @coreFeaturesDescription.
  ///
  /// In en, this message translates to:
  /// **'Explore the key functionalities that make Al Quran v3 an indispensable tool for your daily Islamic practices:'**
  String get coreFeaturesDescription;

  /// No description provided for @prayerTimesTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times & Alerts'**
  String get prayerTimesTitle;

  /// No description provided for @prayerTimesDescription.
  ///
  /// In en, this message translates to:
  /// **'Accurate prayer timings for any location worldwide using various calculation methods. Set reminders with Adhan notifications.'**
  String get prayerTimesDescription;

  /// No description provided for @qiblaDirectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Qibla Direction'**
  String get qiblaDirectionTitle;

  /// No description provided for @qiblaDirectionDescription.
  ///
  /// In en, this message translates to:
  /// **'Easily find the Qibla direction with a clear and accurate compass view.'**
  String get qiblaDirectionDescription;

  /// No description provided for @translationTafsirTitle.
  ///
  /// In en, this message translates to:
  /// **'Quran Translation & Tafsir'**
  String get translationTafsirTitle;

  /// No description provided for @translationTafsirDescription.
  ///
  /// In en, this message translates to:
  /// **'Access 120+ translation books (including word-by-word) in 69 languages, and 30+ Tafsir books.'**
  String get translationTafsirDescription;

  /// No description provided for @wordByWordAudioTitle.
  ///
  /// In en, this message translates to:
  /// **'Word by Word Audio & Highlighting'**
  String get wordByWordAudioTitle;

  /// No description provided for @wordByWordAudioDescription.
  ///
  /// In en, this message translates to:
  /// **'Follow along with synchronized word-by-word audio recitation and highlighting for an immersive learning experience.'**
  String get wordByWordAudioDescription;

  /// No description provided for @ayahAudioRecitationTitle.
  ///
  /// In en, this message translates to:
  /// **'Ayah Audio Recitation'**
  String get ayahAudioRecitationTitle;

  /// No description provided for @ayahAudioRecitationDescription.
  ///
  /// In en, this message translates to:
  /// **'Listen to full Ayah recitations from over 40+ renowned reciters.'**
  String get ayahAudioRecitationDescription;

  /// No description provided for @notesCloudBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes with Cloud Backup'**
  String get notesCloudBackupTitle;

  /// No description provided for @notesCloudBackupDescription.
  ///
  /// In en, this message translates to:
  /// **'Save personal notes and reflections, securely backed up to the cloud (feature in development/coming soon).'**
  String get notesCloudBackupDescription;

  /// No description provided for @crossPlatformSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Cross-Platform Support'**
  String get crossPlatformSupportTitle;

  /// No description provided for @crossPlatformSupportDescription.
  ///
  /// In en, this message translates to:
  /// **'Supported on Android, Web, Linux, and Windows.'**
  String get crossPlatformSupportDescription;

  /// No description provided for @backgroundAudioPlaybackTitle.
  ///
  /// In en, this message translates to:
  /// **'Background Audio Playback'**
  String get backgroundAudioPlaybackTitle;

  /// No description provided for @backgroundAudioPlaybackDescription.
  ///
  /// In en, this message translates to:
  /// **'Continue listening to Quran recitation even when the app is in the background.'**
  String get backgroundAudioPlaybackDescription;

  /// No description provided for @audioDataCachingTitle.
  ///
  /// In en, this message translates to:
  /// **'Audio & Data Caching'**
  String get audioDataCachingTitle;

  /// No description provided for @audioDataCachingDescription.
  ///
  /// In en, this message translates to:
  /// **'Improved playback and offline capabilities with robust audio and Quran data caching.'**
  String get audioDataCachingDescription;

  /// No description provided for @minimalisticInterfaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Minimalistic & Clean Interface'**
  String get minimalisticInterfaceTitle;

  /// No description provided for @minimalisticInterfaceDescription.
  ///
  /// In en, this message translates to:
  /// **'Easy to navigate interface with focus on user experience and readability.'**
  String get minimalisticInterfaceDescription;

  /// No description provided for @optimizedPerformanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Optimized Performance & Size'**
  String get optimizedPerformanceTitle;

  /// No description provided for @optimizedPerformanceDescription.
  ///
  /// In en, this message translates to:
  /// **'A feature-rich application designed to be lightweight and performant.'**
  String get optimizedPerformanceDescription;

  /// No description provided for @languageSupport.
  ///
  /// In en, this message translates to:
  /// **'Language Support'**
  String get languageSupport;

  /// No description provided for @languageSupportDescription.
  ///
  /// In en, this message translates to:
  /// **'This application is designed to be accessible to a global audience with support for the following languages (and more are continuously being added):'**
  String get languageSupportDescription;

  /// No description provided for @technologyAndResources.
  ///
  /// In en, this message translates to:
  /// **'Technology & Resources'**
  String get technologyAndResources;

  /// No description provided for @technologyAndResourcesDescription.
  ///
  /// In en, this message translates to:
  /// **'This app is built using cutting-edge technologies and reliable resources:'**
  String get technologyAndResourcesDescription;

  /// No description provided for @flutterFrameworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Flutter Framework'**
  String get flutterFrameworkTitle;

  /// No description provided for @flutterFrameworkDescription.
  ///
  /// In en, this message translates to:
  /// **'Built with Flutter for a beautiful, natively compiled, multi-platform experience from a single codebase.'**
  String get flutterFrameworkDescription;

  /// No description provided for @advancedAudioEngineTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced Audio Engine'**
  String get advancedAudioEngineTitle;

  /// No description provided for @advancedAudioEngineDescription.
  ///
  /// In en, this message translates to:
  /// **'Powered by the `just_audio` and `just_audio_background` Flutter packages for robust audio playback and control.'**
  String get advancedAudioEngineDescription;

  /// No description provided for @reliableQuranDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Reliable Quran Data'**
  String get reliableQuranDataTitle;

  /// No description provided for @reliableQuranDataDescription.
  ///
  /// In en, this message translates to:
  /// **'Al Quran texts, translations, tafsirs, and audio are sourced from verified open APIs and databases like Quran.com & Everyayah.com.'**
  String get reliableQuranDataDescription;

  /// No description provided for @prayerTimeEngineTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer Time Engine'**
  String get prayerTimeEngineTitle;

  /// No description provided for @prayerTimeEngineDescription.
  ///
  /// In en, this message translates to:
  /// **'Utilizes established calculation methods for accurate prayer times. Notifications handled by `flutter_local_notifications` and background tasks.'**
  String get prayerTimeEngineDescription;

  /// No description provided for @crossPlatformSupport.
  ///
  /// In en, this message translates to:
  /// **'Cross Platform Support'**
  String get crossPlatformSupport;

  /// No description provided for @crossPlatformSupportDescription2.
  ///
  /// In en, this message translates to:
  /// **'Enjoy seamless access across various platforms:'**
  String get crossPlatformSupportDescription2;

  /// No description provided for @android.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get android;

  /// No description provided for @ios.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get ios;

  /// No description provided for @macos.
  ///
  /// In en, this message translates to:
  /// **'macOS'**
  String get macos;

  /// No description provided for @web.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get web;

  /// No description provided for @linux.
  ///
  /// In en, this message translates to:
  /// **'Linux'**
  String get linux;

  /// No description provided for @windows.
  ///
  /// In en, this message translates to:
  /// **'Windows'**
  String get windows;

  /// No description provided for @ourLifetimePromise.
  ///
  /// In en, this message translates to:
  /// **'Our Lifetime Promise'**
  String get ourLifetimePromise;

  /// No description provided for @lifetimePromiseDescription.
  ///
  /// In en, this message translates to:
  /// **'I personally promise to provide continuous support and maintenance for this application throughout my life, In Sha Allah. My goal is to ensure this app remains a beneficial resource for the Ummah for years to come.'**
  String get lifetimePromiseDescription;

  /// No description provided for @fajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get fajr;

  /// No description provided for @sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// No description provided for @noon.
  ///
  /// In en, this message translates to:
  /// **'Noon'**
  String get noon;

  /// No description provided for @dhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get dhuhr;

  /// No description provided for @asr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get asr;

  /// No description provided for @sunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get sunset;

  /// No description provided for @maghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get maghrib;

  /// No description provided for @isha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get isha;

  /// No description provided for @midnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get midnight;

  /// No description provided for @alarm.
  ///
  /// In en, this message translates to:
  /// **'Alarm'**
  String get alarm;

  /// No description provided for @notification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notification;

  /// No description provided for @formattedAddress.
  ///
  /// In en, this message translates to:
  /// **'{subAdministrativeArea}, {administrativeArea}, {country}'**
  String formattedAddress(
    String subAdministrativeArea,
    String administrativeArea,
    String country,
  );

  /// No description provided for @quranScriptTajweed.
  ///
  /// In en, this message translates to:
  /// **'Tajweed'**
  String get quranScriptTajweed;

  /// No description provided for @quranScriptUthmani.
  ///
  /// In en, this message translates to:
  /// **'Uthmani'**
  String get quranScriptUthmani;

  /// No description provided for @quranScriptIndopak.
  ///
  /// In en, this message translates to:
  /// **'Indopak'**
  String get quranScriptIndopak;

  /// No description provided for @sajdaAyah.
  ///
  /// In en, this message translates to:
  /// **'Sajda Ayah'**
  String get sajdaAyah;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @notificationScheduleWarning.
  ///
  /// In en, this message translates to:
  /// **'Note: Scheduled Notification or Reminder can be missed due to your phone\'s OS background process restrictions. For example: Vivo\'s Origin OS, Samsung\'s One UI, Oppo\'s ColorOS etc. are sometimes kills scheduled Notification or Reminder . Please check your OS settings for make app not restricted from background process.'**
  String get notificationScheduleWarning;

  /// No description provided for @scrollWithRecitation.
  ///
  /// In en, this message translates to:
  /// **'Scroll with Recitation'**
  String get scrollWithRecitation;

  /// No description provided for @quickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get quickAccess;

  /// No description provided for @initiallyScrollAyah.
  ///
  /// In en, this message translates to:
  /// **'Initially scroll to ayah'**
  String get initiallyScrollAyah;

  /// No description provided for @tajweedGuide.
  ///
  /// In en, this message translates to:
  /// **'Tajweed Guide'**
  String get tajweedGuide;

  /// No description provided for @scrollWithRecitationDesc.
  ///
  /// In en, this message translates to:
  /// **'When enabled, the Quran ayah will automatically scroll in sync with the audio recitation.'**
  String get scrollWithRecitationDesc;

  /// No description provided for @configuration.
  ///
  /// In en, this message translates to:
  /// **'Configuration'**
  String get configuration;

  /// No description provided for @restoreFromBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore From Backup'**
  String get restoreFromBackup;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @useAudioStream.
  ///
  /// In en, this message translates to:
  /// **'Use Audio Stream'**
  String get useAudioStream;

  /// No description provided for @useAudioStreamDesc.
  ///
  /// In en, this message translates to:
  /// **'Stream audio directly from the internet instead of downloading.'**
  String get useAudioStreamDesc;

  /// No description provided for @notUseAudioStreamDesc.
  ///
  /// In en, this message translates to:
  /// **'Download audio for offline use and reduce data consumption.'**
  String get notUseAudioStreamDesc;

  /// No description provided for @audioSettings.
  ///
  /// In en, this message translates to:
  /// **'Audio Settings'**
  String get audioSettings;

  /// No description provided for @playbackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback Speed'**
  String get playbackSpeed;

  /// No description provided for @playbackSpeedDesc.
  ///
  /// In en, this message translates to:
  /// **'Adjust the speed of the Quran Recitation.'**
  String get playbackSpeedDesc;

  /// No description provided for @waitForCurrentDownloadToFinish.
  ///
  /// In en, this message translates to:
  /// **'Please wait for the current download to finish.'**
  String get waitForCurrentDownloadToFinish;

  /// No description provided for @areYouSure.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get areYouSure;

  /// No description provided for @checkYourInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection.'**
  String get checkYourInternetConnection;

  /// No description provided for @audioDownloadAlert.
  ///
  /// In en, this message translates to:
  /// **'Need to download {requiredDownload} of {totalVersesCount} ayahs.'**
  String audioDownloadAlert(int requiredDownload, int totalVersesCount);

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @audioDownload.
  ///
  /// In en, this message translates to:
  /// **'Audio Download'**
  String get audioDownload;

  /// No description provided for @am.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get am;

  /// No description provided for @pm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get pm;

  /// No description provided for @optimizingQuranScript.
  ///
  /// In en, this message translates to:
  /// **'Optimizing Quran Script'**
  String get optimizingQuranScript;

  /// No description provided for @supportOnGithub.
  ///
  /// In en, this message translates to:
  /// **'Support on GitHub'**
  String get supportOnGithub;

  /// No description provided for @forbiddenSalatTimes.
  ///
  /// In en, this message translates to:
  /// **'Forbidden Salat Times'**
  String get forbiddenSalatTimes;

  /// No description provided for @prayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times'**
  String get prayerTimes;

  /// No description provided for @hanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get hanafi;

  /// No description provided for @shafie.
  ///
  /// In en, this message translates to:
  /// **'Shafie'**
  String get shafie;

  /// No description provided for @suhurEnd.
  ///
  /// In en, this message translates to:
  /// **'Suhur End'**
  String get suhurEnd;

  /// No description provided for @iftarStart.
  ///
  /// In en, this message translates to:
  /// **'Iftar Start'**
  String get iftarStart;

  /// No description provided for @tahajjudStart.
  ///
  /// In en, this message translates to:
  /// **'Tahajjud Start'**
  String get tahajjudStart;

  /// No description provided for @tahajjud.
  ///
  /// In en, this message translates to:
  /// **'Tahajjud'**
  String get tahajjud;

  /// No description provided for @dhuha.
  ///
  /// In en, this message translates to:
  /// **'Dhuha'**
  String get dhuha;

  /// No description provided for @indopakFont.
  ///
  /// In en, this message translates to:
  /// **'Indopak Font'**
  String get indopakFont;

  /// No description provided for @uthmaniFont.
  ///
  /// In en, this message translates to:
  /// **'Uthmani Font'**
  String get uthmaniFont;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @goToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get goToSettings;

  /// No description provided for @scriptSettingsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Script Settings Updated'**
  String get scriptSettingsUpdated;

  /// No description provided for @scriptSettingsUpdatedDescription.
  ///
  /// In en, this message translates to:
  /// **'We have simplified our script options and added more fonts.'**
  String get scriptSettingsUpdatedDescription;

  /// No description provided for @enterPageNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a page number between 1 and 604'**
  String get enterPageNumber;

  /// No description provided for @deleteMushafData.
  ///
  /// In en, this message translates to:
  /// **'Delete Mushaf Data'**
  String get deleteMushafData;

  /// No description provided for @deleteMushafDataDescription.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all Mushaf data?'**
  String get deleteMushafDataDescription;

  /// No description provided for @invalidPage.
  ///
  /// In en, this message translates to:
  /// **'Invalid page (1-604)'**
  String get invalidPage;

  /// No description provided for @goToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to Page'**
  String get goToPage;

  /// No description provided for @resources.
  ///
  /// In en, this message translates to:
  /// **'Resources'**
  String get resources;

  /// No description provided for @mushaf.
  ///
  /// In en, this message translates to:
  /// **'Mushaf'**
  String get mushaf;

  /// No description provided for @circleJojomInQuranScript.
  ///
  /// In en, this message translates to:
  /// **'Circle Jojom/Sukun in Quran Script'**
  String get circleJojomInQuranScript;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @warningMessageOnIndopakTajweedEnable.
  ///
  /// In en, this message translates to:
  /// **'We found some rendering issues on indopak tajweed color on some fonts. So, you could see inconsistency over script color rendering. Are you sure you want to apply tajweed on indopak?'**
  String get warningMessageOnIndopakTajweedEnable;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// No description provided for @hijri.
  ///
  /// In en, this message translates to:
  /// **'Hijri'**
  String get hijri;

  /// No description provided for @gregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get gregorian;

  /// No description provided for @prayerTimesCalender.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times Calender'**
  String get prayerTimesCalender;

  /// No description provided for @allowLocation.
  ///
  /// In en, this message translates to:
  /// **'Allow Location'**
  String get allowLocation;

  /// No description provided for @allowLocationDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatically updates prayer times.'**
  String get allowLocationDescription;

  /// No description provided for @manualLocation.
  ///
  /// In en, this message translates to:
  /// **'Manual Location'**
  String get manualLocation;

  /// No description provided for @manualLocationDescription.
  ///
  /// In en, this message translates to:
  /// **'Manually select the country and city. You need to update the location if you change city.'**
  String get manualLocationDescription;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get selectLocation;

  /// No description provided for @selectCountry.
  ///
  /// In en, this message translates to:
  /// **'Select Country'**
  String get selectCountry;

  /// No description provided for @selectCity.
  ///
  /// In en, this message translates to:
  /// **'Select City'**
  String get selectCity;

  /// No description provided for @sunRising.
  ///
  /// In en, this message translates to:
  /// **'Sun Rising'**
  String get sunRising;

  /// No description provided for @sunSetting.
  ///
  /// In en, this message translates to:
  /// **'Sun Setting'**
  String get sunSetting;

  /// No description provided for @sunTopOfTheHead.
  ///
  /// In en, this message translates to:
  /// **'Sun Top of the Head'**
  String get sunTopOfTheHead;

  /// No description provided for @salatTime.
  ///
  /// In en, this message translates to:
  /// **'Salat Time'**
  String get salatTime;

  /// No description provided for @forbiddenSalatTime.
  ///
  /// In en, this message translates to:
  /// **'Forbidden Salat Time'**
  String get forbiddenSalatTime;

  /// No description provided for @translationDatabase.
  ///
  /// In en, this message translates to:
  /// **'Translation Database'**
  String get translationDatabase;

  /// No description provided for @translationDatabaseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Downloading selected translation text'**
  String get translationDatabaseSubtitle;

  /// No description provided for @tafsirCommentary.
  ///
  /// In en, this message translates to:
  /// **'Tafsir Commentary'**
  String get tafsirCommentary;

  /// No description provided for @tafsirCommentarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Preparing scholarly tafsir resources'**
  String get tafsirCommentarySubtitle;

  /// No description provided for @wordByWordAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Word-by-Word Analysis'**
  String get wordByWordAnalysis;

  /// No description provided for @wordByWordAnalysisSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Setting up vocabulary breakdown'**
  String get wordByWordAnalysisSubtitle;

  /// No description provided for @audioRecitationSegments.
  ///
  /// In en, this message translates to:
  /// **'Audio Recitation Segments'**
  String get audioRecitationSegments;

  /// No description provided for @audioRecitationSegmentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configuring ayah timing segments'**
  String get audioRecitationSegmentsSubtitle;

  /// No description provided for @locationQiblaMetadata.
  ///
  /// In en, this message translates to:
  /// **'Location & Qibla Metadata'**
  String get locationQiblaMetadata;

  /// No description provided for @locationQiblaMetadataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Downloading global city location data'**
  String get locationQiblaMetadataSubtitle;

  /// No description provided for @preparingResources.
  ///
  /// In en, this message translates to:
  /// **'Preparing resources...'**
  String get preparingResources;

  /// No description provided for @setupCompletedOpeningQuran.
  ///
  /// In en, this message translates to:
  /// **'Setup completed! Opening Al-Quran...'**
  String get setupCompletedOpeningQuran;

  /// No description provided for @unexpectedErrorSetup.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred during setup.'**
  String get unexpectedErrorSetup;

  /// No description provided for @heading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get heading;

  /// No description provided for @alignedWithKaaba.
  ///
  /// In en, this message translates to:
  /// **'Aligned with Kaaba'**
  String get alignedWithKaaba;

  /// No description provided for @turnRight.
  ///
  /// In en, this message translates to:
  /// **'Turn {degrees}° Right'**
  String turnRight(Object degrees);

  /// No description provided for @turnLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn {degrees}° Left'**
  String turnLeft(Object degrees);

  /// No description provided for @streamingAndNetwork.
  ///
  /// In en, this message translates to:
  /// **'Streaming & Network'**
  String get streamingAndNetwork;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @activeNow.
  ///
  /// In en, this message translates to:
  /// **'Active Now'**
  String get activeNow;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hours;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutes;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'Seconds'**
  String get seconds;

  /// No description provided for @fastingAndVoluntaryTimes.
  ///
  /// In en, this message translates to:
  /// **'Fasting & Voluntary Times'**
  String get fastingAndVoluntaryTimes;

  /// No description provided for @imsak.
  ///
  /// In en, this message translates to:
  /// **'Imsak'**
  String get imsak;

  /// No description provided for @ishraqAndDuha.
  ///
  /// In en, this message translates to:
  /// **'Ishraq & Duha'**
  String get ishraqAndDuha;

  /// No description provided for @lastThirdOfNight.
  ///
  /// In en, this message translates to:
  /// **'Last 3rd of Night'**
  String get lastThirdOfNight;

  /// No description provided for @awqatAlNahy.
  ///
  /// In en, this message translates to:
  /// **'Forbidden Prayer Times (Awqat al-Nahy)'**
  String get awqatAlNahy;

  /// No description provided for @forbiddenSunriseDescription.
  ///
  /// In en, this message translates to:
  /// **'From sunrise until the sun rises the height of a spear (~15 mins)'**
  String get forbiddenSunriseDescription;

  /// No description provided for @forbiddenNoonDescription.
  ///
  /// In en, this message translates to:
  /// **'When the sun is at its zenith until Dhuhr starts (~8 mins)'**
  String get forbiddenNoonDescription;

  /// No description provided for @forbiddenSunsetDescription.
  ///
  /// In en, this message translates to:
  /// **'When the sun turns yellow until Maghrib begins (~15 mins)'**
  String get forbiddenSunsetDescription;

  /// No description provided for @forbiddenTimesHadith.
  ///
  /// In en, this message translates to:
  /// **'According to authentic Hadith in Sahih Muslim (832), \'Uqbah ibn \'Amir al-Juhani said:\n\n\"There are three times at which the Messenger of Allah (peace and blessings be upon him) forbade us to pray or to bury our dead:\n1. When the sun begins to rise until it is fully risen (~15 mins after sunrise).\n2. When the sun is at its height at midday until it has passed the meridian (~8-10 mins before Dhuhr).\n3. When the sun begins to set until it has completely set (~15 mins before Maghrib).\"'**
  String get forbiddenTimesHadith;

  /// No description provided for @readMoreOnIslamQA.
  ///
  /// In en, this message translates to:
  /// **'Read Complete Fatawa on IslamQA'**
  String get readMoreOnIslamQA;

  /// No description provided for @asrJurisprudence.
  ///
  /// In en, this message translates to:
  /// **'Asr Jurisprudence (Madhab)'**
  String get asrJurisprudence;

  /// No description provided for @shafieDescription.
  ///
  /// In en, this message translates to:
  /// **'Standard (Shafi\'i, Maliki, Hanbali)'**
  String get shafieDescription;

  /// No description provided for @hanafiDescription.
  ///
  /// In en, this message translates to:
  /// **'Hanafi School of Thought'**
  String get hanafiDescription;

  /// No description provided for @shafieShadow.
  ///
  /// In en, this message translates to:
  /// **'Standard (Shadow 1x)'**
  String get shafieShadow;

  /// No description provided for @hanafiShadow.
  ///
  /// In en, this message translates to:
  /// **'Hanafi (Shadow 2x)'**
  String get hanafiShadow;

  /// No description provided for @calculationAndJurisprudence.
  ///
  /// In en, this message translates to:
  /// **'Calculation & Jurisprudence'**
  String get calculationAndJurisprudence;

  /// No description provided for @notificationsAndAudio.
  ///
  /// In en, this message translates to:
  /// **'Notifications & Audio'**
  String get notificationsAndAudio;

  /// No description provided for @enablePrayerReminders.
  ///
  /// In en, this message translates to:
  /// **'Enable Prayer Reminders'**
  String get enablePrayerReminders;

  /// No description provided for @enablePrayerRemindersDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive notification alerts for all upcoming prayer times.'**
  String get enablePrayerRemindersDescription;

  /// No description provided for @adjustReminderTimingDescription.
  ///
  /// In en, this message translates to:
  /// **'Adjust individual prayer reminder timing (+/- minutes from actual prayer start).'**
  String get adjustReminderTimingDescription;

  /// No description provided for @exactTime.
  ///
  /// In en, this message translates to:
  /// **'Exact Time'**
  String get exactTime;

  /// No description provided for @actualTime.
  ///
  /// In en, this message translates to:
  /// **'Actual: {time}'**
  String actualTime(String time);

  /// No description provided for @jumpToToday.
  ///
  /// In en, this message translates to:
  /// **'Jump to Today'**
  String get jumpToToday;

  /// No description provided for @dateAndHijri.
  ///
  /// In en, this message translates to:
  /// **'Date / Hijri'**
  String get dateAndHijri;

  /// No description provided for @selectedLocation.
  ///
  /// In en, this message translates to:
  /// **'Selected Location'**
  String get selectedLocation;

  /// No description provided for @nextPrayerLabel.
  ///
  /// In en, this message translates to:
  /// **'Next: {prayerName}'**
  String nextPrayerLabel(String prayerName);

  /// No description provided for @currentPrayerLabel.
  ///
  /// In en, this message translates to:
  /// **'Now: {prayerName}'**
  String currentPrayerLabel(String prayerName);

  /// No description provided for @startsAt.
  ///
  /// In en, this message translates to:
  /// **'{prayerName} starts at {time}'**
  String startsAt(String prayerName, String time);

  /// No description provided for @continueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue Reading'**
  String get continueReading;

  /// No description provided for @lastRead.
  ///
  /// In en, this message translates to:
  /// **'Last Read'**
  String get lastRead;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @startReading.
  ///
  /// In en, this message translates to:
  /// **'Start Reading'**
  String get startReading;

  /// No description provided for @verses.
  ///
  /// In en, this message translates to:
  /// **'Verses'**
  String get verses;

  /// No description provided for @ayah.
  ///
  /// In en, this message translates to:
  /// **'Ayah'**
  String get ayah;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @searchAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get searchAll;

  /// No description provided for @searchArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get searchArabic;

  /// No description provided for @searchQuranHint.
  ///
  /// In en, this message translates to:
  /// **'Search Quran, Surah, 2:255, Translation...'**
  String get searchQuranHint;

  /// No description provided for @searchFiltersAndOptions.
  ///
  /// In en, this message translates to:
  /// **'Search Filters & Options'**
  String get searchFiltersAndOptions;

  /// No description provided for @exactPhrase.
  ///
  /// In en, this message translates to:
  /// **'Exact Phrase'**
  String get exactPhrase;

  /// No description provided for @surahsFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Surah found} other{{count} Surahs found}}'**
  String surahsFound(int count);

  /// No description provided for @ayahsFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Ayah found} other{{count} Ayahs found}}'**
  String ayahsFound(int count);

  /// No description provided for @noMatchingSurahs.
  ///
  /// In en, this message translates to:
  /// **'No Surahs matching \"{query}\"'**
  String noMatchingSurahs(String query);

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @trySearchingFor.
  ///
  /// In en, this message translates to:
  /// **'Try searching for a Surah name, verse number (e.g. 2:255), or topics'**
  String get trySearchingFor;

  /// No description provided for @allSurahsCount.
  ///
  /// In en, this message translates to:
  /// **'All Surahs ({count})'**
  String allSurahsCount(int count);

  /// No description provided for @activeShortcutsCount.
  ///
  /// In en, this message translates to:
  /// **'Active Shortcuts ({count})'**
  String activeShortcutsCount(int count);

  /// No description provided for @noActiveShortcuts.
  ///
  /// In en, this message translates to:
  /// **'No active shortcuts found'**
  String get noActiveShortcuts;

  /// No description provided for @customize.
  ///
  /// In en, this message translates to:
  /// **'Customize'**
  String get customize;

  /// No description provided for @bismillahPreview.
  ///
  /// In en, this message translates to:
  /// **'Bismillah Preview'**
  String get bismillahPreview;

  /// No description provided for @tajweedRules.
  ///
  /// In en, this message translates to:
  /// **'Tajweed Rules'**
  String get tajweedRules;

  /// No description provided for @makki.
  ///
  /// In en, this message translates to:
  /// **'Makki'**
  String get makki;

  /// No description provided for @madani.
  ///
  /// In en, this message translates to:
  /// **'Madani'**
  String get madani;

  /// No description provided for @exactPhraseMatch.
  ///
  /// In en, this message translates to:
  /// **'Exact Phrase Match'**
  String get exactPhraseMatch;

  /// No description provided for @matchExactWordsDesc.
  ///
  /// In en, this message translates to:
  /// **'Match exact words in continuous sequence'**
  String get matchExactWordsDesc;

  /// No description provided for @filterBySurah.
  ///
  /// In en, this message translates to:
  /// **'Filter by Surah'**
  String get filterBySurah;

  /// No description provided for @all114SurahsEntireQuran.
  ///
  /// In en, this message translates to:
  /// **'All 114 Surahs (Entire Quran)'**
  String get all114SurahsEntireQuran;

  /// No description provided for @revelationType.
  ///
  /// In en, this message translates to:
  /// **'Revelation Type'**
  String get revelationType;

  /// No description provided for @searchInTranslations.
  ///
  /// In en, this message translates to:
  /// **'Search in Translations'**
  String get searchInTranslations;

  /// No description provided for @searchInTafsirs.
  ///
  /// In en, this message translates to:
  /// **'Search in Tafsirs'**
  String get searchInTafsirs;

  /// No description provided for @activeCount.
  ///
  /// In en, this message translates to:
  /// **'{selected}/{total} active'**
  String activeCount(int selected, int total);

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent Searches'**
  String get recentSearches;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get clearAll;

  /// No description provided for @searchGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Search the Holy Quran'**
  String get searchGuideTitle;

  /// No description provided for @searchGuideDescription.
  ///
  /// In en, this message translates to:
  /// **'Search by Surah name, verse reference (e.g. 2:255), or words in translations and tafsir.'**
  String get searchGuideDescription;

  /// No description provided for @madani15Line.
  ///
  /// In en, this message translates to:
  /// **'15-Line Madani'**
  String get madani15Line;

  /// No description provided for @totalPagesCount.
  ///
  /// In en, this message translates to:
  /// **'604 Pages'**
  String get totalPagesCount;

  /// No description provided for @wordAudio.
  ///
  /// In en, this message translates to:
  /// **'Word Audio'**
  String get wordAudio;

  /// No description provided for @offlineReady.
  ///
  /// In en, this message translates to:
  /// **'Offline Ready'**
  String get offlineReady;

  /// No description provided for @vectorFonts.
  ///
  /// In en, this message translates to:
  /// **'Vector Fonts'**
  String get vectorFonts;

  /// No description provided for @madaniMushafLayout.
  ///
  /// In en, this message translates to:
  /// **'Madani Mushaf Layout'**
  String get madaniMushafLayout;

  /// No description provided for @kfgqpcDescription.
  ///
  /// In en, this message translates to:
  /// **'King Fahd Quran Printing Complex (V4)'**
  String get kfgqpcDescription;

  /// No description provided for @downloadingMushafPackage.
  ///
  /// In en, this message translates to:
  /// **'Downloading Mushaf Package...'**
  String get downloadingMushafPackage;

  /// No description provided for @extractingAndInstallingData.
  ///
  /// In en, this message translates to:
  /// **'Extracting & Installing Data...'**
  String get extractingAndInstallingData;

  /// No description provided for @settingUpOfflinePages.
  ///
  /// In en, this message translates to:
  /// **'Setting up offline pages...'**
  String get settingUpOfflinePages;

  /// No description provided for @fetchingLayoutArchive.
  ///
  /// In en, this message translates to:
  /// **'Fetching layout archive...'**
  String get fetchingLayoutArchive;

  /// No description provided for @keepAppOpenDuringDownload.
  ///
  /// In en, this message translates to:
  /// **'Please keep the app open while download completes.'**
  String get keepAppOpenDuringDownload;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download Failed'**
  String get downloadFailed;

  /// No description provided for @retryDownload.
  ///
  /// In en, this message translates to:
  /// **'Retry Download'**
  String get retryDownload;

  /// No description provided for @packageSize.
  ///
  /// In en, this message translates to:
  /// **'Package Size'**
  String get packageSize;

  /// No description provided for @loadingMushafPage.
  ///
  /// In en, this message translates to:
  /// **'Loading Mushaf Page...'**
  String get loadingMushafPage;

  /// No description provided for @quickPageJump.
  ///
  /// In en, this message translates to:
  /// **'Quick Page Jump'**
  String get quickPageJump;

  /// No description provided for @searchSurahHint.
  ///
  /// In en, this message translates to:
  /// **'Search Surah by name or number...'**
  String get searchSurahHint;

  /// No description provided for @fullscreen.
  ///
  /// In en, this message translates to:
  /// **'Fullscreen'**
  String get fullscreen;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @script.
  ///
  /// In en, this message translates to:
  /// **'Script'**
  String get script;

  /// No description provided for @muted.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get muted;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get off;

  /// No description provided for @on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get on;

  /// No description provided for @homeAndLockWidgets.
  ///
  /// In en, this message translates to:
  /// **'Home & Lock Widgets'**
  String get homeAndLockWidgets;

  /// No description provided for @glanceableWidgets.
  ///
  /// In en, this message translates to:
  /// **'Glanceable Widgets'**
  String get glanceableWidgets;

  /// No description provided for @glanceableWidgetsDesc.
  ///
  /// In en, this message translates to:
  /// **'Display daily verses and prayer times on your home screen and lock screen.'**
  String get glanceableWidgetsDesc;

  /// No description provided for @ayahWidgetDisplayMode.
  ///
  /// In en, this message translates to:
  /// **'Ayah Widget Display Mode'**
  String get ayahWidgetDisplayMode;

  /// No description provided for @dailyInspiringAyah.
  ///
  /// In en, this message translates to:
  /// **'Daily Inspiring Ayah (Curated)'**
  String get dailyInspiringAyah;

  /// No description provided for @dailyInspiringAyahDesc.
  ///
  /// In en, this message translates to:
  /// **'Changes every day at midnight with 365+ profound verses.'**
  String get dailyInspiringAyahDesc;

  /// No description provided for @lastReadAyah.
  ///
  /// In en, this message translates to:
  /// **'Last Read Ayah'**
  String get lastReadAyah;

  /// No description provided for @lastReadAyahDesc.
  ///
  /// In en, this message translates to:
  /// **'Syncs with your latest reading position for instant 1-tap resume.'**
  String get lastReadAyahDesc;

  /// No description provided for @pinnedCustomVerse.
  ///
  /// In en, this message translates to:
  /// **'Pinned Custom Verse'**
  String get pinnedCustomVerse;

  /// No description provided for @randomDailyAyah.
  ///
  /// In en, this message translates to:
  /// **'Random Daily Ayah'**
  String get randomDailyAyah;

  /// No description provided for @randomDailyAyahDesc.
  ///
  /// In en, this message translates to:
  /// **'Picks a random verse every day for fresh reflection.'**
  String get randomDailyAyahDesc;

  /// No description provided for @updateAllWidgetsNow.
  ///
  /// In en, this message translates to:
  /// **'Update All Widgets Now'**
  String get updateAllWidgetsNow;

  /// No description provided for @widgetsUpdatedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Widgets updated successfully!'**
  String get widgetsUpdatedSuccessfully;

  /// No description provided for @ayahPinnedToWidgets.
  ///
  /// In en, this message translates to:
  /// **'Ayah pinned to Home & Lock Screen Widgets!'**
  String get ayahPinnedToWidgets;

  /// No description provided for @pinToWidgets.
  ///
  /// In en, this message translates to:
  /// **'Pin to Home & Lock Widgets'**
  String get pinToWidgets;

  /// No description provided for @selectPinnedAyah.
  ///
  /// In en, this message translates to:
  /// **'Select Pinned Ayah'**
  String get selectPinnedAyah;

  /// No description provided for @saveAndApplyToWidget.
  ///
  /// In en, this message translates to:
  /// **'Save & Apply to Widget'**
  String get saveAndApplyToWidget;

  /// No description provided for @howToAddWidgets.
  ///
  /// In en, this message translates to:
  /// **'How to Add Widgets'**
  String get howToAddWidgets;

  /// No description provided for @customizeWidgetAyahAndPrayers.
  ///
  /// In en, this message translates to:
  /// **'Customize Widget Ayah & Prayers'**
  String get customizeWidgetAyahAndPrayers;

  /// No description provided for @customizeWidgetAyahAndPrayersDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose between daily curated, last read, or custom pinned verses'**
  String get customizeWidgetAyahAndPrayersDesc;

  /// No description provided for @accountAndSync.
  ///
  /// In en, this message translates to:
  /// **'Account & Cloud Sync'**
  String get accountAndSync;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get signUp;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account & Data'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete your account and all your synchronized notes, bookmarks, and reading history from the cloud. This action cannot be undone.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, Delete Everything'**
  String get deleteAccountConfirm;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get syncNow;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncing;

  /// No description provided for @syncSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data synchronized successfully!'**
  String get syncSuccess;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed. Please check your internet connection.'**
  String get syncFailed;

  /// No description provided for @googleSignIn.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get googleSignIn;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @resetPasswordEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset link sent to your email!'**
  String get resetPasswordEmailSent;

  /// No description provided for @continueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guest'**
  String get continueAsGuest;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign In'**
  String get alreadyHaveAccount;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign Up'**
  String get dontHaveAccount;

  /// No description provided for @privacyPolicyNotice.
  ///
  /// In en, this message translates to:
  /// **'By continuing, you agree to our Terms of Service & Privacy Policy.'**
  String get privacyPolicyNotice;

  /// No description provided for @guestUser.
  ///
  /// In en, this message translates to:
  /// **'Guest User'**
  String get guestUser;

  /// No description provided for @syncedCloudBackup.
  ///
  /// In en, this message translates to:
  /// **'Cloud Synchronization'**
  String get syncedCloudBackup;

  /// No description provided for @syncedCloudBackupDesc.
  ///
  /// In en, this message translates to:
  /// **'Keep your notes, pins, and reading history synced across all your devices.'**
  String get syncedCloudBackupDesc;

  /// No description provided for @alHadith.
  ///
  /// In en, this message translates to:
  /// **'Al Hadith'**
  String get alHadith;

  /// No description provided for @hadithCompanion.
  ///
  /// In en, this message translates to:
  /// **'Companion'**
  String get hadithCompanion;

  /// No description provided for @hadithCompanionDesc.
  ///
  /// In en, this message translates to:
  /// **'Sahih Bukhari, Muslim & authentic Sunnah collections.'**
  String get hadithCompanionDesc;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @install.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get install;

  /// No description provided for @companionApps.
  ///
  /// In en, this message translates to:
  /// **'Companion Apps'**
  String get companionApps;

  /// No description provided for @hadithCollectionsBrief.
  ///
  /// In en, this message translates to:
  /// **'Bukhari, Muslim & more'**
  String get hadithCollectionsBrief;

  /// No description provided for @explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// No description provided for @ourIslamicCompanionApps.
  ///
  /// In en, this message translates to:
  /// **'Our Islamic Companion Apps'**
  String get ourIslamicCompanionApps;

  /// No description provided for @ourIslamicCompanionAppsDesc.
  ///
  /// In en, this message translates to:
  /// **'Developed purely for the sake of Allah (Sadaqah Jariyah) with 100% free and ad-free experience for the Muslim Ummah.'**
  String get ourIslamicCompanionAppsDesc;

  /// No description provided for @reminderRingtone.
  ///
  /// In en, this message translates to:
  /// **'Reminder Sound'**
  String get reminderRingtone;

  /// No description provided for @chooseRingtone.
  ///
  /// In en, this message translates to:
  /// **'Choose Ringtone'**
  String get chooseRingtone;

  /// No description provided for @chooseRingtoneDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose from system sounds or device audio'**
  String get chooseRingtoneDescription;

  /// No description provided for @defaultSound.
  ///
  /// In en, this message translates to:
  /// **'App Default (notification_sound.wav)'**
  String get defaultSound;

  /// No description provided for @systemNotification.
  ///
  /// In en, this message translates to:
  /// **'System Default Notification'**
  String get systemNotification;

  /// No description provided for @systemAlarm.
  ///
  /// In en, this message translates to:
  /// **'System Default Alarm'**
  String get systemAlarm;

  /// No description provided for @systemRingtone.
  ///
  /// In en, this message translates to:
  /// **'System Phone Ringtone'**
  String get systemRingtone;

  /// No description provided for @previewSound.
  ///
  /// In en, this message translates to:
  /// **'Preview Sound'**
  String get previewSound;

  /// No description provided for @stopPreview.
  ///
  /// In en, this message translates to:
  /// **'Stop Preview'**
  String get stopPreview;

  /// No description provided for @testNotification.
  ///
  /// In en, this message translates to:
  /// **'Send Test Notification'**
  String get testNotification;

  /// No description provided for @testNotificationSent.
  ///
  /// In en, this message translates to:
  /// **'Test notification sent! Check your notifications.'**
  String get testNotificationSent;

  /// No description provided for @quickPresets.
  ///
  /// In en, this message translates to:
  /// **'Quick Presets'**
  String get quickPresets;

  /// No description provided for @reminderModeOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get reminderModeOff;

  /// No description provided for @reminderModeNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get reminderModeNotification;

  /// No description provided for @reminderModeAlarm.
  ///
  /// In en, this message translates to:
  /// **'Alarm'**
  String get reminderModeAlarm;

  /// No description provided for @testAlarm.
  ///
  /// In en, this message translates to:
  /// **'Test Alarm'**
  String get testAlarm;

  /// No description provided for @testAlarmSent.
  ///
  /// In en, this message translates to:
  /// **'Full-screen alarm test sent'**
  String get testAlarmSent;

  /// No description provided for @stopAlarm.
  ///
  /// In en, this message translates to:
  /// **'Stop Alarm'**
  String get stopAlarm;

  /// No description provided for @snooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get snooze;

  /// No description provided for @snoozed10Min.
  ///
  /// In en, this message translates to:
  /// **'Snoozed for 10 minutes'**
  String get snoozed10Min;

  /// No description provided for @fullScreenAlarmPermission.
  ///
  /// In en, this message translates to:
  /// **'Full-Screen Alarm Permission'**
  String get fullScreenAlarmPermission;

  /// No description provided for @fullScreenAlarmPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow alarms to wake up the screen when your phone is locked'**
  String get fullScreenAlarmPermissionDesc;

  /// No description provided for @grantPermission.
  ///
  /// In en, this message translates to:
  /// **'Grant Permission'**
  String get grantPermission;

  /// No description provided for @adhanSound.
  ///
  /// In en, this message translates to:
  /// **'Authentic Adhan'**
  String get adhanSound;

  /// No description provided for @batteryOptimizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Battery Optimization Exemption'**
  String get batteryOptimizationTitle;

  /// No description provided for @batteryOptimizationDesc.
  ///
  /// In en, this message translates to:
  /// **'Allow app to run in background to ensure prayer alarms trigger on time on your device'**
  String get batteryOptimizationDesc;

  /// No description provided for @prayerGuidanceSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer Reminders Guide & Setup'**
  String get prayerGuidanceSetupTitle;

  /// No description provided for @prayerGuidanceSetupDesc.
  ///
  /// In en, this message translates to:
  /// **'Configure waking alarms, Adhan sound, and permissions'**
  String get prayerGuidanceSetupDesc;

  /// No description provided for @neverMissAPrayer.
  ///
  /// In en, this message translates to:
  /// **'Never Miss a Prayer'**
  String get neverMissAPrayer;

  /// No description provided for @prayerGuidanceHeaderDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose between waking Full-Screen Alarms with the Adhan or gentle Heads-Up Notifications'**
  String get prayerGuidanceHeaderDesc;

  /// No description provided for @howRemindersWork.
  ///
  /// In en, this message translates to:
  /// **'How Reminders Work'**
  String get howRemindersWork;

  /// No description provided for @fullScreenAlarmModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Full-Screen Alarm'**
  String get fullScreenAlarmModeTitle;

  /// No description provided for @fullScreenAlarmModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Wakes your screen over lockscreen with the Adhan, Arabic calligraphy, and Stop/Snooze buttons. Perfect for Fajr.'**
  String get fullScreenAlarmModeDesc;

  /// No description provided for @gentleNotificationModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Gentle Notification'**
  String get gentleNotificationModeTitle;

  /// No description provided for @gentleNotificationModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Standard notification banner with reminder sound. Non-intrusive and ideal for work hours.'**
  String get gentleNotificationModeDesc;

  /// No description provided for @presetBalanced.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get presetBalanced;

  /// No description provided for @presetBalancedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fajr Alarm ⏰ + Others Notification 🔔'**
  String get presetBalancedSubtitle;

  /// No description provided for @presetAllAlarms.
  ///
  /// In en, this message translates to:
  /// **'All Alarms'**
  String get presetAllAlarms;

  /// No description provided for @presetAllAlarmsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Full-Screen Alarm for all prayers'**
  String get presetAllAlarmsSubtitle;

  /// No description provided for @presetAllNotifications.
  ///
  /// In en, this message translates to:
  /// **'All Notifications'**
  String get presetAllNotifications;

  /// No description provided for @presetAllNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gentle banner notifications only'**
  String get presetAllNotificationsSubtitle;

  /// No description provided for @saveAndReturn.
  ///
  /// In en, this message translates to:
  /// **'Save & Return'**
  String get saveAndReturn;

  /// No description provided for @saveAndGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Save & Get Started'**
  String get saveAndGetStarted;

  /// No description provided for @granted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get granted;

  /// No description provided for @requiredPermissions.
  ///
  /// In en, this message translates to:
  /// **'Required Permissions'**
  String get requiredPermissions;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @exactAlarmPermission.
  ///
  /// In en, this message translates to:
  /// **'Exact Alarms'**
  String get exactAlarmPermission;

  /// No description provided for @exactAlarmPermissionDesc.
  ///
  /// In en, this message translates to:
  /// **'Triggers notifications precisely at prayer times'**
  String get exactAlarmPermissionDesc;

  /// No description provided for @appDefaultTone.
  ///
  /// In en, this message translates to:
  /// **'App Default Tone'**
  String get appDefaultTone;

  /// No description provided for @systemAlarmTone.
  ///
  /// In en, this message translates to:
  /// **'System Alarm Tone'**
  String get systemAlarmTone;

  /// No description provided for @customCoordinatesOrAddress.
  ///
  /// In en, this message translates to:
  /// **'Custom Coordinates / Address'**
  String get customCoordinatesOrAddress;

  /// No description provided for @customCoordinatesOrAddressDesc.
  ///
  /// In en, this message translates to:
  /// **'Search an address or enter latitude & longitude'**
  String get customCoordinatesOrAddressDesc;

  /// No description provided for @addressOrTownHint.
  ///
  /// In en, this message translates to:
  /// **'Address or town name'**
  String get addressOrTownHint;

  /// No description provided for @latitudeRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Lat (-90..90)'**
  String get latitudeRangeLabel;

  /// No description provided for @longitudeRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Lon (-180..180)'**
  String get longitudeRangeLabel;

  /// No description provided for @optionalCityLabelHint.
  ///
  /// In en, this message translates to:
  /// **'Optional city / label'**
  String get optionalCityLabelHint;

  /// No description provided for @invalidLatitudeError.
  ///
  /// In en, this message translates to:
  /// **'Latitude must be between -90 and 90'**
  String get invalidLatitudeError;

  /// No description provided for @invalidLongitudeError.
  ///
  /// In en, this message translates to:
  /// **'Longitude must be between -180 and 180'**
  String get invalidLongitudeError;

  /// No description provided for @lowCompassAccuracyCalibration.
  ///
  /// In en, this message translates to:
  /// **'Low compass accuracy — wave phone in a figure-8 to calibrate'**
  String get lowCompassAccuracyCalibration;

  /// No description provided for @distanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distanceLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'az',
    'bn',
    'de',
    'en',
    'es',
    'fa',
    'fr',
    'hi',
    'id',
    'it',
    'ja',
    'kk',
    'ko',
    'ms',
    'pa',
    'ps',
    'pt',
    'ru',
    'sw',
    'ta',
    'tr',
    'ur',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'az':
      return AppLocalizationsAz();
    case 'bn':
      return AppLocalizationsBn();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fa':
      return AppLocalizationsFa();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'kk':
      return AppLocalizationsKk();
    case 'ko':
      return AppLocalizationsKo();
    case 'ms':
      return AppLocalizationsMs();
    case 'pa':
      return AppLocalizationsPa();
    case 'ps':
      return AppLocalizationsPs();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'sw':
      return AppLocalizationsSw();
    case 'ta':
      return AppLocalizationsTa();
    case 'tr':
      return AppLocalizationsTr();
    case 'ur':
      return AppLocalizationsUr();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
