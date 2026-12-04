// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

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
    return '$ayahKey-এর তাফসীর পাওয়া যায়নি';
  }

  @override
  String tafsirFoundAt(String anotherAyahLinkKey) {
    return 'তাফসীর পাওয়া যাবে এখানে: $anotherAyahLinkKey';
  }

  @override
  String tafsirJumpTo(String anotherAyahLinkKey) {
    return '$anotherAyahLinkKey-এ যান';
  }

  @override
  String get hizb => 'হিজব';

  @override
  String get juz => 'জুয';

  @override
  String get page => 'পৃষ্ঠা';

  @override
  String get ruku => 'রুকু';

  @override
  String get languageSettings => 'ভাষা সেটিংস';

  @override
  String surahAyah(String surahName, String ayahKey) {
    return '$surahName $ayahKey';
  }

  @override
  String ayahsCount(String count) {
    return '$count আয়াত';
  }

  @override
  String get saveAndDownload => 'সেভ করুন এবং ডাউনলোড করুন';

  @override
  String get appSetup => 'App Setup';

  @override
  String get appLanguage => 'অ্যাপের ভাষা';

  @override
  String get selectAppLanguage => 'অ্যাপের ভাষা নির্বাচন করুন...';

  @override
  String get pleaseSelectOne => 'দয়া করে একটা নির্বাচন করুন';

  @override
  String get quranTranslationLanguage => 'কুরআন অনুবাদের ভাষা';

  @override
  String get selectTranslationLanguage => 'অনুবাদের ভাষা নির্বাচন করুন...';

  @override
  String get quranTranslationBook => 'কুরআন অনুবাদের বই';

  @override
  String get selectTranslationBook => 'অনুবাদের বই নির্বাচন করুন...';

  @override
  String get quranTafsirLanguage => 'কুরআন তাফসীরের ভাষা';

  @override
  String get selectTafsirLanguage => 'তাফসীরের ভাষা নির্বাচন করুন...';

  @override
  String get quranTafsirBook => 'কুরআনের তাফসীর গ্রন্থ';

  @override
  String get selectTafsirBook => 'তাফসীর গ্রন্থ নির্বাচন করুন...';

  @override
  String get quranScriptAndStyle => 'কুরআন স্ক্রিপ্ট এবং স্টাইল';

  @override
  String get justAMoment => 'একটু অপেক্ষা করুন...';

  @override
  String processProgress(String processName, String percentage) {
    return '$processName $percentage';
  }

  @override
  String get success => 'সফল';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get unableToDownloadResources =>
      'প্রয়োজনীয় ফাইল ডাউনলোড করা সম্ভব হয়নি...\nকোথাও কোনো ত্রুটি হয়েছে';

  @override
  String get downloadingSegmentedQuranRecitation =>
      'শব্দভিত্তিক কুরআন তিলাওয়াত ডাউনলোড হচ্ছে';

  @override
  String get processingSegmentedQuranRecitation =>
      'শব্দভিত্তিক তিলাওয়াত প্রক্রিয়াজাতকরণ চলছে';

  @override
  String get footnote => 'টীকা';

  @override
  String get tafsir => 'তাফসীর';

  @override
  String get wordByWord => 'শব্দে শব্দে';

  @override
  String get pleaseSelectRequiredOption =>
      'অনুগ্রহ করে প্রয়োজনীয় বিকল্পটি নির্বাচন করুন';

  @override
  String get rememberHomeTab => 'সর্বশেষ হোম ট্যাব সংরক্ষণ করুন';

  @override
  String get rememberHomeTabSubtitle =>
      'অ্যাপ চালু করলে সর্বশেষ খোলা ট্যাবটি প্রদর্শিত হবে।';

  @override
  String get wakeLock => 'স্ক্রিন চালু রাখুন';

  @override
  String get wakeLockSubtitle => 'পড়ার সময় স্ক্রিন স্বয়ংক্রিয়ভাবে বন্ধ হবে না।';

  @override
  String get settings => 'সেটিংস';

  @override
  String get appTheme => 'অ্যাপ থিম';

  @override
  String get quranStyle => 'কুরআন স্টাইল';

  @override
  String get changeTheme => 'থিম পরিবর্তন করুন';

  @override
  String get verseCount => 'আয়াত সংখ্যা: ';

  @override
  String get translation => 'অনুবাদ';

  @override
  String get tafsirNotFound => 'পাওয়া যায়নি';

  @override
  String get moreInfo => 'আরও তথ্য';

  @override
  String get playAudio => 'অডিও চালান';

  @override
  String get preview => 'প্রিভিউ';

  @override
  String get loading => 'লোড হচ্ছে...';

  @override
  String get errorFetchingAddress => 'ঠিকানা আনতে সমস্যা';

  @override
  String get addressNotAvailable => 'ঠিকানা পাওয়া যায়নি';

  @override
  String get latitude => 'অক্ষাংশ: ';

  @override
  String get longitude => 'দ্রাঘিমা: ';

  @override
  String get name => 'নাম: ';

  @override
  String get location => 'লোকেশন: ';

  @override
  String get parameters => 'মানদণ্ড: ';

  @override
  String get selectCalculationMethod => 'নামাজের সময় গণনা পদ্ধতি নির্বাচন করুন';

  @override
  String get shareSelectAyahs => 'নির্বাচিত আয়াত শেয়ার করুন';

  @override
  String get selectionEmpty => 'কোনো আয়াত নির্বাচন করা হয়নি';

  @override
  String get generatingImagePleaseWait => 'ইমেজ তৈরি হচ্ছে... অপেক্ষা করুন';

  @override
  String get asImage => 'ইমেজ হিসেবে';

  @override
  String get asText => 'টেক্সট হিসেবে';

  @override
  String get playFromSelectedAyah => 'নির্বাচিত আয়াত থেকে চালান';

  @override
  String get toTafsir => 'তাফসীরে যান';

  @override
  String get selectAyah => 'আয়াত নির্বাচন করুন';

  @override
  String get toAyah => 'আয়াতে যান';

  @override
  String get searchForASurah => 'একটা সূরা খুঁজুন';

  @override
  String get bugReportTitle => 'বাগ রিপোর্ট';

  @override
  String get audioCached => 'অডিও ক্যাশড';

  @override
  String get others => 'অন্যান্য';

  @override
  String get quranTranslationAyahOneMustEnabled =>
      'কুরআন|অনুবাদ|আয়াত, একটা অবশ্যই চালু থাকতে হবে';

  @override
  String get quranFontSize => 'কুরআন ফন্ট সাইজ';

  @override
  String get quranLineHeight => 'কুরআন লাইন হাইট';

  @override
  String get translationAndTafsirFontSize => 'অনুবাদ ও তাফসীর ফন্ট সাইজ';

  @override
  String get quranAyah => 'কুরআনের আয়াত';

  @override
  String get topToolbar => 'উপরের টুলবার';

  @override
  String get keepOpenWordByWord => 'শব্দে শব্দে খোলা রাখুন';

  @override
  String get wordByWordHighlight => 'শব্দে শব্দে হাইলাইট';

  @override
  String get quranScriptSettings => 'কুরআন স্ক্রিপ্ট সেটিংস';

  @override
  String surahName(String nameSimple) {
    return '$nameSimple';
  }

  @override
  String get pageNumber => 'পৃষ্ঠা: ';

  @override
  String get quranResources => 'কুরআন রিসোর্স';

  @override
  String alreadySelected(String name) {
    return '\'$name\' ভাষা ইতিমধ্যে নির্বাচিত।';
  }

  @override
  String get unableToGetCompassData => 'কম্পাস ডেটা পাওয়া যাচ্ছে না';

  @override
  String get deviceDoesNotHaveSensors => 'ডিভাইসে সেন্সর নেই!';

  @override
  String get north => 'উ';

  @override
  String get east => 'পূ';

  @override
  String get south => 'দ';

  @override
  String get west => 'প';

  @override
  String get address => 'ঠিকানা: ';

  @override
  String get change => 'পরিবর্তন';

  @override
  String get calculationMethod => 'গণনা পদ্ধতি: ';

  @override
  String get downloadPrayerTime => 'নামাজের সময় ডাউনলোড করুন';

  @override
  String get calculationMethodsListEmpty =>
      'গণনা পদ্ধতির কোনো তালিকা পাওয়া যায়নি।';

  @override
  String get noCalculationMethodWithLocationData =>
      'এই অবস্থানের জন্য কোনো গণনা পদ্ধতি পাওয়া যায়নি।';

  @override
  String get prayerSettings => 'নামাজ সেটিংস';

  @override
  String get reminderSettings => 'রিমাইন্ডার সেটিংস';

  @override
  String get adjustReminderTime => 'রিমাইন্ডার সময় অ্যাডজাস্ট করুন';

  @override
  String get enforceAlarmSound => 'অ্যালার্মের সাউন্ড জোর করে চালান';

  @override
  String get enforceAlarmSoundDescription =>
      'চালু থাকলে, ফোনের মিডিয়া সাউন্ড কম বা নিঃশব্দ থাকলেও এখানে নির্ধারিত মাত্রায় অ্যালার্ম বাজবে। ফলে কোনো ওয়াক্তের অ্যালার্ম মিস হবে না।';

  @override
  String get volume => 'ভলিউম';

  @override
  String get atPrayerTime => 'নামাজের সময়ে';

  @override
  String minBefore(int minutes) {
    return '$minutes মিনিট আগে';
  }

  @override
  String minAfter(int minutes) {
    return '$minutes মিনিট পরে';
  }

  @override
  String prayerTimeIsAt(String prayerName, String prayerTime) {
    return '$prayerName-এর সময় $prayerTime';
  }

  @override
  String itsTimeOf(String prayerName) {
    return '$prayerName এর সময় হয়েছে';
  }

  @override
  String get stopTheAdhan => 'আজান বন্ধ করুন';

  @override
  String dateFoundEmpty(String date) {
    return '$date খালি পাওয়া গেছে';
  }

  @override
  String get today => 'আজ';

  @override
  String get left => 'বাকি';

  @override
  String reminderAdded(String prayerName) {
    return '$prayerName এর রিমাইন্ডার যোগ করা হয়েছে';
  }

  @override
  String get allowNotificationPermission =>
      'এই ফিচার ব্যবহার করতে নোটিফিকেশন পারমিশন দিন';

  @override
  String reminderRemoved(String prayerName) {
    return '$prayerName এর রিমাইন্ডার সরানো হয়েছে';
  }

  @override
  String get getPrayerTimesAndQibla => 'নামাজের সময় এবং কিবলা পান';

  @override
  String get getPrayerTimesAndQiblaDescription =>
      'যেকোনো অবস্থানের জন্য নামাজের সময়সূচি ও কিবলা নির্ধারণ করুন।';

  @override
  String get getFromGPS => 'জিপিএস থেকে পান';

  @override
  String get or => 'অথবা';

  @override
  String get selectYourCity => 'আপনার শহর নির্বাচন করুন';

  @override
  String get noteAboutGPS =>
      'নোট: জিপিএস ব্যবহার করতে না চাইলে বা নিরাপদ মনে না করলে, আপনার শহর নির্বাচন করুন।';

  @override
  String get downloadingLocationResources => 'অবস্থানের তথ্য ডাউনলোড হচ্ছে...';

  @override
  String get somethingWentWrong => 'কিছু একটা সমস্যা হয়েছে';

  @override
  String get selectYourCountry => 'আপনার দেশ নির্বাচন করুন';

  @override
  String get searchForACountry => 'একটা দেশ খুঁজুন';

  @override
  String get selectYourAdministrator => 'আপনার প্রশাসনিক এলাকা নির্বাচন করুন';

  @override
  String get searchForAnAdministrator => 'প্রশাসনিক এলাকা খুঁজুন';

  @override
  String get searchForACity => 'একটা শহর খুঁজুন';

  @override
  String get pleaseEnableLocationService => 'লোকেশন সার্ভিস চালু করুন';

  @override
  String get donateUs => 'আমাদের ডোনেট করুন';

  @override
  String get underDevelopment => 'ডেভেলপমেন্টের মধ্যে';

  @override
  String get versionLoading => 'লোড হচ্ছে...';

  @override
  String get alQuran => 'আল কুরআন';

  @override
  String get mainMenu => 'মেইন মেনু';

  @override
  String get notes => 'নোটস';

  @override
  String get pinned => 'পিনড';

  @override
  String get jumpToAyah => 'আয়াতে যান';

  @override
  String get shareMultipleAyah => 'একাধিক আয়াত শেয়ার করুন';

  @override
  String get shareThisApp => 'এই অ্যাপ শেয়ার করুন';

  @override
  String get giveRating => 'রেটিং দিন';

  @override
  String get bugReport => 'বাগ রিপোর্ট';

  @override
  String get privacyPolicy => 'প্রাইভেসি পলিসি';

  @override
  String get aboutTheApp => 'অ্যাপ সম্পর্কে';

  @override
  String get resetTheApp => 'অ্যাপ রিসেট করুন';

  @override
  String get resetAppWarningTitle => 'অ্যাপ ডেটা রিসেট';

  @override
  String get resetAppWarningMessage =>
      'আপনি কি নিশ্চিত অ্যাপ রিসেট করতে চান? সব ডেটা হারিয়ে যাবে, এবং অ্যাপ শুরু থেকে সেটআপ করতে হবে।';

  @override
  String get cancel => 'বাতিল';

  @override
  String get reset => 'রিসেট';

  @override
  String get shareAppSubject => 'এই আল কুরআন অ্যাপ দেখুন!';

  @override
  String shareAppBody(String appLink) {
    return 'আসসালামু আলাইকুম! প্রতিদিন কুরআন তিলাওয়াত ও তাদাব্বুরের জন্য \'আল-কুরআন\' অ্যাপটি ব্যবহার করে দেখতে পারেন। এটি আল্লাহর বাণীর সাথে আত্মিক সম্পর্ক গড়তে সাহায্য করবে। ডাউনলোড লিংক: $appLink';
  }

  @override
  String get openDrawerTooltip => 'ড্রয়ার খুলুন';

  @override
  String get quran => 'কুরআন';

  @override
  String get prayer => 'নামাজ';

  @override
  String get qibla => 'কিবলা';

  @override
  String get audio => 'অডিও';

  @override
  String get surah => 'সূরা';

  @override
  String get pages => 'পৃষ্ঠাসমূহ';

  @override
  String get note => 'নোট:';

  @override
  String get linkedAyahs => 'লিঙ্কড আয়াত:';

  @override
  String get emptyNoteCollection =>
      'এই নোট কালেকশন খালি।\nকিছু নোট যোগ করে দেখুন।';

  @override
  String get emptyPinnedCollection =>
      'এই কালেকশনে কোনো আয়াত পিন করা হয়নি।\nআয়াত পিন করে দেখুন।';

  @override
  String get noContentAvailable => 'কোনো কনটেন্ট পাওয়া যায়নি।';

  @override
  String failedToLoadCollections(String error) {
    return 'কালেকশন লোড করতে ব্যর্থ: $error';
  }

  @override
  String searchByCollectionName(String collectionType) {
    return '$collectionType নাম দিয়ে খুঁজুন...';
  }

  @override
  String get sortBy => 'সর্ট করুন';

  @override
  String noCollectionAddedYet(String collectionType) {
    return 'এখনো কোনো $collectionType যোগ করা হয়নি';
  }

  @override
  String pinnedItemsCount(int count) {
    return '$count পিনড আইটেম';
  }

  @override
  String notesCount(int count) {
    return '$count নোট';
  }

  @override
  String get emptyNameNotAllowed => 'খালি নাম অনুমোদিত নয়';

  @override
  String updatedTo(String collectionName) {
    return '$collectionName এ আপডেট করা হয়েছে';
  }

  @override
  String get changeName => 'নাম পরিবর্তন করুন';

  @override
  String get changeColor => 'রঙ চেঞ্জ করুন';

  @override
  String get colorUpdated => 'রঙ আপডেট করা হয়েছে';

  @override
  String collectionDeleted(String collectionName) {
    return '$collectionName ডিলিট করা হয়েছে';
  }

  @override
  String get delete => 'ডিলিট';

  @override
  String get save => 'সেভ';

  @override
  String get collectionNameCannotBeEmpty => 'কালেকশন নাম খালি হতে পারবে না।';

  @override
  String get addedNewCollection => 'নতুন কালেকশন যোগ করা হয়েছে';

  @override
  String ayahCount(int count) {
    return '$count আয়াত';
  }

  @override
  String get byNameAtoZ => 'নাম A-Z';

  @override
  String get byNameZtoA => 'নাম Z-A';

  @override
  String get byElementNumberAscending => 'এলিমেন্ট নম্বর অ্যাসেন্ডিং';

  @override
  String get byElementNumberDescending => 'এলিমেন্ট নম্বর ডিসেন্ডিং';

  @override
  String get byUpdateDateAscending => 'আপডেট ডেট অ্যাসেন্ডিং';

  @override
  String get byUpdateDateDescending => 'আপডেট ডেট ডিসেন্ডিং';

  @override
  String get byCreateDateAscending => 'ক্রিয়েট ডেট অ্যাসেন্ডিং';

  @override
  String get byCreateDateDescending => 'ক্রিয়েট ডেট ডিসেন্ডিং';

  @override
  String get translationNotFound => 'অনুবাদ পাওয়া যায়নি';

  @override
  String get translationTitle => 'অনুবাদ:';

  @override
  String get footNoteTitle => 'ফুট নোট:';

  @override
  String get wordByWordTranslation => 'শব্দে শব্দে অনুবাদ:';

  @override
  String get tafsirButton => 'তাফসীর';

  @override
  String get shareButton => 'শেয়ার';

  @override
  String get addNoteButton => 'নোট যোগ করুন';

  @override
  String get pinToCollectionButton => 'কালেকশনে পিন করুন';

  @override
  String get shareAsText => 'টেক্সট হিসেবে শেয়ার';

  @override
  String get copiedWithTafsir => 'তাফসীর সহ কপি করা হয়েছে';

  @override
  String get shareAsImage => 'ইমেজ হিসেবে শেয়ার';

  @override
  String get shareWithTafsir => 'তাফসীর সহ শেয়ার';

  @override
  String get notFound => 'পাওয়া যায়নি';

  @override
  String get noteContentCannotBeEmpty => 'নোট কনটেন্ট খালি হতে পারবে না।';

  @override
  String get noteSavedSuccessfully => 'নোট সফলভাবে সেভ করা হয়েছে!';

  @override
  String get selectCollections => 'কালেকশন নির্বাচন করুন';

  @override
  String get addNote => 'নোট যোগ করুন';

  @override
  String get writeCollectionName => 'কালেকশন নাম লিখুন...';

  @override
  String get noCollectionsYetAddANewOne =>
      'এখনো কোনো কালেকশন নেই। নতুন একটা যোগ করুন!';

  @override
  String get pleaseWriteYourNoteFirst => 'প্রথমে আপনার নোট লিখুন।';

  @override
  String get noCollectionSelected => 'কোনো কালেকশন নির্বাচিত নয়';

  @override
  String get saveNote => 'নোট সেভ করুন';

  @override
  String get nextSelectCollections => 'পরবর্তী: কালেকশন নির্বাচন করুন';

  @override
  String get addToPinned => 'পিনডে যোগ করুন';

  @override
  String get pinnedSavedSuccessfully => 'পিনড সফলভাবে সেভ করা হয়েছে!';

  @override
  String get savePinned => 'পিনড সেভ করুন';

  @override
  String get closeAudioController => 'অডিও কন্ট্রোলার বন্ধ করুন';

  @override
  String get previous => 'পূর্ববর্তী';

  @override
  String get rewind => 'রিওয়াইন্ড';

  @override
  String get fastForward => 'ফাস্ট ফরওয়ার্ড';

  @override
  String get playNextAyah => 'পরবর্তী আয়াত চালান';

  @override
  String get repeat => 'রিপিট';

  @override
  String get playAsPlaylist => 'প্লেলিস্ট হিসেবে চালান';

  @override
  String style(String style) {
    return 'স্টাইল: $style';
  }

  @override
  String get stopAndClose => 'বন্ধ করুন এবং ক্লোজ করুন';

  @override
  String get play => 'চালান';

  @override
  String get pause => 'পজ';

  @override
  String get selectReciter => 'তিলাওয়াতকারী নির্বাচন করুন';

  @override
  String source(String source) {
    return 'সোর্স: $source';
  }

  @override
  String get newText => 'নতুন';

  @override
  String get more => 'আরও';

  @override
  String get cacheNotFound => 'ক্যাশ পাওয়া যায়নি';

  @override
  String get cacheSize => 'ক্যাশ সাইজ';

  @override
  String error(String error) {
    return 'এরর: $error';
  }

  @override
  String get clean => 'ক্লিন';

  @override
  String get lastModified => 'শেষ মডিফাইড';

  @override
  String get oneYearAgo => '১ বছর আগে';

  @override
  String monthsAgo(String number) {
    return '$number মাস আগে';
  }

  @override
  String weeksAgo(String number) {
    return '$number সপ্তাহ আগে';
  }

  @override
  String daysAgo(String number) {
    return '$number দিন আগে';
  }

  @override
  String hoursAgo(int hour) {
    return '$hour ঘণ্টা আগে';
  }

  @override
  String get aboutAlQuran => 'আল কুরআন সম্পর্কে';

  @override
  String get appFullName => 'আল কুরআন (তাফসীর, নামাজ, কিবলা, অডিও)';

  @override
  String get appDescription =>
      'একটা সম্পূর্ণ ইসলামিক অ্যাপ অ্যান্ড্রয়েড, আইওএস, ম্যাকওএস, ওয়েব, লিনাক্স এবং উইন্ডোজের জন্য, কুরআন পড়া তাফসীর এবং একাধিক অনুবাদ (শব্দে শব্দে সহ), বিশ্বব্যাপী নামাজের সময় নোটিফিকেশন সহ, কিবলা কম্পাস, এবং শব্দে শব্দে সিঙ্ক্রোনাইজড অডিও তিলাওয়াত।';

  @override
  String get dataSourcesNote =>
      'নোট: কুরআন টেক্সট, তাফসীর, অনুবাদ, এবং অডিও রিসোর্স Quran.com, Everyayah.com, এবং অন্যান্য যাচাইকৃত ওপেন সোর্স থেকে নেয়া।';

  @override
  String get adFreePromise =>
      'এই অ্যাপ আল্লাহর সন্তুষ্টির জন্য তৈরি। তাই এটা সবসময় অ্যাড-ফ্রি থাকবে।';

  @override
  String get coreFeatures => 'মূল ফিচারসমূহ';

  @override
  String get coreFeaturesDescription =>
      'আল কুরআন v3 এর মূল ফাংশনালিটি অন্বেষণ করুন যা আপনার দৈনিক ইসলামিক অনুশীলনের জন্য অপরিহার্য টুল:';

  @override
  String get prayerTimesTitle => 'নামাজের সময় এবং অ্যালার্ট';

  @override
  String get prayerTimesDescription =>
      'বিভিন্ন ক্যালকুলেশন মেথড ব্যবহার করে বিশ্বের যেকোনো লোকেশনের জন্য সঠিক নামাজের সময়। আজান নোটিফিকেশন সহ রিমাইন্ডার সেট করুন।';

  @override
  String get qiblaDirectionTitle => 'কিবলা দিক';

  @override
  String get qiblaDirectionDescription =>
      'সহজে কিবলা দিক খুঁজুন স্পষ্ট এবং সঠিক কম্পাস ভিউ সহ।';

  @override
  String get translationTafsirTitle => 'কুরআন অনুবাদ এবং তাফসীর';

  @override
  String get translationTafsirDescription =>
      '৬৯ ভাষায় ১২০+ অনুবাদ বই (শব্দে শব্দে সহ), এবং ৩০+ তাফসীর বই অ্যাক্সেস করুন।';

  @override
  String get wordByWordAudioTitle => 'শব্দে শব্দে অডিও এবং হাইলাইটিং';

  @override
  String get wordByWordAudioDescription =>
      'ইমার্সিভ লার্নিং অভিজ্ঞতার জন্য সিঙ্ক্রোনাইজড শব্দে শব্দে অডিও তিলাওয়াত এবং হাইলাইটিং সহ অনুসরণ করুন।';

  @override
  String get ayahAudioRecitationTitle => 'আয়াত অডিও তিলাওয়াত';

  @override
  String get ayahAudioRecitationDescription =>
      '৪০+ বিখ্যাত তিলাওয়াতকারীর থেকে পূর্ণ আয়াত তিলাওয়াত শুনুন।';

  @override
  String get notesCloudBackupTitle => 'নোটস ক্লাউড ব্যাকআপ সহ';

  @override
  String get notesCloudBackupDescription =>
      'ব্যক্তিগত নোট এবং চিন্তা সেভ করুন, ক্লাউডে নিরাপদে ব্যাকআপ (ফিচার ডেভেলপমেন্টে/শীঘ্রই আসছে)।';

  @override
  String get crossPlatformSupportTitle => 'ক্রস-প্ল্যাটফর্ম সাপোর্ট';

  @override
  String get crossPlatformSupportDescription =>
      'অ্যান্ড্রয়েড, ওয়েব, লিনাক্স, এবং উইন্ডোজে সাপোর্টেড।';

  @override
  String get backgroundAudioPlaybackTitle => 'ব্যাকগ্রাউন্ড অডিও প্লেব্যাক';

  @override
  String get backgroundAudioPlaybackDescription =>
      'অ্যাপ ব্যাকগ্রাউন্ডে থাকলেও কুরআন তিলাওয়াত শোনা চালিয়ে যান।';

  @override
  String get audioDataCachingTitle => 'অডিও এবং ডেটা ক্যাশিং';

  @override
  String get audioDataCachingDescription =>
      'অফলাইনে পড়া এবং নিরবচ্ছিন্ন অডিও শোনার জন্য শক্তিশালী ক্যাশিং সুবিধা।';

  @override
  String get minimalisticInterfaceTitle => 'সহজ, সুন্দর ও পরিচ্ছন্ন ইন্টারফেস';

  @override
  String get minimalisticInterfaceDescription =>
      'সহজ নেভিগেশন ইন্টারফেস ইউজার এক্সপিরিয়েন্স এবং পড়ার উপর ফোকাস সহ।';

  @override
  String get optimizedPerformanceTitle => 'অপটিমাইজড পারফরম্যান্স এবং সাইজ';

  @override
  String get optimizedPerformanceDescription =>
      'ফিচার-রিচ অ্যাপ্লিকেশন যা লাইটওয়েট এবং পারফরম্যান্ট ডিজাইন করা।';

  @override
  String get languageSupport => 'ভাষা সাপোর্ট';

  @override
  String get languageSupportDescription =>
      'এই অ্যাপ্লিকেশন বিশ্বব্যাপী অ্যাক্সেসিবল হওয়ার জন্য ডিজাইন করা, নিম্নলিখিত ভাষাসমূহ সাপোর্ট করে (এবং আরও যোগ হচ্ছে):';

  @override
  String get technologyAndResources => 'প্রযুক্তি ও তথ্যসূত্র';

  @override
  String get technologyAndResourcesDescription =>
      'উন্নত প্রযুক্তি ও নির্ভরযোগ্য ইসলামিক তথ্যসূত্রের সমন্বয়ে এই অ্যাপটি তৈরি:';

  @override
  String get flutterFrameworkTitle => 'ফ্লাটার ফ্রেমওয়ার্ক';

  @override
  String get flutterFrameworkDescription =>
      'ফ্লাটার দিয়ে তৈরি সুন্দর, নেটিভলি কম্পাইল্ড, মাল্টি-প্ল্যাটফর্ম এক্সপিরিয়েন্স একটা সিঙ্গেল কোডবেস থেকে।';

  @override
  String get advancedAudioEngineTitle => 'অ্যাডভান্সড অডিও ইঞ্জিন';

  @override
  String get advancedAudioEngineDescription =>
      'উন্নত অডিও প্লেব্যাক ও ব্যাকগ্রাউন্ড নিয়ন্ত্রণে শক্তিশালী অডিও ইঞ্জিন দ্বারা পরিচালিত।';

  @override
  String get reliableQuranDataTitle => 'নির্ভরযোগ্য কুরআন ডেটা';

  @override
  String get reliableQuranDataDescription =>
      'আল কুরআন টেক্সট, অনুবাদ, তাফসীর, এবং অডিও যাচাইকৃত ওপেন এপিআই এবং ডেটাবেস যেমন Quran.com এবং Everyayah.com থেকে নেয়া।';

  @override
  String get prayerTimeEngineTitle => 'নামাজের সময় ইঞ্জিন';

  @override
  String get prayerTimeEngineDescription =>
      'সঠিক নামাজের সময় নির্ধারণে স্বীকৃত গণনা পদ্ধতি ও নির্ভরযোগ্য নোটিফিকেশন ব্যবস্থা ব্যবহৃত।';

  @override
  String get crossPlatformSupport => 'ক্রস প্ল্যাটফর্ম সাপোর্ট';

  @override
  String get crossPlatformSupportDescription2 =>
      'বিভিন্ন প্ল্যাটফর্মে সিমলেস অ্যাক্সেস উপভোগ করুন:';

  @override
  String get android => 'অ্যান্ড্রয়েড';

  @override
  String get ios => 'আইওএস';

  @override
  String get macos => 'ম্যাকওএস';

  @override
  String get web => 'ওয়েব';

  @override
  String get linux => 'লিনাক্স';

  @override
  String get windows => 'উইন্ডোজ';

  @override
  String get ourLifetimePromise => 'আমাদের আজীবন অঙ্গীকার';

  @override
  String get lifetimePromiseDescription =>
      'ইনশাআল্লাহ, আমি ব্যক্তিগতভাবে প্রতিশ্রুতি দিচ্ছি যে আজীবন এই অ্যাপটির সার্বিক পরিচর্যা ও উন্নয়ন অব্যাহত রাখব। আমার লক্ষ্য হলো উম্মাহর জন্য এই অ্যাপটিকে সর্বদা একটি কল্যাণময় মাধ্যম হিসেবে টিকিয়ে রাখা।';

  @override
  String get fajr => 'ফজর';

  @override
  String get sunrise => 'সূর্যোদয়';

  @override
  String get noon => 'দুপুর';

  @override
  String get dhuhr => 'জোহর';

  @override
  String get asr => 'আসর';

  @override
  String get sunset => 'সূর্যাস্ত';

  @override
  String get maghrib => 'মাগরিব';

  @override
  String get isha => 'ইশা';

  @override
  String get midnight => 'মধ্যরাত';

  @override
  String get alarm => 'অ্যালার্ম';

  @override
  String get notification => 'নোটিফিকেশন';

  @override
  String formattedAddress(
    String subAdministrativeArea,
    String administrativeArea,
    String country,
  ) {
    return '$subAdministrativeArea, $administrativeArea, $country';
  }

  @override
  String get quranScriptTajweed => 'তাজউইদ';

  @override
  String get quranScriptUthmani => 'উসমানি';

  @override
  String get quranScriptIndopak => 'ইন্দোপাক';

  @override
  String get sajdaAyah => 'সাজদা আয়াত';

  @override
  String get required => 'প্রয়োজনীয়';

  @override
  String get optional => 'অপশনাল';

  @override
  String get notificationScheduleWarning =>
      'নোট: স্কেডিউল্ড নোটিফিকেশন বা রিমাইন্ডার আপনার ফোনের ওএস ব্যাকগ্রাউন্ড প্রসেস রেস্ট্রিকশনের কারণে মিস হতে পারে। উদাহরণস্বরূপ: ভিভোর অরিজিন ওএস, স্যামসাংয়ের ওয়ান ইউআই, অপ্পোর কালারওএস ইত্যাদি কখনো কখনো স্কেডিউল্ড নোটিফিকেশন বা রিমাইন্ডার কিল করে। দয়া করে আপনার ওএস সেটিংস চেক করুন যাতে অ্যাপ ব্যাকগ্রাউন্ড প্রসেস থেকে রেস্ট্রিক্ট না হয়।';

  @override
  String get scrollWithRecitation => 'তিলাওয়াতের সাথে স্ক্রল করুন';

  @override
  String get quickAccess => 'কুইক অ্যাক্সেস';

  @override
  String get initiallyScrollAyah => 'প্রথমে আয়াতে স্ক্রল করুন';

  @override
  String get tajweedGuide => 'তাজউইদ গাইড';

  @override
  String get scrollWithRecitationDesc =>
      'চালু থাকলে, অডিও তিলাওয়াত চলার সাথে সাথে সংশ্লিষ্ট আয়াতটি স্বয়ংক্রিয়ভাবে স্ক্রিনে সামনে আসবে।';

  @override
  String get configuration => 'কনফিগারেশন';

  @override
  String get restoreFromBackup => 'ব্যাকআপ থেকে রিস্টোর করুন';

  @override
  String get history => 'হিস্ট্রি';

  @override
  String get search => 'খুঁজুন';

  @override
  String get useAudioStream => 'অডিও স্ট্রিম ব্যবহার করুন';

  @override
  String get useAudioStreamDesc =>
      'ইন্টারনেট থেকে সরাসরি অডিও স্ট্রিম করুন ডাউনলোড না করে।';

  @override
  String get notUseAudioStreamDesc =>
      'অফলাইন ব্যবহারের জন্য অডিও ডাউনলোড করুন এবং ডেটা খরচ কমান।';

  @override
  String get audioSettings => 'অডিও সেটিংস';

  @override
  String get playbackSpeed => 'প্লেব্যাক স্পিড';

  @override
  String get playbackSpeedDesc => 'কুরআন তিলাওয়াতের স্পিড অ্যাডজাস্ট করুন।';

  @override
  String get waitForCurrentDownloadToFinish =>
      'বর্তমান ডাউনলোড শেষ হওয়ার জন্য অপেক্ষা করুন।';

  @override
  String get areYouSure => 'আপনি কি নিশ্চিত?';

  @override
  String get checkYourInternetConnection =>
      'আপনার ইন্টারনেট সংযোগ পরীক্ষা করুন।';

  @override
  String audioDownloadAlert(int requiredDownload, int totalVersesCount) {
    return '$totalVersesCount আয়াতের মধ্যে $requiredDownload ডাউনলোড করতে হবে।';
  }

  @override
  String get download => 'ডাউনলোড';

  @override
  String get audioDownload => 'অডিও ডাউনলোড';

  @override
  String get am => 'এএম';

  @override
  String get pm => 'পিএম';

  @override
  String get optimizingQuranScript => 'কুরআন স্ক্রিপ্ট অপটিমাইজ করা হচ্ছে';

  @override
  String get supportOnGithub => 'GitHub-এ সমর্থন করুন';

  @override
  String get forbiddenSalatTimes => 'নিষিদ্ধ নামাজের সময়';

  @override
  String get prayerTimes => 'নামাজের সময়সূচী';

  @override
  String get hanafi => 'হানাফী';

  @override
  String get shafie => 'শাফেয়ী';

  @override
  String get suhurEnd => 'সেহরির শেষ';

  @override
  String get iftarStart => 'ইফতার শুরু';

  @override
  String get tahajjudStart => 'তাহাজ্জুদ শুরু';

  @override
  String get tahajjud => 'তাহাজ্জুদ';

  @override
  String get dhuha => 'চাশত';

  @override
  String get indopakFont => 'ইন্দোপাক ফন্ট';

  @override
  String get uthmaniFont => 'উসমানী ফন্ট';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get goToSettings => 'সেটিংসে যান';

  @override
  String get scriptSettingsUpdated => 'স্ক্রিপ্ট সেটিংস পরিমার্জিত হয়েছে';

  @override
  String get scriptSettingsUpdatedDescription =>
      'আমরা স্ক্রিপ্টের বিকল্পগুলোকে আরও সহজ করেছি এবং নতুন ফন্ট যুক্ত করেছি।';

  @override
  String get enterPageNumber => '১ থেকে ৬০৪ এর মধ্যে একটি পৃষ্ঠা নম্বর লিখুন';

  @override
  String get deleteMushafData => 'মুসহাফ ডাটা মুছে ফেলুন';

  @override
  String get deleteMushafDataDescription =>
      'আপনি কি নিশ্চিত যে আপনি সমস্ত মুসহাফ ডাটা মুছে ফেলতে চান?';

  @override
  String get invalidPage => 'অকার্যকর পৃষ্ঠা (১-৬০৪)';

  @override
  String get goToPage => 'পৃষ্ঠায় যান';

  @override
  String get resources => 'রিসোর্স';

  @override
  String get mushaf => 'মুসহাফ';

  @override
  String get circleJojomInQuranScript => 'কুরআন স্ক্রিপ্টে বৃত্তাকার জজম/সুকুন';

  @override
  String get copy => 'কপি';

  @override
  String get share => 'শেয়ার';

  @override
  String get warningMessageOnIndopakTajweedEnable =>
      'কিছু ফন্টে ইন্দোনেশীয়-পাকিস্তানি (ইন্দোপাক) তাজবীদ রঙে কিছু রেন্ডারিং সমস্যা পাওয়া গেছে। তাই, স্ক্রিপ্টের রঙের ক্ষেত্রে আপনি কিছু অসামঞ্জস্যতা দেখতে পারেন। আপনি কি নিশ্চিত যে আপনি ইন্দোপাক-এ তাজবীদ প্রয়োগ করতে চান?';

  @override
  String get apply => 'প্রয়োগ করুন';

  @override
  String get warning => 'সতর্কতা';

  @override
  String get hijri => 'হিজরি';

  @override
  String get gregorian => 'গ্রেগরিয়ান';

  @override
  String get prayerTimesCalender => 'নামাজের সময়সূচী ক্যালেন্ডার';

  @override
  String get allowLocation => 'অবস্থান অনুমতি দিন';

  @override
  String get allowLocationDescription =>
      'স্বয়ংক্রিয়ভাবে নামাজের সময় আপডেট করে।';

  @override
  String get manualLocation => 'ম্যানুয়াল অবস্থান';

  @override
  String get manualLocationDescription =>
      'ম্যানুয়ালি দেশ ও শহর বেছে নিন। পরবর্তীতে শহর পরিবর্তন করলে নতুন অবস্থান নির্বাচন করতে হবে।';

  @override
  String get selectLocation => 'অবস্থান নির্বাচন করুন';

  @override
  String get selectCountry => 'দেশ নির্বাচন করুন';

  @override
  String get selectCity => 'শহর নির্বাচন করুন';

  @override
  String get sunRising => 'সূর্যোদয়';

  @override
  String get sunSetting => 'সূর্যাস্ত';

  @override
  String get sunTopOfTheHead => 'সূর্য মাথার উপরে';

  @override
  String get salatTime => 'নামাজের সময়';

  @override
  String get forbiddenSalatTime => 'নামাজের নিষিদ্ধ সময়';

  @override
  String get translationDatabase => 'অনুবাদ ডাটাবেস';

  @override
  String get translationDatabaseSubtitle =>
      'নির্বাচিত অনুবাদের টেক্সট ডাউনলোড হচ্ছে';

  @override
  String get tafsirCommentary => 'তাফসীর কমেন্টারি';

  @override
  String get tafsirCommentarySubtitle =>
      'তাফসীর সংক্রান্ত তথ্য প্রস্তুত করা হচ্ছে';

  @override
  String get wordByWordAnalysis => 'শব্দে শব্দে বিশ্লেষণ';

  @override
  String get wordByWordAnalysisSubtitle =>
      'শব্দভিত্তিক অর্থ প্রস্তুত করা হচ্ছে';

  @override
  String get audioRecitationSegments => 'অডিও তেলাওয়াত সেগমেন্ট';

  @override
  String get audioRecitationSegmentsSubtitle =>
      'আয়াতভিত্তিক অডিও টাইমিং সেটআপ করা হচ্ছে';

  @override
  String get locationQiblaMetadata => 'লোকেশন ও কিবলা মেটাডাটা';

  @override
  String get locationQiblaMetadataSubtitle =>
      'বিশ্বব্যাপী শহরের অবস্থান ডাটা ডাউনলোড করা হচ্ছে';

  @override
  String get preparingResources => 'প্রয়োজনীয় ফাইল প্রস্তুত করা হচ্ছে...';

  @override
  String get setupCompletedOpeningQuran =>
      'সেটআপ সম্পন্ন হয়েছে! আল-কুরআন খোলা হচ্ছে...';

  @override
  String get unexpectedErrorSetup =>
      'সেটআপের সময় একটিunexpected সমস্যা ঘটেছে।';

  @override
  String get heading => 'হেডিং';

  @override
  String get alignedWithKaaba => 'কাবার সাথে সারিবদ্ধ';

  @override
  String turnRight(Object degrees) {
    return '$degrees° ডানদিকে ঘুরুন';
  }

  @override
  String turnLeft(Object degrees) {
    return '$degrees° বামদিকে ঘুরুন';
  }

  @override
  String get streamingAndNetwork => 'স্ট্রিমিং ও নেটওয়ার্ক';

  @override
  String get next => 'পরবর্তী';

  @override
  String get now => 'এখন';

  @override
  String get current => 'বর্তমান';

  @override
  String get active => 'সক্রিয়';

  @override
  String get activeNow => 'এখন চলছে';

  @override
  String get hours => 'ঘণ্টা';

  @override
  String get minutes => 'মিনিট';

  @override
  String get seconds => 'সেকেন্ড';

  @override
  String get fastingAndVoluntaryTimes => 'রোজা ও নফল নামাজের সময়';

  @override
  String get imsak => 'ইমসাক';

  @override
  String get ishraqAndDuha => 'ইশরাক ও চাশত';

  @override
  String get lastThirdOfNight => 'রাতের শেষ তৃতীয়াংশ';

  @override
  String get awqatAlNahy => 'নামাজের নিষিদ্ধ সময় (আওকাতুন নাহয়)';

  @override
  String get forbiddenSunriseDescription =>
      'সূর্যোদয়ের শুরু থেকে এক বর্শা পরিমাণ ওপরে ওঠা পর্যন্ত (~১৫ মিনিট)';

  @override
  String get forbiddenNoonDescription =>
      'সূর্য ঠিক মাথার ওপর থেকে ঢলে পড়া পর্যন্ত (~৮ মিনিট)';

  @override
  String get forbiddenSunsetDescription =>
      'সূর্য হলুদ বর্ণ ধারণ করার পর থেকে সম্পূর্ণ ডোবা পর্যন্ত (~১৫ মিনিট)';

  @override
  String get forbiddenTimesHadith =>
      'সহীহ মুসলিমের (৮৩২) হাদীসে বর্ণিত, উকবা ইবনে আমির আল-জুহানী (রা.) বলেন:\n\n\"তিনটি সময়ে রাসূলুল্লাহ (সা.) আমাদের সালাত আদায় করতে বা মৃতদের দাফন করতে নিষেধ করেছেন:\n১. সূর্যোদয়ের শুরু থেকে পূর্ণরূপে ওপরে ওঠা পর্যন্ত (~১৫ মিনিট)।\n২. ঠিক দ্বিপ্রহরে সূর্য মধ্যাকাশে থাকা থেকে ঢলে পড়ার পূর্ব পর্যন্ত (~৮-১০ মিনিট)।\n৩. সূর্যাস্তের সময় সূর্য হলুদ হওয়া থেকে সম্পূর্ণ অস্ত যাওয়া পর্যন্ত (~১৫ মিনিট)।\"';

  @override
  String get readMoreOnIslamQA => 'IslamQA-তে সম্পূর্ণ ফতোয়া পড়ুন';

  @override
  String get asrJurisprudence => 'আসরের মাযহাব নির্ধারণ';

  @override
  String get shafieDescription => 'সাধারণ (শাফেয়ী, মালেকী, হাম্বলী)';

  @override
  String get hanafiDescription => 'হানাফী মাযহাব';

  @override
  String get shafieShadow => 'সাধারণ (ছায়া ১ গুণ)';

  @override
  String get hanafiShadow => 'হানাফী (ছায়া ২ গুণ)';

  @override
  String get calculationAndJurisprudence => 'ক্যালকুলেশন ও মাযহাব';

  @override
  String get notificationsAndAudio => 'নোটিফিকেশন ও অডিও';

  @override
  String get enablePrayerReminders => 'নামাজের রিমাইন্ডার চালু করুন';

  @override
  String get enablePrayerRemindersDescription =>
      'আসন্ন সকল নামাজের সময় নোটিফিকেশন অ্যালার্ট পান।';

  @override
  String get adjustReminderTimingDescription =>
      'নামাজের প্রকৃত সময় থেকে রিমাইন্ডার সময় আগে-পিছে (+/- মিনিট) নির্ধারণ করুন।';

  @override
  String get exactTime => 'সঠিক সময়';

  @override
  String actualTime(String time) {
    return 'প্রকৃত সময়: $time';
  }

  @override
  String get jumpToToday => 'আজকের তারিখে যান';

  @override
  String get dateAndHijri => 'তারিখ / হিজরি';

  @override
  String get selectedLocation => 'নির্বাচিত অবস্থান';

  @override
  String nextPrayerLabel(String prayerName) {
    return 'পরবর্তী: $prayerName';
  }

  @override
  String currentPrayerLabel(String prayerName) {
    return 'এখন: $prayerName';
  }

  @override
  String startsAt(String prayerName, String time) {
    return '$prayerName শুরু $time';
  }

  @override
  String get continueReading => 'পড়া চালিয়ে যান';

  @override
  String get lastRead => 'সর্বশেষ পাঠ';

  @override
  String get resume => 'শুরু করুন';

  @override
  String get startReading => 'পড়া শুরু করুন';

  @override
  String get verses => 'আয়াত';

  @override
  String get ayah => 'আয়াত';

  @override
  String get edit => 'সম্পাদনা';

  @override
  String get searchAll => 'সব';

  @override
  String get searchArabic => 'আরবি';

  @override
  String get searchQuranHint => 'কুরআন, সূরা, ২:২৫৫, অনুবাদ খুঁজুন...';

  @override
  String get searchFiltersAndOptions => 'অনুসন্ধান ফিল্টার ও বিকল্পসমূহ';

  @override
  String get exactPhrase => 'হুবহু শব্দগুচ্ছ';

  @override
  String surahsFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countStringটি সূরা পাওয়া গেছে',
      one: '১টি সূরা পাওয়া গেছে',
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
      other: '$countStringটি আয়াত পাওয়া গেছে',
      one: '১টি আয়াত পাওয়া গেছে',
    );
    return '$_temp0';
  }

  @override
  String noMatchingSurahs(String query) {
    return '\"$query\" দিয়ে কোনো সূরা পাওয়া যায়নি';
  }

  @override
  String get noResultsFound => 'কোনো ফলাফল পাওয়া যায়নি';

  @override
  String get trySearchingFor =>
      'একটি সূরার নাম, আয়াত নম্বর (যেমন ২:২৫৫), বা বিষয় দিয়ে অনুসন্ধান করুন';

  @override
  String allSurahsCount(int count) {
    return 'সকল সূরা ($count)';
  }

  @override
  String activeShortcutsCount(int count) {
    return 'সক্রিয় শর্টকাট ($count)';
  }

  @override
  String get noActiveShortcuts => 'কোনো সক্রিয় শর্টকাট নেই';

  @override
  String get customize => 'কাস্টমাইজ';

  @override
  String get bismillahPreview => 'বিসমিল্লাহ প্রিভিউ';

  @override
  String get tajweedRules => 'তাজবীদ নিয়ম';

  @override
  String get makki => 'মাক্কী';

  @override
  String get madani => 'মাদানী';

  @override
  String get exactPhraseMatch => 'হুবহু শব্দগুচ্ছ মিলান';

  @override
  String get matchExactWordsDesc =>
      'ধারাবাহিক ক্রমানুসারে হুবহু শব্দগুলো মিলান';

  @override
  String get filterBySurah => 'সূরা অনুযায়ী ফিল্টার';

  @override
  String get all114SurahsEntireQuran => 'সকল ১১৪টি সূরা (সম্পূর্ণ কুরআন)';

  @override
  String get revelationType => 'নাযিলের স্থান';

  @override
  String get searchInTranslations => 'অনুবাদে অনুসন্ধান করুন';

  @override
  String get searchInTafsirs => 'তাফসীরে অনুসন্ধান করুন';

  @override
  String activeCount(int selected, int total) {
    return '$selected/$total সক্রিয়';
  }

  @override
  String get recentSearches => 'সাম্প্রতিক অনুসন্ধান';

  @override
  String get clearAll => 'সব মুছুন';

  @override
  String get searchGuideTitle => 'পবিত্র কুরআন অনুসন্ধান করুন';

  @override
  String get searchGuideDescription =>
      'সূরা নাম, আয়াত নম্বর (যেমন ২:২৫৫), অথবা অনুবাদ ও তাফসীরের শব্দ দিয়ে অনুসন্ধান করুন।';

  @override
  String get madani15Line => '১৫ লাইনের মাদানী';

  @override
  String get totalPagesCount => '৬০৪ পৃষ্ঠা';

  @override
  String get wordAudio => 'শব্দে অডিও';

  @override
  String get offlineReady => 'অফলাইনে প্রস্তুত';

  @override
  String get vectorFonts => 'ভেক্টর ফন্ট';

  @override
  String get madaniMushafLayout => 'মাদানী মুসহাফ লেআউট';

  @override
  String get kfgqpcDescription => 'বাদশাহ ফাহাদ কুরআন মুদ্রণ কমপ্লেক্স (V4)';

  @override
  String get downloadingMushafPackage => 'মুসহাফ প্যাকেজ ডাউনলোড হচ্ছে...';

  @override
  String get extractingAndInstallingData =>
      'ডাটা এক্সট্র্যাক্ট ও ইনস্টল হচ্ছে...';

  @override
  String get settingUpOfflinePages => 'অফলাইন পৃষ্ঠা প্রস্তুত হচ্ছে...';

  @override
  String get fetchingLayoutArchive => 'লেআউট সংগ্রহ করা হচ্ছে...';

  @override
  String get keepAppOpenDuringDownload =>
      'ডাউনলোড সম্পন্ন হওয়া পর্যন্ত দয়া করে অ্যাপটি খোলা রাখুন।';

  @override
  String get downloadFailed => 'ডাউনলোড ব্যর্থ হয়েছে';

  @override
  String get retryDownload => 'পুনরায় ডাউনলোড চেষ্টা করুন';

  @override
  String get packageSize => 'প্যাকেজের আকার';

  @override
  String get loadingMushafPage => 'মুসহাফ পৃষ্ঠা লোড হচ্ছে...';

  @override
  String get quickPageJump => 'দ্রুত পৃষ্ঠা পরিবর্তন';

  @override
  String get searchSurahHint => 'নাম বা নম্বর দিয়ে সূরা খুঁজুন...';

  @override
  String get fullscreen => 'পূর্ণ পর্দা';

  @override
  String get back => 'ফিরে যান';

  @override
  String get script => 'স্ক্রিপ্ট';

  @override
  String get muted => 'মিউট';

  @override
  String get alerts => 'অ্যালার্ট';

  @override
  String get off => 'বন্ধ';

  @override
  String get on => 'চালু';

  @override
  String get homeAndLockWidgets => 'হোম ও লক স্ক্রিন উইজেট';

  @override
  String get glanceableWidgets => 'একনজরে উইজেট';

  @override
  String get glanceableWidgetsDesc =>
      'আপনার হোম স্ক্রিন ও লক স্ক্রিনে প্রতিদিনের আয়াত ও নামাজের সময় প্রদর্শন করুন।';

  @override
  String get ayahWidgetDisplayMode => 'আয়াত উইজেট ডিসপ্লে মোড';

  @override
  String get dailyInspiringAyah =>
      'প্রতিদিনের অনুপ্রেরণামূলক আয়াত (নির্বাচিত)';

  @override
  String get dailyInspiringAyahDesc =>
      '৩৬৫+ নির্বাচিত আয়াত নিয়ে প্রতিদিন মধ্যরাতে স্বয়ংক্রিয়ভাবে পরিবর্তিত হয়।';

  @override
  String get lastReadAyah => 'সর্বশেষ পঠিত আয়াত';

  @override
  String get lastReadAyahDesc =>
      'সহজ ১-ট্যাপে পড়া চালিয়ে নিতে আপনার সর্বশেষ পঠিত স্থানের সাথে সিঙ্ক হয়।';

  @override
  String get pinnedCustomVerse => 'পিন করা নিজস্ব আয়াত';

  @override
  String get randomDailyAyah => 'দৈবচয়ন দৈনিক আয়াত';

  @override
  String get randomDailyAyahDesc =>
      'নতুন ভাবনার জন্য প্রতিদিন একটি নতুন আয়াত নির্বাচন করে।';

  @override
  String get updateAllWidgetsNow => 'সকল উইজেট এখনই আপডেট করুন';

  @override
  String get widgetsUpdatedSuccessfully => 'উইজেট সফলভাবে আপডেট করা হয়েছে!';

  @override
  String get ayahPinnedToWidgets =>
      'আয়াতটি হোম ও লক স্ক্রিন উইজেটে পিন করা হয়েছে!';

  @override
  String get pinToWidgets => 'উইজেটে পিন করুন';

  @override
  String get selectPinnedAyah => 'পিন করার আয়াত নির্বাচন করুন';

  @override
  String get saveAndApplyToWidget => 'সংরক্ষণ ও উইজেটে প্রয়োগ করুন';

  @override
  String get howToAddWidgets => 'উইজেট যুক্ত করার নিয়ম';

  @override
  String get customizeWidgetAyahAndPrayers =>
      'উইজেটের আয়াত ও নামাজের সময় কাস্টমাইজ করুন';

  @override
  String get customizeWidgetAyahAndPrayersDesc =>
      'প্রতিদিনের নির্বাচিত, সর্বশেষ পঠিত বা নিজের পছন্দের পিন করা আয়াত বেছে নিন';

  @override
  String get accountAndSync => 'অ্যাকাউন্ট ও ক্লাউড সিঙ্ক';

  @override
  String get signIn => 'সাইন ইন';

  @override
  String get signUp => 'অ্যাকাউন্ট তৈরি করুন';

  @override
  String get signOut => 'সাইন আউট';

  @override
  String get deleteAccount => 'অ্যাকাউন্ট ও ডেটা মুছুন';

  @override
  String get deleteAccountTitle => 'অ্যাকাউন্ট মুছে ফেলবেন?';

  @override
  String get deleteAccountWarning =>
      'এটি স্থায়ীভাবে আপনার অ্যাকাউন্ট এবং ক্লাউডে সংরক্ষিত সমস্ত নোট, বুকমার্ক ও পঠন ইতিহাস মুছে ফেলবে। এই কাজটি পূর্বাবস্থায় ফিরিয়ে আনা যাবে না।';

  @override
  String get deleteAccountConfirm => 'হ্যাঁ, সবকিছু মুছুন';

  @override
  String get syncNow => 'এখনই সিঙ্ক করুন';

  @override
  String get syncing => 'সিঙ্ক হচ্ছে...';

  @override
  String get syncSuccess => 'ডেটা সফলভাবে সিঙ্ক হয়েছে!';

  @override
  String get syncFailed => 'সিঙ্ক ব্যর্থ হয়েছে। ইন্টারনেট সংযোগ পরীক্ষা করুন।';

  @override
  String get googleSignIn => 'Google দিয়ে এগিয়ে যান';

  @override
  String get email => 'ইমেইল ঠিকানা';

  @override
  String get password => 'পাসওয়ার্ড';

  @override
  String get fullName => 'পূর্ণ নাম';

  @override
  String get forgotPassword => 'পাসওয়ার্ড ভুলে গেছেন?';

  @override
  String get sendResetLink => 'রিসেট লিংক পাঠান';

  @override
  String get resetPasswordEmailSent =>
      'আপনার ইমেইলে পাসওয়ার্ড রিসেট লিংক পাঠানো হয়েছে!';

  @override
  String get continueAsGuest => 'গেস্ট হিসেবে চালিয়ে যান';

  @override
  String get alreadyHaveAccount => 'ইতিমধ্যে অ্যাকাউন্ট আছে? সাইন ইন করুন';

  @override
  String get dontHaveAccount => 'অ্যাকাউন্ট নেই? তৈরি করুন';

  @override
  String get privacyPolicyNotice =>
      'এগিয়ে যাওয়ার মাধ্যমে, আপনি আমাদের সেবা শর্তাবলী এবং গোপনীয়তা নীতিতে সম্মতি দিচ্ছেন।';

  @override
  String get guestUser => 'গেস্ট ব্যবহারকারী';

  @override
  String get syncedCloudBackup => 'ক্লাউড সিঙ্ক্রোনাইজেশন';

  @override
  String get syncedCloudBackupDesc =>
      'আপনার সমস্ত ডিভাইসে আপনার নোট, পিন এবং পঠন ইতিহাস সুরক্ষিত ও সিঙ্ক রাখুন।';

  @override
  String get alHadith => 'আল হাদিস';

  @override
  String get hadithCompanion => 'সহযোগী';

  @override
  String get hadithCompanionDesc =>
      'সহীহ বুখারী, মুসলিম এবং নির্ভরযোগ্য হাদীস সংকলন।';

  @override
  String get open => 'খুলুন';

  @override
  String get install => 'ইনস্টল';

  @override
  String get companionApps => 'সহযোগী অ্যাপসমূহ';

  @override
  String get hadithCollectionsBrief => 'বুখারী, মুসলিম এবং অন্যান্য';

  @override
  String get explore => 'দেখুন';

  @override
  String get ourIslamicCompanionApps => 'আমাদের অন্যান্য ইসলামিক অ্যাপসমূহ';

  @override
  String get ourIslamicCompanionAppsDesc =>
      'মুসলিম উম্মাহর জন্য সম্পূর্ণ বিনামূল্যে ও বিজ্ঞাপনহীনভাবে আল্লাহর সন্তুষ্টির উদ্দেশ্যে (সদকায়ে জারিয়া) তৈরি।';

  @override
  String get reminderRingtone => 'রিমাইন্ডার রিংটোন';

  @override
  String get chooseRingtone => 'রিংটোন নির্বাচন করুন';

  @override
  String get chooseRingtoneDescription =>
      'সিস্টেম সাউন্ড বা ডিভাইসের অডিও থেকে বেছে নিন';

  @override
  String get defaultSound => 'অ্যাপ ডিফল্ট (notification_sound.wav)';

  @override
  String get systemNotification => 'সিস্টেম ডিফল্ট নোটিফিকেশন';

  @override
  String get systemAlarm => 'সিস্টেম ডিফল্ট অ্যালার্ম';

  @override
  String get systemRingtone => 'সিস্টেম ফোন রিংটোন';

  @override
  String get previewSound => 'শব্দ শুনুন';

  @override
  String get stopPreview => 'প্রিভিউ বন্ধ করুন';

  @override
  String get testNotification => 'টেস্ট নোটিফিকেশন পাঠান';

  @override
  String get testNotificationSent =>
      'টেস্ট নোটিফিকেশন পাঠানো হয়েছে! আপনার নোটিফিকেশন চেক করুন।';

  @override
  String get quickPresets => 'কুইক প্রিসেট';

  @override
  String get reminderModeOff => 'বন্ধ';

  @override
  String get reminderModeNotification => 'নোটিফিকেশন';

  @override
  String get reminderModeAlarm => 'অ্যালার্ম';

  @override
  String get testAlarm => 'অ্যালার্ম পরীক্ষা করুন';

  @override
  String get testAlarmSent => 'ফুল-স্ক্রিন অ্যালার্ম টেস্ট পাঠানো হয়েছে';

  @override
  String get stopAlarm => 'অ্যালার্ম বন্ধ করুন';

  @override
  String get snooze => 'স্নুজ';

  @override
  String get snoozed10Min => '১০ মিনিটের জন্য স্নুজ করা হয়েছে';

  @override
  String get fullScreenAlarmPermission => 'ফুল-স্ক্রিন অ্যালার্ম অনুমতি';

  @override
  String get fullScreenAlarmPermissionDesc =>
      'ফোন লক থাকা অবস্থায় অ্যালার্মকে স্ক্রিন জাগানোর অনুমতি দিন';

  @override
  String get grantPermission => 'অনুমতি দিন';

  @override
  String get adhanSound => 'আযান';

  @override
  String get batteryOptimizationTitle => 'ব্যাটারি অপ্টিমাইজেশন ছাড়';

  @override
  String get batteryOptimizationDesc =>
      'আপনার ডিভাইসে যথাসময়ে নামাজের অ্যালার্ম বাজাতে ব্যাকগ্রাউন্ডে চলার অনুমতি দিন';

  @override
  String get prayerGuidanceSetupTitle => 'নামাজের রিমাইন্ডার গাইড ও সেটআপ';

  @override
  String get prayerGuidanceSetupDesc =>
      'অ্যালার্ম, আযানের সুর এবং প্রয়োজনীয় অনুমতি নির্ধারণ করুন';

  @override
  String get neverMissAPrayer => 'কোনো নামাজ যেন বাদ না পড়ে';

  @override
  String get prayerGuidanceHeaderDesc =>
      'আযানসহ ফুল-স্ক্রিন অ্যালার্ম অথবা হালকা নোটিফিকেশনের মধ্যে বেছে নিন';

  @override
  String get howRemindersWork => 'রিমাইন্ডার কীভাবে কাজ করে';

  @override
  String get fullScreenAlarmModeTitle => 'ফুল-স্ক্রিন অ্যালার্ম';

  @override
  String get fullScreenAlarmModeDesc =>
      'লকস্ক্রিনে স্বয়ংক্রিয়ভাবে আযান, ক্যালিগ্রাফি এবং স্টপ/স্নুজ বাটন প্রদর্শন করে। বিশেষ করে ফজরের নামাজের জন্য অত্যন্ত উপযোগী।';

  @override
  String get gentleNotificationModeTitle => 'হালকা নোটিফিকেশন';

  @override
  String get gentleNotificationModeDesc =>
      'রিমাইন্ডার সাউন্ডসহ সাধারণ নোটিফিকেশন ব্যানার। কাজের সময়ের জন্য উপযুক্ত।';

  @override
  String get presetBalanced => 'ভারসাম্যপূর্ণ';

  @override
  String get presetBalancedSubtitle =>
      'ফজর অ্যালার্ম ⏰ + অন্যান্য নোটিফিকেশন 🔔';

  @override
  String get presetAllAlarms => 'সবগুলো অ্যালার্ম';

  @override
  String get presetAllAlarmsSubtitle =>
      'সবগুলো নামাজের জন্যই ফুল-স্ক্রিন অ্যালার্ম';

  @override
  String get presetAllNotifications => 'সবগুলো নোটিফিকেশন';

  @override
  String get presetAllNotificationsSubtitle =>
      'শুধুমাত্র হালকা ব্যানার নোটিফিকেশন';

  @override
  String get saveAndReturn => 'সংরক্ষণ করুন ও ফিরে যান';

  @override
  String get saveAndGetStarted => 'সংরক্ষণ করুন ও শুরু করুন';

  @override
  String get granted => 'অনুমতি দেওয়া হয়েছে';

  @override
  String get requiredPermissions => 'প্রয়োজনীয় অনুমতিসমূহ';

  @override
  String get skip => 'স্কিপ';

  @override
  String get skipForNow => 'আপাতত স্কিপ করুন';

  @override
  String get exactAlarmPermission => 'সঠিক অ্যালার্ম';

  @override
  String get exactAlarmPermissionDesc =>
      'নামাজের নির্ধারিত সময়ে নিখুঁতভাবে অ্যালার্ম চালু করে';

  @override
  String get appDefaultTone => 'অ্যাপ ডিফল্ট টোন';

  @override
  String get systemAlarmTone => 'সিস্টেম অ্যালার্ম টোন';

  @override
  String get customCoordinatesOrAddress => 'কাস্টম স্থানাঙ্ক / ঠিকানা';

  @override
  String get customCoordinatesOrAddressDesc =>
      'ঠিকানা খুঁজুন অথবা অক্ষাংশ ও দ্রাঘিমাংশ লিখুন';

  @override
  String get addressOrTownHint => 'ঠিকানা বা এলাকার নাম';

  @override
  String get latitudeRangeLabel => 'অক্ষাংশ (-৯০..৯০)';

  @override
  String get longitudeRangeLabel => 'দ্রাঘিমাংশ (-১৮০..১৮০)';

  @override
  String get optionalCityLabelHint => 'ঐচ্ছিক শহর / নাম';

  @override
  String get invalidLatitudeError => 'অক্ষাংশ -৯০ থেকে ৯০ এর মধ্যে হতে হবে';

  @override
  String get invalidLongitudeError =>
      'দ্রাঘিমাংশ -১৮০ থেকে ১৮০ এর মধ্যে হতে হবে';

  @override
  String get lowCompassAccuracyCalibration =>
      'কম্পাসের নির্ভুলতা কম — ক্যালিব্রেট করতে ফোনটি ৮-আকৃতিতে ঘোরান';

  @override
  String get distanceLabel => 'দূরত্ব';
}
