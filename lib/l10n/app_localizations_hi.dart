// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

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
    return '$ayahKey के लिए तफ़सीर उपलब्ध नहीं है';
  }

  @override
  String tafsirFoundAt(String anotherAyahLinkKey) {
    return 'तफ़सीर यहां मिलेगा: $anotherAyahLinkKey';
  }

  @override
  String tafsirJumpTo(String anotherAyahLinkKey) {
    return '$anotherAyahLinkKey पर जाएं';
  }

  @override
  String get hizb => 'हिज़्ब';

  @override
  String get juz => 'जुज़';

  @override
  String get page => 'पेज';

  @override
  String get ruku => 'रुकू';

  @override
  String get languageSettings => 'भाषा सेटिंग्स';

  @override
  String surahAyah(String surahName, String ayahKey) {
    return '$surahName $ayahKey';
  }

  @override
  String ayahsCount(String count) {
    return '$count आयतें';
  }

  @override
  String get saveAndDownload => 'सहेजें और डाउनलोड करें';

  @override
  String get appSetup => 'App Setup';

  @override
  String get appLanguage => 'ऐप की भाषा';

  @override
  String get selectAppLanguage => 'ऐप की भाषा चुनें...';

  @override
  String get pleaseSelectOne => 'कृपया एक चुनें';

  @override
  String get quranTranslationLanguage => 'कुरान अनुवाद की भाषा';

  @override
  String get selectTranslationLanguage => 'अनुवाद की भाषा चुनें...';

  @override
  String get quranTranslationBook => 'कुरान अनुवाद की किताब';

  @override
  String get selectTranslationBook => 'अनुवाद की किताब चुनें...';

  @override
  String get quranTafsirLanguage => 'कुरान तफ़सीर की भाषा';

  @override
  String get selectTafsirLanguage => 'तफ़सीर की भाषा चुनें...';

  @override
  String get quranTafsirBook => 'क़ुरआन की तफ़सीर की किताब';

  @override
  String get selectTafsirBook => 'तफ़सीर की किताब चुनें...';

  @override
  String get quranScriptAndStyle => 'कुरान स्क्रिप्ट और स्टाइल';

  @override
  String get justAMoment => 'बस एक पल...';

  @override
  String processProgress(String processName, String percentage) {
    return '$processName $percentage';
  }

  @override
  String get success => 'सफल';

  @override
  String get retry => 'फिर से कोशिश करें';

  @override
  String get unableToDownloadResources =>
      'रिसोर्स डाउनलोड करने में असमर्थ...\nकुछ गड़बड़ हो गई';

  @override
  String get downloadingSegmentedQuranRecitation =>
      'शब्द-दर-शब्द क़ुरआन तिलावत डाउनलोड हो रही है';

  @override
  String get processingSegmentedQuranRecitation =>
      'शब्द-दर-शब्द क़ुरआन तिलावत तैयार की जा रही है';

  @override
  String get footnote => 'पाद-टिप्पणी';

  @override
  String get tafsir => 'तफ़सीर';

  @override
  String get wordByWord => 'शब्द दर शब्द';

  @override
  String get pleaseSelectRequiredOption => 'कृपया जरूरी ऑप्शन चुनें';

  @override
  String get rememberHomeTab => 'होम टैब याद रखें';

  @override
  String get rememberHomeTabSubtitle =>
      'ऐप होम स्क्रीन में आखिरी खोले गए टैब को याद रखेगा।';

  @override
  String get wakeLock => 'स्क्रीन चालू रखें';

  @override
  String get wakeLockSubtitle =>
      'क़ुरआन पढ़ते समय स्क्रीन को अपने आप बंद होने से रोकें।';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get appTheme => 'ऐप थीम';

  @override
  String get quranStyle => 'कुरान स्टाइल';

  @override
  String get changeTheme => 'थीम बदलें';

  @override
  String get verseCount => 'आयतों की संख्या: ';

  @override
  String get translation => 'अनुवाद';

  @override
  String get tafsirNotFound => 'नहीं मिला';

  @override
  String get moreInfo => 'और जानकारी';

  @override
  String get playAudio => 'ऑडियो चलाएं';

  @override
  String get preview => 'पूर्वावलोकन';

  @override
  String get loading => 'लोड हो रहा है...';

  @override
  String get errorFetchingAddress => 'पता लाने में त्रुटि';

  @override
  String get addressNotAvailable => 'पता उपलब्ध नहीं';

  @override
  String get latitude => 'अक्षांश: ';

  @override
  String get longitude => 'देशांतर: ';

  @override
  String get name => 'नाम: ';

  @override
  String get location => 'स्थान: ';

  @override
  String get parameters => 'पैरामीटर: ';

  @override
  String get selectCalculationMethod => 'नमाज़ का समय गणना पद्धति चुनें';

  @override
  String get shareSelectAyahs => 'चुनी हुई आयतें शेयर करें';

  @override
  String get selectionEmpty => 'कोई आयत नहीं चुनी गई';

  @override
  String get generatingImagePleaseWait =>
      'इमेज बना रहे हैं... कृपया इंतजार करें';

  @override
  String get asImage => 'इमेज के रूप में';

  @override
  String get asText => 'टेक्स्ट के रूप में';

  @override
  String get playFromSelectedAyah => 'चुनी हुई आयत से चलाएं';

  @override
  String get toTafsir => 'तफ़सीर पर';

  @override
  String get selectAyah => 'आयत चुनें';

  @override
  String get toAyah => 'आयत पर';

  @override
  String get searchForASurah => 'सूरह खोजें';

  @override
  String get bugReportTitle => 'बग रिपोर्ट';

  @override
  String get audioCached => 'ऑडियो कैश्ड';

  @override
  String get others => 'अन्य';

  @override
  String get quranTranslationAyahOneMustEnabled =>
      'कुरान|अनुवाद|आयत, एक को चालू रखना जरूरी है';

  @override
  String get quranFontSize => 'कुरान फॉन्ट साइज';

  @override
  String get quranLineHeight => 'कुरान लाइन हाइट';

  @override
  String get translationAndTafsirFontSize => 'अनुवाद और तफ़सीर फॉन्ट साइज';

  @override
  String get quranAyah => 'कुरान आयत';

  @override
  String get topToolbar => 'टॉप टूलबार';

  @override
  String get keepOpenWordByWord => 'शब्द दर शब्द खुला रखें';

  @override
  String get wordByWordHighlight => 'शब्द दर शब्द हाइलाइट';

  @override
  String get quranScriptSettings => 'कुरान स्क्रिप्ट सेटिंग्स';

  @override
  String surahName(String nameSimple) {
    return '$nameSimple';
  }

  @override
  String get pageNumber => 'पेज: ';

  @override
  String get quranResources => 'कुरान रिसोर्स';

  @override
  String alreadySelected(String name) {
    return 'भाषा \'$name\' पहले से चुनी हुई है।';
  }

  @override
  String get unableToGetCompassData => 'कंपास डेटा पाने में असमर्थ';

  @override
  String get deviceDoesNotHaveSensors => 'डिवाइस में सेंसर नहीं हैं!';

  @override
  String get north => 'उत्तर';

  @override
  String get east => 'पूर्व';

  @override
  String get south => 'दक्षिण';

  @override
  String get west => 'पश्चिम';

  @override
  String get address => 'पता: ';

  @override
  String get change => 'बदलें';

  @override
  String get calculationMethod => 'गणना पद्धति: ';

  @override
  String get downloadPrayerTime => 'नमाज के समय डाउनलोड करें';

  @override
  String get calculationMethodsListEmpty =>
      'कैलकुलेशन मेथड्स की लिस्ट खाली है।';

  @override
  String get noCalculationMethodWithLocationData =>
      'लोकेशन डेटा के साथ कोई कैलकुलेशन मेथड नहीं मिला।';

  @override
  String get prayerSettings => 'नमाज सेटिंग्स';

  @override
  String get reminderSettings => 'रिमाइंडर सेटिंग्स';

  @override
  String get adjustReminderTime => 'रिमाइंडर टाइम एडजस्ट करें';

  @override
  String get enforceAlarmSound => 'अलार्म साउंड को लागू करें';

  @override
  String get enforceAlarmSoundDescription =>
      'अगर चालू किया, तो यह फीचर अलार्म को यहां सेट वॉल्यूम पर बजाएगा, भले फोन का साउंड कम हो। इससे अलार्म मिस नहीं होगा।';

  @override
  String get volume => 'वॉल्यूम';

  @override
  String get atPrayerTime => 'नमाज के समय पर';

  @override
  String minBefore(int minutes) {
    return '$minutes मिनट पहले';
  }

  @override
  String minAfter(int minutes) {
    return '$minutes मिनट बाद';
  }

  @override
  String prayerTimeIsAt(String prayerName, String prayerTime) {
    return '$prayerName का समय $prayerTime है';
  }

  @override
  String itsTimeOf(String prayerName) {
    return '$prayerName का समय हो गया है';
  }

  @override
  String get stopTheAdhan => 'अजान रोकें';

  @override
  String dateFoundEmpty(String date) {
    return '$date खाली मिला';
  }

  @override
  String get today => 'आज';

  @override
  String get left => 'बाकी';

  @override
  String reminderAdded(String prayerName) {
    return '$prayerName के लिए रिमाइंडर जोड़ा गया';
  }

  @override
  String get allowNotificationPermission =>
      'इस फीचर को इस्तेमाल करने के लिए नोटिफिकेशन परमिशन दें';

  @override
  String reminderRemoved(String prayerName) {
    return '$prayerName का रिमाइंडर हटाया गया';
  }

  @override
  String get getPrayerTimesAndQibla => 'नमाज के समय और किबला पाएं';

  @override
  String get getPrayerTimesAndQiblaDescription =>
      'किसी भी लोकेशन के लिए नमाज के समय और किबला कैलकुलेट करें।';

  @override
  String get getFromGPS => 'जीपीएस से पाएं';

  @override
  String get or => 'या';

  @override
  String get selectYourCity => 'अपना शहर चुनें';

  @override
  String get noteAboutGPS =>
      'नोट: अगर आप जीपीएस इस्तेमाल नहीं करना चाहते या सुरक्षित नहीं लगता, तो अपना शहर चुन सकते हैं।';

  @override
  String get downloadingLocationResources =>
      'लोकेशन रिसोर्स डाउनलोड कर रहे हैं...';

  @override
  String get somethingWentWrong => 'कुछ गड़बड़ हो गई';

  @override
  String get selectYourCountry => 'अपना देश चुनें';

  @override
  String get searchForACountry => 'देश खोजें';

  @override
  String get selectYourAdministrator => 'अपना प्रशासनिक क्षेत्र चुनें';

  @override
  String get searchForAnAdministrator => 'प्रशासनिक क्षेत्र खोजें';

  @override
  String get searchForACity => 'शहर खोजें';

  @override
  String get pleaseEnableLocationService => 'कृपया लोकेशन सर्विस चालू करें';

  @override
  String get donateUs => 'हमें दान दें';

  @override
  String get underDevelopment => 'डेवलपमेंट में';

  @override
  String get versionLoading => 'लोड हो रहा है...';

  @override
  String get alQuran => 'अल कुरान';

  @override
  String get mainMenu => 'मेन मेन्यू';

  @override
  String get notes => 'नोट्स';

  @override
  String get pinned => 'पिन किए हुए';

  @override
  String get jumpToAyah => 'आयत पर जाएं';

  @override
  String get shareMultipleAyah => 'कई आयतें शेयर करें';

  @override
  String get shareThisApp => 'यह ऐप शेयर करें';

  @override
  String get giveRating => 'रेटिंग दें';

  @override
  String get bugReport => 'बग रिपोर्ट';

  @override
  String get privacyPolicy => 'प्राइवेसी पॉलिसी';

  @override
  String get aboutTheApp => 'ऐप के बारे में';

  @override
  String get resetTheApp => 'ऐप रीसेट करें';

  @override
  String get resetAppWarningTitle => 'ऐप डेटा रीसेट करें';

  @override
  String get resetAppWarningMessage =>
      'क्या आप ऐप रीसेट करना चाहते हैं? आपका सारा डेटा खो जाएगा, और आपको ऐप फिर से सेटअप करना पड़ेगा।';

  @override
  String get cancel => 'कैंसल';

  @override
  String get reset => 'रीसेट';

  @override
  String get shareAppSubject => 'यह अल कुरान ऐप देखें!';

  @override
  String shareAppBody(String appLink) {
    return 'अस्सलामुअलैकुम! यह अल कुरान ऐप रोज पढ़ने और सोचने के लिए देखें। यह अल्लाह के कलाम से जुड़ने में मदद करता है। यहां डाउनलोड करें: $appLink';
  }

  @override
  String get openDrawerTooltip => 'ड्रावर खोलें';

  @override
  String get quran => 'कुरान';

  @override
  String get prayer => 'नमाज';

  @override
  String get qibla => 'किबला';

  @override
  String get audio => 'ऑडियो';

  @override
  String get surah => 'सूरह';

  @override
  String get pages => 'पेज';

  @override
  String get note => 'नोट:';

  @override
  String get linkedAyahs => 'लिंक्ड आयतें:';

  @override
  String get emptyNoteCollection =>
      'यह नोट कलेक्शन खाली है।\nयहां देखने के लिए कुछ नोट्स जोड़ें।';

  @override
  String get emptyPinnedCollection =>
      'इस कलेक्शन में अभी कोई आयत पिन नहीं की गई।\nदेखने के लिए आयतें पिन करें।';

  @override
  String get noContentAvailable => 'कोई कंटेंट उपलब्ध नहीं।';

  @override
  String failedToLoadCollections(String error) {
    return 'कलेक्शन लोड करने में फेल: $error';
  }

  @override
  String searchByCollectionName(String collectionType) {
    return '$collectionType नाम से खोजें...';
  }

  @override
  String get sortBy => 'सॉर्ट बाय';

  @override
  String noCollectionAddedYet(String collectionType) {
    return 'अभी कोई $collectionType नहीं जोड़ा गया';
  }

  @override
  String pinnedItemsCount(int count) {
    return '$count पिन किए हुए आइटम';
  }

  @override
  String notesCount(int count) {
    return '$count नोट्स';
  }

  @override
  String get emptyNameNotAllowed => 'खाली नाम allowed नहीं';

  @override
  String updatedTo(String collectionName) {
    return '$collectionName में अपडेट किया गया';
  }

  @override
  String get changeName => 'नाम बदलें';

  @override
  String get changeColor => 'कलर बदलें';

  @override
  String get colorUpdated => 'कलर अपडेट किया गया';

  @override
  String collectionDeleted(String collectionName) {
    return '$collectionName डिलीट किया गया';
  }

  @override
  String get delete => 'डिलीट';

  @override
  String get save => 'सेव';

  @override
  String get collectionNameCannotBeEmpty => 'कलेक्शन नाम खाली नहीं हो सकता।';

  @override
  String get addedNewCollection => 'नया कलेक्शन जोड़ा गया';

  @override
  String ayahCount(int count) {
    return '$count आयत';
  }

  @override
  String get byNameAtoZ => 'नाम A-Z';

  @override
  String get byNameZtoA => 'नाम Z-A';

  @override
  String get byElementNumberAscending => 'एलीमेंट नंबर बढ़ते क्रम में';

  @override
  String get byElementNumberDescending => 'एलीमेंट नंबर घटते क्रम में';

  @override
  String get byUpdateDateAscending => 'अपडेट डेट बढ़ते क्रम में';

  @override
  String get byUpdateDateDescending => 'अपडेट डेट घटते क्रम में';

  @override
  String get byCreateDateAscending => 'क्रिएट डेट बढ़ते क्रम में';

  @override
  String get byCreateDateDescending => 'क्रिएट डेट घटते क्रम में';

  @override
  String get translationNotFound => 'अनुवाद नहीं मिला';

  @override
  String get translationTitle => 'अनुवाद:';

  @override
  String get footNoteTitle => 'फुट नोट:';

  @override
  String get wordByWordTranslation => 'शब्द दर शब्द अनुवाद:';

  @override
  String get tafsirButton => 'तफ़सीर';

  @override
  String get shareButton => 'शेयर';

  @override
  String get addNoteButton => 'नोट जोड़ें';

  @override
  String get pinToCollectionButton => 'कलेक्शन में पिन करें';

  @override
  String get shareAsText => 'टेक्स्ट के रूप में शेयर करें';

  @override
  String get copiedWithTafsir => 'तफ़सीर के साथ कॉपी किया गया';

  @override
  String get shareAsImage => 'इमेज के रूप में शेयर करें';

  @override
  String get shareWithTafsir => 'तफ़सीर के साथ शेयर करें';

  @override
  String get notFound => 'नहीं मिला';

  @override
  String get noteContentCannotBeEmpty => 'नोट कंटेंट खाली नहीं हो सकता।';

  @override
  String get noteSavedSuccessfully => 'नोट सफलतापूर्वक सेव किया गया!';

  @override
  String get selectCollections => 'कलेक्शन चुनें';

  @override
  String get addNote => 'नोट जोड़ें';

  @override
  String get writeCollectionName => 'कलेक्शन नाम लिखें...';

  @override
  String get noCollectionsYetAddANewOne => 'अभी कोई कलेक्शन नहीं। नया जोड़ें!';

  @override
  String get pleaseWriteYourNoteFirst => 'कृपया पहले अपना नोट लिखें।';

  @override
  String get noCollectionSelected => 'कोई कलेक्शन चुना नहीं गया';

  @override
  String get saveNote => 'नोट सेव करें';

  @override
  String get nextSelectCollections => 'अगला: कलेक्शन चुनें';

  @override
  String get addToPinned => 'पिन में जोड़ें';

  @override
  String get pinnedSavedSuccessfully => 'पिन सफलतापूर्वक सेव किया गया!';

  @override
  String get savePinned => 'पिन सेव करें';

  @override
  String get closeAudioController => 'ऑडियो कंट्रोलर बंद करें';

  @override
  String get previous => 'पिछला';

  @override
  String get rewind => 'रिवाइंड';

  @override
  String get fastForward => 'फास्ट फॉरवर्ड';

  @override
  String get playNextAyah => 'अगली आयत चलाएं';

  @override
  String get repeat => 'दोहराएं';

  @override
  String get playAsPlaylist => 'प्लेलिस्ट के रूप में चलाएं';

  @override
  String style(String style) {
    return 'स्टाइल: $style';
  }

  @override
  String get stopAndClose => 'रोकें और बंद करें';

  @override
  String get play => 'चलाएं';

  @override
  String get pause => 'पॉज';

  @override
  String get selectReciter => 'तिलावत करने वाला चुनें';

  @override
  String source(String source) {
    return 'सोर्स: $source';
  }

  @override
  String get newText => 'नया';

  @override
  String get more => 'और: ';

  @override
  String get cacheNotFound => 'कैश नहीं मिला';

  @override
  String get cacheSize => 'कैश साइज';

  @override
  String error(String error) {
    return 'त्रुटि: $error';
  }

  @override
  String get clean => 'साफ करें';

  @override
  String get lastModified => 'आखिरी बार बदला गया';

  @override
  String get oneYearAgo => '1 साल पहले';

  @override
  String monthsAgo(String number) {
    return '$number महीने पहले';
  }

  @override
  String weeksAgo(String number) {
    return '$number हफ्ते पहले';
  }

  @override
  String daysAgo(String number) {
    return '$number दिन पहले';
  }

  @override
  String hoursAgo(int hour) {
    return '$hour घंटे पहले';
  }

  @override
  String get aboutAlQuran => 'अल कुरान के बारे में';

  @override
  String get appFullName => 'अल कुरान (तफ़सीर, नमाज, किबला, ऑडियो)';

  @override
  String get appDescription =>
      'एक पूरा इस्लामी ऐप एंड्रॉयड, आईओएस, मैकओएस, वेब, लिनक्स और विंडोज के लिए, जिसमें कुरान पढ़ना तफ़सीर और कई अनुवादों (शब्द दर शब्द सहित) के साथ, दुनिया भर में नमाज के समय नोटिफिकेशन के साथ, किबला कंपास, और शब्द दर शब्द ऑडियो तिलावत।';

  @override
  String get dataSourcesNote =>
      'नोट: कुरान टेक्स्ट, तफ़सीर, अनुवाद, और ऑडियो रिसोर्स Quran.com, Everyayah.com, और अन्य वेरीफाइड ओपन सोर्स से लिए गए हैं।';

  @override
  String get adFreePromise =>
      'यह ऐप अल्लाह की रजा के लिए बनाया गया है। इसलिए, यह हमेशा पूरी तरह से ऐड-फ्री रहेगा।';

  @override
  String get coreFeatures => 'मुख्य फीचर्स';

  @override
  String get coreFeaturesDescription =>
      'अल कुरान v3 के मुख्य फंक्शन देखें जो आपके रोज के इस्लामी अमलों के लिए जरूरी टूल है:';

  @override
  String get prayerTimesTitle => 'नमाज के समय और अलर्ट';

  @override
  String get prayerTimesDescription =>
      'दुनिया के किसी भी लोकेशन के लिए सटीक नमाज के समय विभिन्न कैलकुलेशन मेथड्स से। अजान नोटिफिकेशन के साथ रिमाइंडर सेट करें।';

  @override
  String get qiblaDirectionTitle => 'किबला दिशा';

  @override
  String get qiblaDirectionDescription =>
      'किबला दिशा आसानी से पाएं साफ और सटीक कंपास व्यू से।';

  @override
  String get translationTafsirTitle => 'कुरान अनुवाद और तफ़सीर';

  @override
  String get translationTafsirDescription =>
      '69 भाषाओं में 120+ अनुवाद किताबें (शब्द दर शब्द सहित), और 30+ तफ़सीर किताबें।';

  @override
  String get wordByWordAudioTitle => 'शब्द दर शब्द ऑडियो और हाइलाइटिंग';

  @override
  String get wordByWordAudioDescription =>
      'शब्द दर शब्द ऑडियो तिलावत और हाइलाइटिंग के साथ फॉलो करें सीखने के लिए।';

  @override
  String get ayahAudioRecitationTitle => 'आयत ऑडियो तिलावत';

  @override
  String get ayahAudioRecitationDescription =>
      '40+ मशहूर कारी से पूरी आयत तिलावत सुनें।';

  @override
  String get notesCloudBackupTitle => 'नोट्स क्लाउड बैकअप के साथ';

  @override
  String get notesCloudBackupDescription =>
      'पर्सनल नोट्स और रिफ्लेक्शन सेव करें, क्लाउड में सिक्योर बैकअप (फीचर डेवलपमेंट में/जल्द आ रहा है)।';

  @override
  String get crossPlatformSupportTitle => 'क्रॉस-प्लेटफॉर्म सपोर्ट';

  @override
  String get crossPlatformSupportDescription =>
      'एंड्रॉयड, वेब, लिनक्स, और विंडोज पर सपोर्टेड।';

  @override
  String get backgroundAudioPlaybackTitle => 'बैकग्राउंड ऑडियो प्लेबैक';

  @override
  String get backgroundAudioPlaybackDescription =>
      'कुरान तिलावत सुनते रहें भले ऐप बैकग्राउंड में हो।';

  @override
  String get audioDataCachingTitle => 'ऑडियो और डेटा कैशिंग';

  @override
  String get audioDataCachingDescription =>
      'बेहतर प्लेबैक और ऑफलाइन कैपेबिलिटी ऑडियो और कुरान डेटा कैशिंग से।';

  @override
  String get minimalisticInterfaceTitle => 'मिनिमलिस्टिक और क्लीन इंटरफेस';

  @override
  String get minimalisticInterfaceDescription =>
      'आसान नेविगेशन इंटरफेस यूजर एक्सपीरियंस और पढ़ने पर फोकस के साथ।';

  @override
  String get optimizedPerformanceTitle => 'ऑप्टिमाइज्ड परफॉर्मेंस और साइज';

  @override
  String get optimizedPerformanceDescription =>
      'फीचर-रिच ऐप जो लाइटवेट और परफॉर्मेंट है।';

  @override
  String get languageSupport => 'भाषा सपोर्ट';

  @override
  String get languageSupportDescription =>
      'यह ऐप ग्लोबल ऑडियंस के लिए डिजाइन किया गया है इन भाषाओं में सपोर्ट के साथ (और और जोड़े जा रहे हैं):';

  @override
  String get technologyAndResources => 'टेक्नोलॉजी और रिसोर्स';

  @override
  String get technologyAndResourcesDescription =>
      'यह ऐप कटिंग-एज टेक्नोलॉजी और भरोसेमंद रिसोर्स से बना है:';

  @override
  String get flutterFrameworkTitle => 'फ्लटर फ्रेमवर्क';

  @override
  String get flutterFrameworkDescription =>
      'फ्लटर से बना ब्यूटीफुल, नेटिवली कंपाइल्ड, मल्टी-प्लेटफॉर्म एक्सपीरियंस सिंगल कोडबेस से।';

  @override
  String get advancedAudioEngineTitle => 'एडवांस्ड ऑडियो इंजन';

  @override
  String get advancedAudioEngineDescription =>
      'just_audio और just_audio_background फ्लटर पैकेज से पावर्ड रॉबस्ट ऑडियो प्लेबैक और कंट्रोल के लिए।';

  @override
  String get reliableQuranDataTitle => 'भरोसेमंद कुरान डेटा';

  @override
  String get reliableQuranDataDescription =>
      'अल कुरान टेक्स्ट, अनुवाद, तफ़सीर, और ऑडियो वेरीफाइड ओपन APIs और डेटाबेस जैसे Quran.com & Everyayah.com से।';

  @override
  String get prayerTimeEngineTitle => 'नमाज टाइम इंजन';

  @override
  String get prayerTimeEngineDescription =>
      'सटीक नमाज समय के लिए स्थापित कैलकुलेशन मेथड्स इस्तेमाल करता है। नोटिफिकेशन flutter_local_notifications और बैकग्राउंड टास्क से हैंडल।';

  @override
  String get crossPlatformSupport => 'क्रॉस प्लेटफॉर्म सपोर्ट';

  @override
  String get crossPlatformSupportDescription2 =>
      'विभिन्न प्लेटफॉर्म पर सीमलेस एक्सेस का मजा लें:';

  @override
  String get android => 'एंड्रॉयड';

  @override
  String get ios => 'आईओएस';

  @override
  String get macos => 'मैकओएस';

  @override
  String get web => 'वेब';

  @override
  String get linux => 'लिनक्स';

  @override
  String get windows => 'विंडोज';

  @override
  String get ourLifetimePromise => 'हमारा आजीवन वादा';

  @override
  String get lifetimePromiseDescription =>
      'मैं व्यक्तिगत रूप से वादा करता हूँ कि इंशाअल्लाह ज़िंदगी भर इस ऐप की निरंतर देखरेख और सुधार जारी रखूँगा। मेरा उद्देश्य यह सुनिश्चित करना है कि यह ऐप उम्मत के लिए हमेशा एक लाभदायक ज़रिया बना रहे।';

  @override
  String get fajr => 'फज्र';

  @override
  String get sunrise => 'सूर्योदय';

  @override
  String get noon => 'दोपहर';

  @override
  String get dhuhr => 'जुहर';

  @override
  String get asr => 'अस्र';

  @override
  String get sunset => 'सूर्यास्त';

  @override
  String get maghrib => 'मग़रिब';

  @override
  String get isha => 'इशा';

  @override
  String get midnight => 'आधी रात';

  @override
  String get alarm => 'अलार्म';

  @override
  String get notification => 'नोटिफिकेशन';

  @override
  String formattedAddress(
    String subAdministrativeArea,
    String administrativeArea,
    String country,
  ) {
    return '$subAdministrativeArea, $administrativeArea, $country';
  }

  @override
  String get quranScriptTajweed => 'तजवीद';

  @override
  String get quranScriptUthmani => 'उस्मानी';

  @override
  String get quranScriptIndopak => 'इंडोपाक';

  @override
  String get sajdaAyah => 'सजदा आयत';

  @override
  String get required => 'जरूरी';

  @override
  String get optional => 'ऑप्शनल';

  @override
  String get notificationScheduleWarning =>
      'नोट: शेड्यूल्ड नोटिफिकेशन या रिमाइंडर आपके फोन के OS बैकग्राउंड प्रोसेस रेस्ट्रिक्शन से मिस हो सकते हैं। उदाहरण: Vivo का Origin OS, Samsung का One UI, Oppo का ColorOS आदि कभी-कभी शेड्यूल्ड नोटिफिकेशन या रिमाइंडर को किल कर देते हैं। कृपया अपने OS सेटिंग्स चेक करें ऐप को बैकग्राउंड प्रोसेस से रेस्ट्रिक्ट न करने के लिए।';

  @override
  String get scrollWithRecitation => 'तिलावत के साथ स्क्रॉल';

  @override
  String get quickAccess => 'क्विक एक्सेस';

  @override
  String get initiallyScrollAyah => 'शुरुआत में आयत पर स्क्रॉल';

  @override
  String get tajweedGuide => 'तजवीद गाइड';

  @override
  String get scrollWithRecitationDesc =>
      'चालू करने पर, कुरान आयत ऑडियो तिलावत के साथ ऑटोमैटिक स्क्रॉल होगी।';

  @override
  String get configuration => 'कॉन्फिगरेशन';

  @override
  String get restoreFromBackup => 'बैकअप से रिस्टोर';

  @override
  String get history => 'हिस्ट्री';

  @override
  String get search => 'खोजें';

  @override
  String get useAudioStream => 'ऑडियो स्ट्रीम इस्तेमाल करें';

  @override
  String get useAudioStreamDesc =>
      'ऑडियो इंटरनेट से डायरेक्ट स्ट्रीम करें डाउनलोड करने की बजाय।';

  @override
  String get notUseAudioStreamDesc =>
      'ऑफलाइन इस्तेमाल के लिए ऑडियो डाउनलोड करें और डेटा कम खर्च करें।';

  @override
  String get audioSettings => 'ऑडियो सेटिंग्स';

  @override
  String get playbackSpeed => 'प्लेबैक स्पीड';

  @override
  String get playbackSpeedDesc => 'कुरान तिलावत की स्पीड एडजस्ट करें।';

  @override
  String get waitForCurrentDownloadToFinish =>
      'कृपया करंट डाउनलोड खत्म होने का इंतजार करें।';

  @override
  String get areYouSure => 'क्या आप श्योर हैं?';

  @override
  String get checkYourInternetConnection => 'अपना इंटरनेट कनेक्शन चेक करें।';

  @override
  String audioDownloadAlert(int requiredDownload, int totalVersesCount) {
    return '$totalVersesCount आयतों में से $requiredDownload डाउनलोड करने की जरूरत है।';
  }

  @override
  String get download => 'डाउनलोड';

  @override
  String get audioDownload => 'ऑडियो डाउनलोड';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get optimizingQuranScript => 'कुरान स्क्रिप्ट ऑप्टिमाइज कर रहे हैं';

  @override
  String get supportOnGithub => 'गिटहब पर समर्थन करें';

  @override
  String get forbiddenSalatTimes => 'वर्जित नमाज का समय';

  @override
  String get prayerTimes => 'नमाज का समय';

  @override
  String get hanafi => 'हनफी';

  @override
  String get shafie => 'शफी';

  @override
  String get suhurEnd => 'सुहुर समाप्ति';

  @override
  String get iftarStart => 'इफ्तार शुरू';

  @override
  String get tahajjudStart => 'तहज्जुद शुरू';

  @override
  String get tahajjud => 'तहज्जुद';

  @override
  String get dhuha => 'दुहा';

  @override
  String get indopakFont => 'इंडोपाक फ़ॉन्ट';

  @override
  String get uthmaniFont => 'उस्मानी फ़ॉन्ट';

  @override
  String get close => 'बंद करें';

  @override
  String get goToSettings => 'सेटिंग्स में जाएं';

  @override
  String get scriptSettingsUpdated => 'लिपि सेटिंग्स अपडेट की गईं';

  @override
  String get scriptSettingsUpdatedDescription =>
      'हमने अपनी लिपि विकल्पों को सरल बना दिया है और अधिक फ़ॉन्ट जोड़े हैं।';

  @override
  String get enterPageNumber => '1 से 604 के बीच एक पृष्ठ संख्या दर्ज करें';

  @override
  String get deleteMushafData => 'मुसहाफ डेटा हटाएं';

  @override
  String get deleteMushafDataDescription =>
      'क्या आप वाकई सभी मुसहाफ डेटा को हटाना चाहते हैं?';

  @override
  String get invalidPage => 'अमान्य पृष्ठ (1-604)';

  @override
  String get goToPage => 'पृष्ठ पर जाएं';

  @override
  String get resources => 'संसाधन';

  @override
  String get mushaf => 'मुसहाफ';

  @override
  String get circleJojomInQuranScript => 'कुरान लिपि में गोल जज़्म/सुकून';

  @override
  String get copy => 'कॉपी करें';

  @override
  String get share => 'साझा करें';

  @override
  String get warningMessageOnIndopakTajweedEnable =>
      'हमने कुछ फ़ॉन्ट्स पर इंडोपाक तजवीद रंग में कुछ रेंडरिंग समस्याएं पाई हैं। इसलिए, आप स्क्रिप्ट रंग रेंडरिंग में असंगति देख सकते हैं। क्या आप निश्चित हैं कि आप इंडोपाक पर तजवीद लागू करना चाहते हैं?';

  @override
  String get apply => 'लागू करें';

  @override
  String get warning => 'चेतावनी';

  @override
  String get hijri => 'हिजरी';

  @override
  String get gregorian => 'ग्रेगोरियन';

  @override
  String get prayerTimesCalender => 'प्रार्थना के समय का कैलेंडर';

  @override
  String get allowLocation => 'स्थान की अनुमति दें';

  @override
  String get allowLocationDescription =>
      'प्रार्थना का समय स्वचालित रूप से अपडेट करता है।';

  @override
  String get manualLocation => 'मैनुअल स्थान';

  @override
  String get manualLocationDescription =>
      'मैन्युअल रूप से देश और शहर का चयन करें। यदि आप शहर बदलते हैं तो आपको स्थान अपडेट करने की आवश्यकता है।';

  @override
  String get selectLocation => 'स्थान चुनें';

  @override
  String get selectCountry => 'देश चुनें';

  @override
  String get selectCity => 'शहर चुनें';

  @override
  String get sunRising => 'सूर्योदय';

  @override
  String get sunSetting => 'सूर्यास्त';

  @override
  String get sunTopOfTheHead => 'सूरज सिर के ऊपर';

  @override
  String get salatTime => 'प्रार्थना का समय';

  @override
  String get forbiddenSalatTime => 'वर्जित प्रार्थना का समय';

  @override
  String get translationDatabase => 'अनुवाद डेटाबेस';

  @override
  String get translationDatabaseSubtitle =>
      'चयनित अनुवाद पाठ डाउनलोड हो रहा है';

  @override
  String get tafsirCommentary => 'तफ़सीर कमेंट्री';

  @override
  String get tafsirCommentarySubtitle => 'तफ़सीर संसाधन तैयार किए जा रहे हैं';

  @override
  String get wordByWordAnalysis => 'शब्द-दर-शब्द विश्लेषण';

  @override
  String get wordByWordAnalysisSubtitle =>
      'शब्दावली विभाजन स्थापित किया जा रहा है';

  @override
  String get audioRecitationSegments => 'ऑडियो पाठ खंड';

  @override
  String get audioRecitationSegmentsSubtitle =>
      'आयत समय खंड कॉन्फ़िगर किए जा रहे हैं';

  @override
  String get locationQiblaMetadata => 'स्थान और क़िबला मेटाडेटा';

  @override
  String get locationQiblaMetadataSubtitle =>
      'वैश्विक शहर स्थान डेटा डाउनलोड हो रहा है';

  @override
  String get preparingResources => 'संसाधन तैयार किए जा रहे हैं...';

  @override
  String get setupCompletedOpeningQuran =>
      'सेटअप पूरा हुआ! अल-कुरआन खोला जा रहा है...';

  @override
  String get unexpectedErrorSetup =>
      'सेटअप के दौरान एक अप्रत्याशित त्रुटि हुई।';

  @override
  String get heading => 'दिशा';

  @override
  String get alignedWithKaaba => 'काबा के साथ संरेखित';

  @override
  String turnRight(Object degrees) {
    return '$degrees° दाहिने मुड़ें';
  }

  @override
  String turnLeft(Object degrees) {
    return '$degrees° बाएँ मुड़ें';
  }

  @override
  String get streamingAndNetwork => 'स्ट्रीमिंग और नेटवर्क';

  @override
  String get next => 'अगला';

  @override
  String get now => 'अभी';

  @override
  String get current => 'वर्तमान';

  @override
  String get active => 'सक्रिय';

  @override
  String get activeNow => 'अभी सक्रिय';

  @override
  String get hours => 'घंटे';

  @override
  String get minutes => 'मिनट';

  @override
  String get seconds => 'सेकंड';

  @override
  String get fastingAndVoluntaryTimes => 'रोजा और नफ़ल नमाज़ के समय';

  @override
  String get imsak => 'इमसाक';

  @override
  String get ishraqAndDuha => 'इशराक और चाश्त';

  @override
  String get lastThirdOfNight => 'रात का आखिरी तिहाई';

  @override
  String get awqatAlNahy => 'नमाज़ के ममनूअ (निषिद्ध) समय';

  @override
  String get forbiddenSunriseDescription =>
      'सूर्योदय से लेकर सूरज के एक नेज़ा ऊंचा होने तक (~15 मिनट)';

  @override
  String get forbiddenNoonDescription =>
      'सूरज के ठीक सिर पर होने से लेकर ढलने तक (~8 मिनट)';

  @override
  String get forbiddenSunsetDescription =>
      'सूरज के पीला पड़ने से लेकर पूरी तरह डूबने तक (~15 मिनट)';

  @override
  String get forbiddenTimesHadith =>
      'According to authentic Hadith in Sahih Muslim (832), \'Uqbah ibn \'Amir al-Juhani said:\n\n\"There are three times at which the Messenger of Allah (peace and blessings be upon him) forbade us to pray or to bury our dead:\n1. When the sun begins to rise until it is fully risen (~15 mins after sunrise).\n2. When the sun is at its height at midday until it has passed the meridian (~8-10 mins before Dhuhr).\n3. When the sun begins to set until it has completely set (~15 mins before Maghrib).\"';

  @override
  String get readMoreOnIslamQA => 'IslamQA पर पूरा फ़तवा पढ़ें';

  @override
  String get asrJurisprudence => 'असर की फ़िक़्ह (मज़हब)';

  @override
  String get shafieDescription => 'मानक (शাফई, मालिकी, हनबली)';

  @override
  String get hanafiDescription => 'हनफ़ी फ़िक़्ह';

  @override
  String get shafieShadow => 'मानक (छाया 1x)';

  @override
  String get hanafiShadow => 'हनफ़ी (छाया 2x)';

  @override
  String get calculationAndJurisprudence => 'गणना और फ़िक़्ह';

  @override
  String get notificationsAndAudio => 'सूचनाएं और ऑडियो';

  @override
  String get enablePrayerReminders => 'नमाज़ के रिमाइंडर चालू करें';

  @override
  String get enablePrayerRemindersDescription =>
      'आने वाले सभी नमाज़ के समय के लिए सूचनाएं प्राप्त करें।';

  @override
  String get adjustReminderTimingDescription =>
      'नमाज़ के वास्तविक समय से रिमाइंडर समय को (+/- मिनट) समायोजित करें।';

  @override
  String get exactTime => 'सटीक समय';

  @override
  String actualTime(String time) {
    return 'वास्तविक समय: $time';
  }

  @override
  String get jumpToToday => 'आज के दिन पर जाएं';

  @override
  String get dateAndHijri => 'तारीख / हिजरी';

  @override
  String get selectedLocation => 'चुना गया स्थान';

  @override
  String nextPrayerLabel(String prayerName) {
    return 'अगला: $prayerName';
  }

  @override
  String currentPrayerLabel(String prayerName) {
    return 'अभी: $prayerName';
  }

  @override
  String startsAt(String prayerName, String time) {
    return '$prayerName $time पर शुरू होता है';
  }

  @override
  String get continueReading => 'पढ़ना जारी रखें';

  @override
  String get lastRead => 'अंतिम बार पढ़ा गया';

  @override
  String get resume => 'पुनरारंभ';

  @override
  String get startReading => 'पढ़ना शुरू करें';

  @override
  String get verses => 'आयतें';

  @override
  String get ayah => 'आयत';

  @override
  String get edit => 'संपादित करें';

  @override
  String get searchAll => 'सभी';

  @override
  String get searchArabic => 'अरबी';

  @override
  String get searchQuranHint => 'Search Quran, Surah, 2:255, Translation...';

  @override
  String get searchFiltersAndOptions => 'खोज फ़िल्टर और विकल्प';

  @override
  String get exactPhrase => 'सटीक वाक्यांश';

  @override
  String surahsFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString सूरह मिले',
      one: '1 सूरह मिला',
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
      other: '$countString आयतें मिलीं',
      one: '1 आयत मिली',
    );
    return '$_temp0';
  }

  @override
  String noMatchingSurahs(String query) {
    return 'No Surahs matching \"$query\"';
  }

  @override
  String get noResultsFound => 'कोई परिणाम नहीं मिला';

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
  String get noActiveShortcuts => 'कोई सक्रिय शॉर्टकट नहीं मिला';

  @override
  String get customize => 'अनुकूलित करें';

  @override
  String get bismillahPreview => 'बिस्मिल्लाह पूर्वावलोकन';

  @override
  String get tajweedRules => 'तजवीद के नियम';

  @override
  String get makki => 'मक्की';

  @override
  String get madani => 'मदनी';

  @override
  String get exactPhraseMatch => 'सटीक वाक्यांश मिलान';

  @override
  String get matchExactWordsDesc => 'लगातार क्रम में सटीक शब्दों का मिलान करें';

  @override
  String get filterBySurah => 'सूरह द्वारा फ़िल्टर करें';

  @override
  String get all114SurahsEntireQuran => 'सभी 114 सूरह (संपूर्ण कुरान)';

  @override
  String get revelationType => 'अवतरण का प्रकार';

  @override
  String get searchInTranslations => 'अनुवादों में खोजें';

  @override
  String get searchInTafsirs => 'तफ़सीर में खोजें';

  @override
  String activeCount(int selected, int total) {
    return '$selected/$total सक्रिय';
  }

  @override
  String get recentSearches => 'हाल की खोजें';

  @override
  String get clearAll => 'सभी साफ़ करें';

  @override
  String get searchGuideTitle => 'पवित्र कुरान में खोजें';

  @override
  String get searchGuideDescription =>
      'सूरह नाम, आयत संदर्भ (उदा. 2:255), या अनुवाद और तफ़सीर के शब्दों द्वारा खोजें।';

  @override
  String get madani15Line => '15-पंक्ति मदनी';

  @override
  String get totalPagesCount => '604 पृष्ठ';

  @override
  String get wordAudio => 'शब्द ऑडियो';

  @override
  String get offlineReady => 'ऑफ़लाइन तैयार';

  @override
  String get vectorFonts => 'वेक्टर फ़ॉन्ट्स';

  @override
  String get madaniMushafLayout => 'मदनी मुसहाफ लेआउट';

  @override
  String get kfgqpcDescription => 'शाह फहद कुरान प्रिंटिंग कॉम्प्लेक्स (V4)';

  @override
  String get downloadingMushafPackage => 'मुसहाफ पैकेज डाउनलोड हो रहा है...';

  @override
  String get extractingAndInstallingData =>
      'डेटा निकाला और स्थापित किया जा रहा है...';

  @override
  String get settingUpOfflinePages => 'ऑफ़लाइन पृष्ठ तैयार किए जा रहे हैं...';

  @override
  String get fetchingLayoutArchive => 'लेआउट संग्रह प्राप्त किया जा रहा है...';

  @override
  String get keepAppOpenDuringDownload =>
      'कृपया डाउनलोड पूरा होने तक ऐप को खुला रखें।';

  @override
  String get downloadFailed => 'डाउनलोड विफल';

  @override
  String get retryDownload => 'डाउनलोड पुनः प्रयास करें';

  @override
  String get packageSize => 'पैकेज का आकार';

  @override
  String get loadingMushafPage => 'मुसहाफ पृष्ठ लोड हो रहा है...';

  @override
  String get quickPageJump => 'त्वरित पृष्ठ कूद';

  @override
  String get searchSurahHint => 'नाम या संख्या से सूरह खोजें...';

  @override
  String get fullscreen => 'पूर्ण स्क्रीन';

  @override
  String get back => 'पीछे';

  @override
  String get script => 'स्क्रिप्ट';

  @override
  String get muted => 'म्यूट';

  @override
  String get alerts => 'अलर्ट';

  @override
  String get off => 'बंद';

  @override
  String get on => 'चालू';

  @override
  String get homeAndLockWidgets => 'होम और लॉक स्क्रीन विजेट';

  @override
  String get glanceableWidgets => 'त्वरित विजेट';

  @override
  String get glanceableWidgetsDesc =>
      'अपने होम स्क्रीन और लॉक स्क्रीन पर दैनिक आयतें और नमाज़ का समय प्रदर्शित करें।';

  @override
  String get ayahWidgetDisplayMode => 'आयत विजेट डिस्प्ले मोड';

  @override
  String get dailyInspiringAyah => 'दैनिक प्रेरणादायक आयत (चयनित)';

  @override
  String get dailyInspiringAyahDesc =>
      '365+ गहन आयतों के साथ हर रात आधी रात को बदलता है।';

  @override
  String get lastReadAyah => 'अंतिम पढ़ी गई आयत';

  @override
  String get lastReadAyahDesc =>
      '1-टैप में पढ़ना जारी रखने के लिए आपकी अंतिम पढ़ने की स्थिति के साथ सिंक होता है।';

  @override
  String get pinnedCustomVerse => 'पिन की गई आयत';

  @override
  String get randomDailyAyah => 'यादृच्छिक दैनिक आयत';

  @override
  String get randomDailyAyahDesc =>
      'ताज़ा चिंतन के लिए हर दिन एक यादृच्छिक आयत चुनता है।';

  @override
  String get updateAllWidgetsNow => 'सभी विजेट अभी अपडेट करें';

  @override
  String get widgetsUpdatedSuccessfully => 'विजेट सफलतापूर्वक अपडेट किए गए!';

  @override
  String get ayahPinnedToWidgets =>
      'आयत होम और लॉक स्क्रीन विजेट पर पिन की गई!';

  @override
  String get pinToWidgets => 'विजेट पर पिन करें';

  @override
  String get selectPinnedAyah => 'पिन करने के लिए आयत चुनें';

  @override
  String get saveAndApplyToWidget => 'सहेजें और विजेट पर लागू करें';

  @override
  String get howToAddWidgets => 'विजेट कैसे जोड़ें';

  @override
  String get customizeWidgetAyahAndPrayers =>
      'विजेट आयत और नमाज़ को कस्टमाइज़ करें';

  @override
  String get customizeWidgetAyahAndPrayersDesc =>
      'दैनिक चयनित, अंतिम पढ़ी गई, या कस्टम पिन की गई आयतों के बीच चुनें';

  @override
  String get accountAndSync => 'अकाउंट और क्लाउड सिंक';

  @override
  String get signIn => 'साइन इन';

  @override
  String get signUp => 'अकाउंट बनाएं';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get deleteAccount => 'अकाउंट और डेटा हटाएं';

  @override
  String get deleteAccountTitle => 'अकाउंट हटाएं?';

  @override
  String get deleteAccountWarning =>
      'यह आपके खाते और क्लाउड से आपके सभी समन्वयित नोट्स, बुकमार्क और पढ़ने के इतिहास को स्थायी रूप से हटा देगा। यह क्रिया पूर्ववत नहीं की जा सकती।';

  @override
  String get deleteAccountConfirm => 'हाँ, सब कुछ हटाएं';

  @override
  String get syncNow => 'अभी सिंक करें';

  @override
  String get syncing => 'सिंक हो रहा है...';

  @override
  String get syncSuccess => 'डेटा सफलतापूर्वक सिंक हो गया!';

  @override
  String get syncFailed => 'सिंक विफल रहा। कृपया अपना इंटरनेट कनेक्शन जांचें।';

  @override
  String get googleSignIn => 'Google के साथ जारी रखें';

  @override
  String get email => 'ईमेल पता';

  @override
  String get password => 'पासवर्ड';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get forgotPassword => 'पासवर्ड भूल गए?';

  @override
  String get sendResetLink => 'रीसेट लिंक भेजें';

  @override
  String get resetPasswordEmailSent =>
      'पासवर्ड रीसेट लिंक आपके ईमेल पर भेजा गया!';

  @override
  String get continueAsGuest => 'अतिथि के रूप में जारी रखें';

  @override
  String get alreadyHaveAccount => 'क्या पहले से एक खाता मौजूद है? साइन इन';

  @override
  String get dontHaveAccount => 'अकाउंट नहीं है? साइन अप करें';

  @override
  String get privacyPolicyNotice =>
      'जारी रखकर, आप हमारी सेवा की शर्तों और गोपनीयता नीति से सहमत होते हैं।';

  @override
  String get guestUser => 'अतिथि उपयोगकर्ता';

  @override
  String get syncedCloudBackup => 'क्लाउड सिंक्रोनाइज़ेशन';

  @override
  String get syncedCloudBackupDesc =>
      'अपने सभी उपकरणों पर अपने नोट्स, पिन और पढ़ने के इतिहास को सिंक रखें।';

  @override
  String get alHadith => 'अल हदीस';

  @override
  String get hadithCompanion => 'सहयोगी';

  @override
  String get hadithCompanionDesc =>
      'सहीह बुखारी, मुस्लिम और प्रामाणिक हदीस संग्रह।';

  @override
  String get open => 'खोलें';

  @override
  String get install => 'इंस्टॉल';

  @override
  String get companionApps => 'सहयोगी ऐप्स';

  @override
  String get hadithCollectionsBrief => 'बुखारी, मुस्लिम और अन्य';

  @override
  String get explore => 'देखें';

  @override
  String get ourIslamicCompanionApps => 'हमारे इस्लामिक सहयोगी ऐप्स';

  @override
  String get ourIslamicCompanionAppsDesc =>
      'मुस्लिम उम्माह के लिए पूरी तरह से अल्लाह की खातिर (सदका-ए-जारिया) 100% मुफ्त और विज्ञापन-मुक्त अनुभव के साथ विकसित किया गया।';

  @override
  String get reminderRingtone => 'स्मरण ध्वनि';

  @override
  String get chooseRingtone => 'रिंगटोन चुनें';

  @override
  String get chooseRingtoneDescription =>
      'सिस्टम ध्वनियों या डिवाइस ऑडियो से चुनें';

  @override
  String get defaultSound => 'ऐप डिफ़ॉल्ट (notification_sound.wav)';

  @override
  String get systemNotification => 'सिस्टम डिफ़ॉल्ट सूचना';

  @override
  String get systemAlarm => 'सिस्टम डिफ़ॉल्ट अलार्म';

  @override
  String get systemRingtone => 'सिस्टम फ़ोन रिंगटोन';

  @override
  String get previewSound => 'ध्वनि पूर्वावलोकन';

  @override
  String get stopPreview => 'पूर्वावलोकन रोकें';

  @override
  String get testNotification => 'परीक्षण सूचना भेजें';

  @override
  String get testNotificationSent =>
      'परीक्षण सूचना भेजी गई! अपनी सूचनाएं जांचें।';

  @override
  String get quickPresets => 'त्वरित प्रीसेट';

  @override
  String get reminderModeOff => 'बंद';

  @override
  String get reminderModeNotification => 'अधिसूचना';

  @override
  String get reminderModeAlarm => 'अलार्म';

  @override
  String get testAlarm => 'अलार्म परीक्षण';

  @override
  String get testAlarmSent => 'फुल-स्क्रीन अलार्म टेस्ट भेजा गया';

  @override
  String get stopAlarm => 'अलार्म बंद करें';

  @override
  String get snooze => 'स्नूज़';

  @override
  String get snoozed10Min => '10 मिनट के लिए स्नूज़ किया गया';

  @override
  String get fullScreenAlarmPermission => 'फुल-स्क्रीन अलार्म अनुमति';

  @override
  String get fullScreenAlarmPermissionDesc =>
      'फ़ोन लॉक होने पर अलार्म को स्क्रीन जगाने की अनुमति दें';

  @override
  String get grantPermission => 'अनुमति दें';

  @override
  String get adhanSound => 'अज़ान';

  @override
  String get batteryOptimizationTitle => 'बैटरी ऑप्टিमाइज़ेशन छूट';

  @override
  String get batteryOptimizationDesc =>
      'समय पर नमाज़ अलार्म सुनिश्चित करने के लिए ऐप को बैकग्राउंड में चलने दें';

  @override
  String get prayerGuidanceSetupTitle => 'नमाज़ अनुस्मारक गाइड और सेटअप';

  @override
  String get prayerGuidanceSetupDesc =>
      'अलार्म, अज़ान ध्वनि और अनुमतियाँ कॉन्फ़िगर करें';

  @override
  String get neverMissAPrayer => 'कोई भी नमाज़ न छोड़ें';

  @override
  String get prayerGuidanceHeaderDesc =>
      'अज़ान के साथ फुल-स्क्रीन अलार्म या सौम्य सूचनाओं में से चुनें';

  @override
  String get howRemindersWork => 'अनुस्मारक कैसे काम करते हैं';

  @override
  String get fullScreenAlarmModeTitle => 'फुल-स्क्रीन अलार्म';

  @override
  String get fullScreenAlarmModeDesc =>
      'अज़ान, सुलेख और स्टॉप/स्नूज़ के साथ स्क्रीन को जगाता है। फ़ज्र के लिए उत्तम।';

  @override
  String get gentleNotificationModeTitle => 'सौम्य सूचना';

  @override
  String get gentleNotificationModeDesc =>
      'ध्वनि के साथ सामान्य सूचना बैनर। काम के घंटों के लिए उत्तम।';

  @override
  String get presetBalanced => 'संतुलित';

  @override
  String get presetBalancedSubtitle => 'फ़ज्र अलार्म ⏰ + अन्य सूचना 🔔';

  @override
  String get presetAllAlarms => 'सभी अलार्म';

  @override
  String get presetAllAlarmsSubtitle => 'सभी नमाज़ों के लिए फुल-स्क्रीन अलार्म';

  @override
  String get presetAllNotifications => 'सभी सूचनाएं';

  @override
  String get presetAllNotificationsSubtitle => 'केवल सामान्य सूचनाएं';

  @override
  String get saveAndReturn => 'सहेजें और वापस जाएं';

  @override
  String get saveAndGetStarted => 'सहेजें और शुरू करें';

  @override
  String get granted => 'अनुमति दी गई';

  @override
  String get requiredPermissions => 'आवश्यक अनुमतियाँ';

  @override
  String get skip => 'छोड़ें';

  @override
  String get skipForNow => 'अभी के लिए छोड़ें';

  @override
  String get exactAlarmPermission => 'सटीक अलार्म';

  @override
  String get exactAlarmPermissionDesc =>
      'नमाज़ के समय पर सटीक सूचनाएं चालू करता है';

  @override
  String get appDefaultTone => 'ऐप डिफ़ॉल्ट टोन';

  @override
  String get systemAlarmTone => 'सिस्टम अलार्म टोन';

  @override
  String get customCoordinatesOrAddress => 'कस्टम निर्देशांक / पता';

  @override
  String get customCoordinatesOrAddressDesc =>
      'पता खोजें या अक्षांश और देशांतर दर्ज करें';

  @override
  String get addressOrTownHint => 'पता या शहर का नाम';

  @override
  String get latitudeRangeLabel => 'अक्षांश (-90..90)';

  @override
  String get longitudeRangeLabel => 'देशांतर (-180..180)';

  @override
  String get optionalCityLabelHint => 'वैकल्पिक शहर / नाम';

  @override
  String get invalidLatitudeError => 'अक्षांश -90 से 90 के बीच होना चाहिए';

  @override
  String get invalidLongitudeError => 'देशांतर -180 से 180 के बीच होना चाहिए';

  @override
  String get lowCompassAccuracyCalibration =>
      'कंपास की सटीकता कम है — कैलिब्रेट करने के लिए फ़ोन को 8 के आकार में घुमाएं';

  @override
  String get distanceLabel => 'दूरी';
}
