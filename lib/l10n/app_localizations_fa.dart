// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String tafsirAppBarTitle(
    String nameSimple,
    String nameArabic,
    String ayahKey,
  ) {
    return '$nameSimple ($nameArabic) - $ayahKey';
  }

  @override
  String tafsirNotAvailable(String ayahKey) {
    return 'تفسیر برای $ayahKey موجود نیست';
  }

  @override
  String tafsirFoundAt(String anotherAyahLinkKey) {
    return 'تفسیر در: $anotherAyahLinkKey یافت می‌شود';
  }

  @override
  String tafsirJumpTo(String anotherAyahLinkKey) {
    return 'پرش به $anotherAyahLinkKey';
  }

  @override
  String get hizb => 'حزب';

  @override
  String get juz => 'جزء';

  @override
  String get page => 'صفحه';

  @override
  String get ruku => 'رکوع';

  @override
  String get languageSettings => 'تنظیمات زبان';

  @override
  String surahAyah(String surahName, String ayahKey) {
    return '$surahName $ayahKey';
  }

  @override
  String ayahsCount(String count) {
    return '$count آیه';
  }

  @override
  String get saveAndDownload => 'ذخیره و دانلود';

  @override
  String get appSetup => 'App Setup';

  @override
  String get appLanguage => 'زبان برنامه';

  @override
  String get selectAppLanguage => 'انتخاب زبان برنامه...';

  @override
  String get pleaseSelectOne => 'لطفاً یکی را انتخاب کنید';

  @override
  String get quranTranslationLanguage => 'زبان ترجمه قرآن';

  @override
  String get selectTranslationLanguage => 'انتخاب زبان ترجمه...';

  @override
  String get quranTranslationBook => 'کتاب ترجمه قرآن';

  @override
  String get selectTranslationBook => 'انتخاب کتاب ترجمه...';

  @override
  String get quranTafsirLanguage => 'زبان تفسیر قرآن';

  @override
  String get selectTafsirLanguage => 'انتخاب زبان تفسیر...';

  @override
  String get quranTafsirBook => 'کتاب تفسیر قرآن';

  @override
  String get selectTafsirBook => 'انتخاب کتاب تفسیر...';

  @override
  String get quranScriptAndStyle => 'خط و سبک قرآن';

  @override
  String get justAMoment => 'یک لحظه صبر کنید...';

  @override
  String processProgress(String processName, String percentage) {
    return '$processName $percentage';
  }

  @override
  String get success => 'موفقیت';

  @override
  String get retry => 'تلاش مجدد';

  @override
  String get unableToDownloadResources =>
      'ناتوان در دانلود منابع...\nچیزی اشتباه رخ داد';

  @override
  String get downloadingSegmentedQuranRecitation =>
      'در حال بارگیری تلاوت کلمه به کلمه قرآن';

  @override
  String get processingSegmentedQuranRecitation =>
      'در حال پردازش تلاوت کلمه به کلمه قرآن';

  @override
  String get footnote => 'پانویس';

  @override
  String get tafsir => 'تفسیر';

  @override
  String get wordByWord => 'کلمه به کلمه';

  @override
  String get pleaseSelectRequiredOption =>
      'لطفاً گزینه مورد نیاز را انتخاب کنید';

  @override
  String get rememberHomeTab => 'به خاطر سپردن تب اصلی';

  @override
  String get rememberHomeTabSubtitle =>
      'برنامه آخرین تب باز شده در صفحه اصلی را به خاطر می‌سپارد.';

  @override
  String get wakeLock => 'روشن نگه داشتن صفحه';

  @override
  String get wakeLockSubtitle =>
      'جلوگیری از خاموش شدن خودکار صفحه هنگام قرائت قرآن.';

  @override
  String get settings => 'تنظیمات';

  @override
  String get appTheme => 'تم برنامه';

  @override
  String get quranStyle => 'سبک قرآن';

  @override
  String get changeTheme => 'تغییر تم';

  @override
  String get verseCount => 'تعداد آیه: ';

  @override
  String get translation => 'ترجمه';

  @override
  String get tafsirNotFound => 'پیدا نشد';

  @override
  String get moreInfo => 'اطلاعات بیشتر';

  @override
  String get playAudio => 'پخش صدا';

  @override
  String get preview => 'پیش‌نمایش';

  @override
  String get loading => 'در حال بارگیری...';

  @override
  String get errorFetchingAddress => 'خطا در دریافت آدرس';

  @override
  String get addressNotAvailable => 'آدرس موجود نیست';

  @override
  String get latitude => 'عرض جغرافیایی: ';

  @override
  String get longitude => 'طول جغرافیایی: ';

  @override
  String get name => 'نام: ';

  @override
  String get location => 'مکان: ';

  @override
  String get parameters => 'پارامترها: ';

  @override
  String get selectCalculationMethod => 'انتخاب روش محاسبه اوقات شرعی';

  @override
  String get shareSelectAyahs => 'اشتراک‌گذاری آیه‌های انتخاب‌شده';

  @override
  String get selectionEmpty => 'هیچ آیه‌ای انتخاب نشده است';

  @override
  String get generatingImagePleaseWait =>
      'در حال تولید تصویر... لطفاً صبر کنید';

  @override
  String get asImage => 'به عنوان تصویر';

  @override
  String get asText => 'به عنوان متن';

  @override
  String get playFromSelectedAyah => 'پخش از آیه انتخاب‌شده';

  @override
  String get toTafsir => 'به تفسیر';

  @override
  String get selectAyah => 'انتخاب آیه';

  @override
  String get toAyah => 'به آیه';

  @override
  String get searchForASurah => 'جستجو برای یک سوره';

  @override
  String get bugReportTitle => 'گزارش باگ';

  @override
  String get audioCached => 'صدا کش شده';

  @override
  String get others => 'دیگران';

  @override
  String get quranTranslationAyahOneMustEnabled =>
      'قرآن|ترجمه|آیه، یکی باید فعال باشد';

  @override
  String get quranFontSize => 'اندازه فونت قرآن';

  @override
  String get quranLineHeight => 'ارتفاع خط قرآن';

  @override
  String get translationAndTafsirFontSize => 'اندازه فونت ترجمه و تفسیر';

  @override
  String get quranAyah => 'آیه قرآن';

  @override
  String get topToolbar => 'نوار ابزار بالا';

  @override
  String get keepOpenWordByWord => 'باز نگه داشتن کلمه به کلمه';

  @override
  String get wordByWordHighlight => 'برجسته کردن کلمه به کلمه';

  @override
  String get quranScriptSettings => 'تنظیمات خط قرآن';

  @override
  String surahName(String nameSimple) {
    return '$nameSimple';
  }

  @override
  String get pageNumber => 'شماره صفحه: ';

  @override
  String get quranResources => 'منابع قرآن';

  @override
  String alreadySelected(String name) {
    return 'زبان \'$name\' قبلاً انتخاب شده است.';
  }

  @override
  String get unableToGetCompassData => 'ناتوان در دریافت داده‌های قطب‌نما';

  @override
  String get deviceDoesNotHaveSensors => 'دستگاه سنسور ندارد!';

  @override
  String get north => 'شمال';

  @override
  String get east => 'شرق';

  @override
  String get south => 'جنوب';

  @override
  String get west => 'غرب';

  @override
  String get address => 'آدرس: ';

  @override
  String get change => 'تغییر';

  @override
  String get calculationMethod => 'روش محاسبه: ';

  @override
  String get downloadPrayerTime => 'دانلود زمان نماز';

  @override
  String get calculationMethodsListEmpty => 'لیست روش‌های محاسبه خالی است.';

  @override
  String get noCalculationMethodWithLocationData =>
      'هیچ روش محاسبه‌ای با داده‌های مکان پیدا نشد.';

  @override
  String get prayerSettings => 'تنظیمات نماز';

  @override
  String get reminderSettings => 'تنظیمات یادآوری';

  @override
  String get adjustReminderTime => 'تنظیم زمان یادآوری';

  @override
  String get enforceAlarmSound => 'اجبار صدای زنگ';

  @override
  String get enforceAlarmSoundDescription =>
      'اگر فعال باشد، این ویژگی زنگ را با صدای تنظیم‌شده اینجا پخش می‌کند، حتی اگر صدای گوشی کم باشد. این اطمینان می‌دهد که زنگ را به دلیل صدای کم گوشی از دست ندهید.';

  @override
  String get volume => 'صدا';

  @override
  String get atPrayerTime => 'در زمان نماز';

  @override
  String minBefore(int minutes) {
    return '$minutes دقیقه قبل';
  }

  @override
  String minAfter(int minutes) {
    return '$minutes دقیقه بعد';
  }

  @override
  String prayerTimeIsAt(String prayerName, String prayerTime) {
    return '$prayerName در $prayerTime است';
  }

  @override
  String itsTimeOf(String prayerName) {
    return 'زمان $prayerName است';
  }

  @override
  String get stopTheAdhan => 'توقف اذان';

  @override
  String dateFoundEmpty(String date) {
    return '$date خالی یافت شد';
  }

  @override
  String get today => 'امروز';

  @override
  String get left => 'باقیمانده';

  @override
  String reminderAdded(String prayerName) {
    return 'یادآوری برای $prayerName اضافه شد';
  }

  @override
  String get allowNotificationPermission =>
      'لطفاً مجوز اعلان را اجازه دهید تا از این ویژگی استفاده کنید';

  @override
  String reminderRemoved(String prayerName) {
    return 'یادآوری برای $prayerName حذف شد';
  }

  @override
  String get getPrayerTimesAndQibla => 'دریافت زمان‌های نماز و قبله';

  @override
  String get getPrayerTimesAndQiblaDescription =>
      'محاسبه زمان‌های نماز و قبله برای هر مکان داده‌شده.';

  @override
  String get getFromGPS => 'دریافت از GPS';

  @override
  String get or => 'یا';

  @override
  String get selectYourCity => 'انتخاب شهر شما';

  @override
  String get noteAboutGPS =>
      'توجه: اگر نمی‌خواهید از GPS استفاده کنید یا احساس امنیت نمی‌کنید، می‌توانید شهر خود را انتخاب کنید.';

  @override
  String get downloadingLocationResources => 'دانلود منابع مکان...';

  @override
  String get somethingWentWrong => 'چیزی اشتباه رخ داد';

  @override
  String get selectYourCountry => 'انتخاب کشور شما';

  @override
  String get searchForACountry => 'جستجو برای یک کشور';

  @override
  String get selectYourAdministrator => 'منطقه اداری خود را انتخاب کنید';

  @override
  String get searchForAnAdministrator => 'جستجوی منطقه اداری';

  @override
  String get searchForACity => 'جستجو برای یک شهر';

  @override
  String get pleaseEnableLocationService => 'لطفاً سرویس مکان را فعال کنید';

  @override
  String get donateUs => 'کمک مالی به ما';

  @override
  String get underDevelopment => 'در حال توسعه';

  @override
  String get versionLoading => 'در حال بارگیری...';

  @override
  String get alQuran => 'القرآن';

  @override
  String get mainMenu => 'منوی اصلی';

  @override
  String get notes => 'یادداشت‌ها';

  @override
  String get pinned => 'سنجاق‌شده';

  @override
  String get jumpToAyah => 'پرش به آیه';

  @override
  String get shareMultipleAyah => 'اشتراک‌گذاری چندین آیه';

  @override
  String get shareThisApp => 'اشتراک‌گذاری این برنامه';

  @override
  String get giveRating => 'دادن امتیاز';

  @override
  String get bugReport => 'گزارش باگ';

  @override
  String get privacyPolicy => 'سیاست حفظ حریم خصوصی';

  @override
  String get aboutTheApp => 'درباره برنامه';

  @override
  String get resetTheApp => 'بازنشانی برنامه';

  @override
  String get resetAppWarningTitle => 'بازنشانی داده‌های برنامه';

  @override
  String get resetAppWarningMessage =>
      'آیا مطمئن هستید که می‌خواهید برنامه را بازنشانی کنید؟ تمام داده‌های شما از دست خواهد رفت و باید برنامه را از ابتدا تنظیم کنید.';

  @override
  String get cancel => 'لغو';

  @override
  String get reset => 'بازنشانی';

  @override
  String get shareAppSubject => 'این برنامه القرآن را بررسی کنید!';

  @override
  String shareAppBody(String appLink) {
    return 'السلام علیکم! این برنامه القرآن را برای خواندن و تأمل روزانه بررسی کنید. کمک می‌کند با کلمات الله ارتباط برقرار کنید. اینجا دانلود کنید: $appLink';
  }

  @override
  String get openDrawerTooltip => 'باز کردن کشو';

  @override
  String get quran => 'قرآن';

  @override
  String get prayer => 'نماز';

  @override
  String get qibla => 'قبله';

  @override
  String get audio => 'صدا';

  @override
  String get surah => 'سوره';

  @override
  String get pages => 'صفحات';

  @override
  String get note => 'یادداشت:';

  @override
  String get linkedAyahs => 'آیه‌های مرتبط:';

  @override
  String get emptyNoteCollection =>
      'این مجموعه یادداشت خالی است.\nچند یادداشت اضافه کنید تا اینجا ببینید.';

  @override
  String get emptyPinnedCollection =>
      'هنوز هیچ آیه‌ای به این مجموعه سنجاق نشده است.\nآیه‌ها را سنجاق کنید تا اینجا ببینید.';

  @override
  String get noContentAvailable => 'محتوایی موجود نیست.';

  @override
  String failedToLoadCollections(String error) {
    return 'بارگیری مجموعه‌ها شکست خورد: $error';
  }

  @override
  String searchByCollectionName(String collectionType) {
    return 'جستجو بر اساس نام $collectionType...';
  }

  @override
  String get sortBy => 'مرتب‌سازی بر اساس';

  @override
  String noCollectionAddedYet(String collectionType) {
    return 'هنوز هیچ $collectionType اضافه نشده است';
  }

  @override
  String pinnedItemsCount(int count) {
    return '$count مورد سنجاق‌شده';
  }

  @override
  String notesCount(int count) {
    return '$count یادداشت';
  }

  @override
  String get emptyNameNotAllowed => 'نام خالی مجاز نیست';

  @override
  String updatedTo(String collectionName) {
    return 'به‌روزرسانی به $collectionName';
  }

  @override
  String get changeName => 'تغییر نام';

  @override
  String get changeColor => 'تغییر رنگ';

  @override
  String get colorUpdated => 'رنگ به‌روزرسانی شد';

  @override
  String collectionDeleted(String collectionName) {
    return '$collectionName حذف شد';
  }

  @override
  String get delete => 'حذف';

  @override
  String get save => 'ذخیره';

  @override
  String get collectionNameCannotBeEmpty => 'نام مجموعه نمی‌تواند خالی باشد.';

  @override
  String get addedNewCollection => 'مجموعه جدید اضافه شد';

  @override
  String ayahCount(int count) {
    return '$count آیه';
  }

  @override
  String get byNameAtoZ => 'نام الف تا ی';

  @override
  String get byNameZtoA => 'نام ی تا الف';

  @override
  String get byElementNumberAscending => 'شماره عنصر صعودی';

  @override
  String get byElementNumberDescending => 'شماره عنصر نزولی';

  @override
  String get byUpdateDateAscending => 'تاریخ به‌روزرسانی صعودی';

  @override
  String get byUpdateDateDescending => 'تاریخ به‌روزرسانی نزولی';

  @override
  String get byCreateDateAscending => 'تاریخ ایجاد صعودی';

  @override
  String get byCreateDateDescending => 'تاریخ ایجاد نزولی';

  @override
  String get translationNotFound => 'ترجمه پیدا نشد';

  @override
  String get translationTitle => 'ترجمه:';

  @override
  String get footNoteTitle => 'پانویس:';

  @override
  String get wordByWordTranslation => 'ترجمه کلمه به کلمه:';

  @override
  String get tafsirButton => 'تفسیر';

  @override
  String get shareButton => 'اشتراک‌گذاری';

  @override
  String get addNoteButton => 'اضافه کردن یادداشت';

  @override
  String get pinToCollectionButton => 'سنجاق به مجموعه';

  @override
  String get shareAsText => 'اشتراک‌گذاری به عنوان متن';

  @override
  String get copiedWithTafsir => 'کپی شده با تفسیر';

  @override
  String get shareAsImage => 'اشتراک‌گذاری به عنوان تصویر';

  @override
  String get shareWithTafsir => 'اشتراک‌گذاری با تفسیر';

  @override
  String get notFound => 'پیدا نشد';

  @override
  String get noteContentCannotBeEmpty => 'محتوای یادداشت نمی‌تواند خالی باشد.';

  @override
  String get noteSavedSuccessfully => 'یادداشت با موفقیت ذخیره شد!';

  @override
  String get selectCollections => 'انتخاب مجموعه‌ها';

  @override
  String get addNote => 'اضافه کردن یادداشت';

  @override
  String get writeCollectionName => 'نوشتن نام مجموعه...';

  @override
  String get noCollectionsYetAddANewOne =>
      'هنوز هیچ مجموعه‌ای نیست. یکی جدید اضافه کنید!';

  @override
  String get pleaseWriteYourNoteFirst => 'لطفاً اول یادداشت خود را بنویسید.';

  @override
  String get noCollectionSelected => 'هیچ مجموعه‌ای انتخاب نشده';

  @override
  String get saveNote => 'ذخیره یادداشت';

  @override
  String get nextSelectCollections => 'بعدی: انتخاب مجموعه‌ها';

  @override
  String get addToPinned => 'اضافه به سنجاق‌شده';

  @override
  String get pinnedSavedSuccessfully => 'سنجاق با موفقیت ذخیره شد!';

  @override
  String get savePinned => 'ذخیره سنجاق';

  @override
  String get closeAudioController => 'بستن کنترلر صدا';

  @override
  String get previous => 'قبلی';

  @override
  String get rewind => 'عقب بردن';

  @override
  String get fastForward => 'جلو بردن';

  @override
  String get playNextAyah => 'پخش آیه بعدی';

  @override
  String get repeat => 'تکرار';

  @override
  String get playAsPlaylist => 'پخش به عنوان لیست پخش';

  @override
  String style(String style) {
    return 'سبک: $style';
  }

  @override
  String get stopAndClose => 'توقف و بستن';

  @override
  String get play => 'پخش';

  @override
  String get pause => 'مکث';

  @override
  String get selectReciter => 'انتخاب قاری';

  @override
  String source(String source) {
    return 'منبع: $source';
  }

  @override
  String get newText => 'جدید';

  @override
  String get more => 'بیشتر: ';

  @override
  String get cacheNotFound => 'کش پیدا نشد';

  @override
  String get cacheSize => 'اندازه کش';

  @override
  String error(String error) {
    return 'خطا: $error';
  }

  @override
  String get clean => 'پاک کردن';

  @override
  String get lastModified => 'آخرین تغییر';

  @override
  String get oneYearAgo => '1 سال پیش';

  @override
  String monthsAgo(String number) {
    return '$number ماه پیش';
  }

  @override
  String weeksAgo(String number) {
    return '$number هفته پیش';
  }

  @override
  String daysAgo(String number) {
    return '$number روز پیش';
  }

  @override
  String hoursAgo(int hour) {
    return '$hour ساعت پیش';
  }

  @override
  String get aboutAlQuran => 'درباره القرآن';

  @override
  String get appFullName => 'القرآن (تفسیر، نماز، قبله، صدا)';

  @override
  String get appDescription =>
      'یک برنامه اسلامی جامع برای اندروید، iOS، مک‌اواس، وب، لینوکس و ویندوز، که خواندن قرآن با تفسیر و ترجمه‌های متعدد (شامل کلمه به کلمه)، زمان‌های نماز جهانی با اعلان‌ها، قطب‌نمای قبله، و قرائت صوتی کلمه به کلمه همگام‌سازی‌شده را ارائه می‌دهد.';

  @override
  String get dataSourcesNote =>
      'توجه: متن‌های قرآن، تفسیر، ترجمه‌ها و منابع صوتی از Quran.com، Everyayah.com و دیگر منابع باز معتبر گرفته شده‌اند.';

  @override
  String get adFreePromise =>
      'این برنامه برای کسب رضایت الله ساخته شده است. بنابراین، کاملاً بدون تبلیغات است و همیشه خواهد بود.';

  @override
  String get coreFeatures => 'ویژگی‌های اصلی';

  @override
  String get coreFeaturesDescription =>
      'ویژگی‌های کلیدی را کاوش کنید که Al Quran v3 را به ابزاری ضروری برای اعمال اسلامی روزانه شما تبدیل می‌کند:';

  @override
  String get prayerTimesTitle => 'زمان‌های نماز و هشدارها';

  @override
  String get prayerTimesDescription =>
      'زمان‌بندی دقیق نماز برای هر مکان جهانی با استفاده از روش‌های محاسبه مختلف. تنظیم یادآوری با اعلان‌های اذان.';

  @override
  String get qiblaDirectionTitle => 'جهت قبله';

  @override
  String get qiblaDirectionDescription =>
      'به راحتی جهت قبله را با نمای قطب‌نمای واضح و دقیق پیدا کنید.';

  @override
  String get translationTafsirTitle => 'ترجمه و تفسیر قرآن';

  @override
  String get translationTafsirDescription =>
      'دسترسی به بیش از 120 کتاب ترجمه (شامل کلمه به کلمه) در 69 زبان، و بیش از 30 کتاب تفسیر.';

  @override
  String get wordByWordAudioTitle => 'صدا و برجسته کردن کلمه به کلمه';

  @override
  String get wordByWordAudioDescription =>
      'با قرائت صوتی کلمه به کلمه همگام‌سازی‌شده و برجسته کردن برای تجربه یادگیری غوطه‌ور دنبال کنید.';

  @override
  String get ayahAudioRecitationTitle => 'قرائت صوتی آیه';

  @override
  String get ayahAudioRecitationDescription =>
      'گوش دادن به قرائت‌های کامل آیه از بیش از 40 قاری مشهور.';

  @override
  String get notesCloudBackupTitle => 'یادداشت‌ها با پشتیبان‌گیری ابری';

  @override
  String get notesCloudBackupDescription =>
      'ذخیره یادداشت‌ها و تأملات شخصی، با پشتیبان‌گیری امن به ابر (ویژگی در حال توسعه/به زودی).';

  @override
  String get crossPlatformSupportTitle => 'پشتیبانی چندپلتفرمی';

  @override
  String get crossPlatformSupportDescription =>
      'پشتیبانی‌شده در اندروید، وب، لینوکس و ویندوز.';

  @override
  String get backgroundAudioPlaybackTitle => 'پخش صدا در پس‌زمینه';

  @override
  String get backgroundAudioPlaybackDescription =>
      'ادامه گوش دادن به قرائت قرآن حتی وقتی برنامه در پس‌زمینه است.';

  @override
  String get audioDataCachingTitle => 'کش صدا و داده';

  @override
  String get audioDataCachingDescription =>
      'پخش بهبودیافته و قابلیت آفلاین با کش قوی صدا و داده‌های قرآن.';

  @override
  String get minimalisticInterfaceTitle => 'رابط مینیمالیستی و تمیز';

  @override
  String get minimalisticInterfaceDescription =>
      'رابط آسان برای ناوبری با تمرکز بر تجربه کاربر و خوانایی.';

  @override
  String get optimizedPerformanceTitle => 'عملکرد و اندازه بهینه‌شده';

  @override
  String get optimizedPerformanceDescription =>
      'یک برنامه غنی از ویژگی که سبک و کارآمد طراحی شده است.';

  @override
  String get languageSupport => 'پشتیبانی زبان';

  @override
  String get languageSupportDescription =>
      'این برنامه برای مخاطبان جهانی با پشتیبانی از زبان‌های زیر طراحی شده است (و بیشتر به طور مداوم اضافه می‌شود):';

  @override
  String get technologyAndResources => 'فناوری و منابع';

  @override
  String get technologyAndResourcesDescription =>
      'این برنامه با استفاده از فناوری‌های پیشرفته و منابع معتبر ساخته شده است:';

  @override
  String get flutterFrameworkTitle => 'چارچوب فلاتر';

  @override
  String get flutterFrameworkDescription =>
      'ساخته‌شده با فلاتر برای تجربه زیبا، کامپایل‌شده محلی، چندپلتفرمی از یک کدبیس واحد.';

  @override
  String get advancedAudioEngineTitle => 'موتور صوتی پیشرفته';

  @override
  String get advancedAudioEngineDescription =>
      'توسط بسته‌های فلاتر just_audio و just_audio_background برای پخش و کنترل صوتی قوی پشتیبانی می‌شود.';

  @override
  String get reliableQuranDataTitle => 'داده‌های قرآن معتبر';

  @override
  String get reliableQuranDataDescription =>
      'متن‌های القرآن، ترجمه‌ها، تفسیرها و صدا از APIهای باز معتبر مانند Quran.com و Everyayah.com گرفته شده‌اند.';

  @override
  String get prayerTimeEngineTitle => 'موتور زمان نماز';

  @override
  String get prayerTimeEngineDescription =>
      'از روش‌های محاسبه established برای زمان‌های دقیق نماز استفاده می‌کند. اعلان‌ها توسط flutter_local_notifications و وظایف پس‌زمینه مدیریت می‌شوند.';

  @override
  String get crossPlatformSupport => 'پشتیبانی چندپلتفرمی';

  @override
  String get crossPlatformSupportDescription2 =>
      'دسترسی یکپارچه در پلتفرم‌های مختلف لذت ببرید:';

  @override
  String get android => 'اندروید';

  @override
  String get ios => 'iOS';

  @override
  String get macos => 'مک‌اواس';

  @override
  String get web => 'وب';

  @override
  String get linux => 'لینوکس';

  @override
  String get windows => 'ویندوز';

  @override
  String get ourLifetimePromise => 'تعهد مادام‌العمر ما';

  @override
  String get lifetimePromiseDescription =>
      'من شخصاً متعهد می‌شوم که به فضل الهی، در طول زندگی خود از این برنامه پشتیبانی و نگهداری مداوم به عمل آورم تا خادم و منبعی ماندگار برای امت اسلامی باشد.';

  @override
  String get fajr => 'فجر';

  @override
  String get sunrise => 'طلوع آفتاب';

  @override
  String get noon => 'ظهر';

  @override
  String get dhuhr => 'ظهر';

  @override
  String get asr => 'عصر';

  @override
  String get sunset => 'غروب';

  @override
  String get maghrib => 'مغرب';

  @override
  String get isha => 'عشا';

  @override
  String get midnight => 'نیمه‌شب';

  @override
  String get alarm => 'زنگ';

  @override
  String get notification => 'اعلان';

  @override
  String formattedAddress(
    String subAdministrativeArea,
    String administrativeArea,
    String country,
  ) {
    return '$subAdministrativeArea، $administrativeArea، $country';
  }

  @override
  String get quranScriptTajweed => 'تجوید';

  @override
  String get quranScriptUthmani => 'عثمانی';

  @override
  String get quranScriptIndopak => 'ایندوپاک';

  @override
  String get sajdaAyah => 'آیه سجده';

  @override
  String get required => 'الزامی';

  @override
  String get optional => 'اختیاری';

  @override
  String get notificationScheduleWarning =>
      'توجه: اعلان یا یادآوری برنامه‌ریزی‌شده ممکن است به دلیل محدودیت‌های فرآیند پس‌زمینه سیستم عامل گوشی شما از دست برود. برای مثال: Origin OS ویوو، One UI سامسونگ، ColorOS اوپو گاهی اوقات اعلان یا یادآوری برنامه‌ریزی‌شده را می‌کشد. لطفاً تنظیمات سیستم عامل خود را بررسی کنید تا برنامه از فرآیند پس‌زمینه محدود نشود.';

  @override
  String get scrollWithRecitation => 'پیمایش با قرائت';

  @override
  String get quickAccess => 'دسترسی سریع';

  @override
  String get initiallyScrollAyah => 'ابتدا پیمایش به آیه';

  @override
  String get tajweedGuide => 'راهنمای تجوید';

  @override
  String get scrollWithRecitationDesc =>
      'وقتی فعال باشد، آیه قرآن به طور خودکار با قرائت صوتی همگام پیمایش می‌شود.';

  @override
  String get configuration => 'پیکربندی';

  @override
  String get restoreFromBackup => 'بازگردانی از پشتیبان';

  @override
  String get history => 'تاریخچه';

  @override
  String get search => 'جستجو';

  @override
  String get useAudioStream => 'استفاده از جریان صدا';

  @override
  String get useAudioStreamDesc =>
      'جریان صدا مستقیماً از اینترنت به جای دانلود.';

  @override
  String get notUseAudioStreamDesc =>
      'دانلود صدا برای استفاده آفلاین و کاهش مصرف داده.';

  @override
  String get audioSettings => 'تنظیمات صدا';

  @override
  String get playbackSpeed => 'سرعت پخش';

  @override
  String get playbackSpeedDesc => 'تنظیم سرعت قرائت قرآن.';

  @override
  String get waitForCurrentDownloadToFinish =>
      'لطفاً منتظر پایان دانلود فعلی باشید.';

  @override
  String get areYouSure => 'آیا مطمئن هستید؟';

  @override
  String get checkYourInternetConnection => 'اتصال اینترنت خود را بررسی کنید.';

  @override
  String audioDownloadAlert(int requiredDownload, int totalVersesCount) {
    return 'نیاز به دانلود $requiredDownload از $totalVersesCount آیه.';
  }

  @override
  String get download => 'دانلود';

  @override
  String get audioDownload => 'دانلود صدا';

  @override
  String get am => 'صبح';

  @override
  String get pm => 'عصر';

  @override
  String get optimizingQuranScript => 'بهینه‌سازی خط قرآن';

  @override
  String get supportOnGithub => 'حمایت در گیت‌هاب';

  @override
  String get forbiddenSalatTimes => 'اوقات مکروه نماز';

  @override
  String get prayerTimes => 'اوقات شرعی';

  @override
  String get hanafi => 'حنفی';

  @override
  String get shafie => 'شافعی';

  @override
  String get suhurEnd => 'پایان سحری';

  @override
  String get iftarStart => 'آغاز افطار';

  @override
  String get tahajjudStart => 'آغاز تهجد';

  @override
  String get tahajjud => 'تهجد';

  @override
  String get dhuha => 'ضحی';

  @override
  String get indopakFont => 'قلم هندپاک';

  @override
  String get uthmaniFont => 'قلم عثمانی';

  @override
  String get close => 'بستن';

  @override
  String get goToSettings => 'رفتن به تنظیمات';

  @override
  String get scriptSettingsUpdated => 'تنظیمات رسم‌الخط به‌روز شد';

  @override
  String get scriptSettingsUpdatedDescription =>
      'ما گزینه‌های رسم‌الخط را ساده‌تر کرده و قلم‌های بیشتری اضافه کرده‌ایم.';

  @override
  String get enterPageNumber => 'شماره صفحه‌ای بین ۱ تا ۶۰۴ وارد کنید';

  @override
  String get deleteMushafData => 'حذف داده‌های مصحف';

  @override
  String get deleteMushafDataDescription =>
      'آیا مطمئن هستید که می‌خواهید تمام داده‌های مصحف را حذف کنید؟';

  @override
  String get invalidPage => 'صفحه نامعتبر (۱-۶۰۴)';

  @override
  String get goToPage => 'رفتن به صفحه';

  @override
  String get resources => 'منابع';

  @override
  String get mushaf => 'مصحف';

  @override
  String get circleJojomInQuranScript => 'دایره جزم/سکون در خط قرآن';

  @override
  String get copy => 'کپی';

  @override
  String get share => 'اشتراک‌گذاری';

  @override
  String get warningMessageOnIndopakTajweedEnable =>
      'ما در رنگ تجوید ایندوپاک در برخی فونت‌ها مشکلات نمایش پیدا کرده‌ایم. بنابراین، ممکن است در نمایش رنگ متن ناهماهنگی‌هایی مشاهده کنید. آیا مطمئن هستید که می‌خواهید تجوید را بر روی ایندوپاک اعمال کنید؟';

  @override
  String get apply => 'اعمال';

  @override
  String get warning => 'هشدار';

  @override
  String get hijri => 'هجری';

  @override
  String get gregorian => 'میلادی';

  @override
  String get prayerTimesCalender => 'تقویم اوقات شرعی';

  @override
  String get allowLocation => 'اجازه مکان';

  @override
  String get allowLocationDescription =>
      'اوقات شرعی را به طور خودکار به روز می کند.';

  @override
  String get manualLocation => 'مکان دستی';

  @override
  String get manualLocationDescription =>
      'کشور و شهر را به صورت دستی انتخاب کنید. در صورت تغییر شهر باید مکان را به روز کنید.';

  @override
  String get selectLocation => 'انتخاب مکان';

  @override
  String get selectCountry => 'انتخاب کشور';

  @override
  String get selectCity => 'انتخاب شهر';

  @override
  String get sunRising => 'طلوع خورشید';

  @override
  String get sunSetting => 'غروب خورشید';

  @override
  String get sunTopOfTheHead => 'خورشید در وسط آسمان';

  @override
  String get salatTime => 'وقت نماز';

  @override
  String get forbiddenSalatTime => 'وقت ممنوعه نماز';

  @override
  String get translationDatabase => 'پایگاه داده ترجمه';

  @override
  String get translationDatabaseSubtitle => 'دانلود متن ترجمه انتخاب شده';

  @override
  String get tafsirCommentary => 'تفسیر قرآن';

  @override
  String get tafsirCommentarySubtitle => 'آماده‌سازی منابع تفسیر';

  @override
  String get wordByWordAnalysis => 'تحلیل کلمه به کلمه';

  @override
  String get wordByWordAnalysisSubtitle => 'تنظیم تفکیک واژگان';

  @override
  String get audioRecitationSegments => 'بخش‌های تلاوت صوتی';

  @override
  String get audioRecitationSegmentsSubtitle => 'پیکربندی زمان‌بندی آيات';

  @override
  String get locationQiblaMetadata => 'متاداده مکان و قبله';

  @override
  String get locationQiblaMetadataSubtitle =>
      'دانلود داده‌های مکان شهرهای جهان';

  @override
  String get preparingResources => 'در حال آماده‌سازی منابع...';

  @override
  String get setupCompletedOpeningQuran =>
      'تنظیمات کامل شد! در حال باز کردن قرآن...';

  @override
  String get unexpectedErrorSetup => 'یک خطای غیرمنتظره در طول تنظیم رخ داد.';

  @override
  String get heading => 'جهت';

  @override
  String get alignedWithKaaba => 'هم‌راستا با کعبه';

  @override
  String turnRight(Object degrees) {
    return '$degrees° به راست بچرخید';
  }

  @override
  String turnLeft(Object degrees) {
    return '$degrees° به چپ بچرخید';
  }

  @override
  String get streamingAndNetwork => 'پخش جریانی و شبکه';

  @override
  String get next => 'بعدی';

  @override
  String get now => 'اکنون';

  @override
  String get current => 'فعلی';

  @override
  String get active => 'فعال';

  @override
  String get activeNow => 'اکنون فعال';

  @override
  String get hours => 'ساعت';

  @override
  String get minutes => 'دقیقه';

  @override
  String get seconds => 'ثانیه';

  @override
  String get fastingAndVoluntaryTimes => 'اوقات روزه و نوافل';

  @override
  String get imsak => 'امساک';

  @override
  String get ishraqAndDuha => 'اشراق و ضحی';

  @override
  String get lastThirdOfNight => 'یک‌سوم آخر شب';

  @override
  String get awqatAlNahy => 'اوقات نهی از نماز';

  @override
  String get forbiddenSunriseDescription =>
      'از طلوع خورشید تا بالا آمدن به اندازه یک نیزه (~۱۵ دقیقه)';

  @override
  String get forbiddenNoonDescription =>
      'هنگامی که خورشید در بالاترین نقطه آسمان است تا اذان ظهر (~۸ دقیقه)';

  @override
  String get forbiddenSunsetDescription =>
      'از زرد شدن خورشید تا غروب کامل (~۱۵ دقیقه)';

  @override
  String get forbiddenTimesHadith =>
      'According to authentic Hadith in Sahih Muslim (832), \'Uqbah ibn \'Amir al-Juhani said:\n\n\"There are three times at which the Messenger of Allah (peace and blessings be upon him) forbade us to pray or to bury our dead:\n1. When the sun begins to rise until it is fully risen (~15 mins after sunrise).\n2. When the sun is at its height at midday until it has passed the meridian (~8-10 mins before Dhuhr).\n3. When the sun begins to set until it has completely set (~15 mins before Maghrib).\"';

  @override
  String get readMoreOnIslamQA => 'مشاهده کامل فتوا در IslamQA';

  @override
  String get asrJurisprudence => 'مذهب محاسبه عصر';

  @override
  String get shafieDescription => 'جمهور (شافعی، مالکی، حنبلی)';

  @override
  String get hanafiDescription => 'مذهب حنفی';

  @override
  String get shafieShadow => 'استاندارد (سایه ۱ برابر)';

  @override
  String get hanafiShadow => 'حنفی (سایه ۲ برابر)';

  @override
  String get calculationAndJurisprudence => 'محاسبه و فقه';

  @override
  String get notificationsAndAudio => 'اعلان‌ها و صدا';

  @override
  String get enablePrayerReminders => 'فعال‌سازی یادآور نماز';

  @override
  String get enablePrayerRemindersDescription =>
      'دریافت اعلان‌ها برای تمامی اوقات نماز پیش‌رو.';

  @override
  String get adjustReminderTimingDescription =>
      'تنظیم زمان یادآور نسبت به زمان واقعی نماز (+/- دقیقه).';

  @override
  String get exactTime => 'زمان دقیق';

  @override
  String actualTime(String time) {
    return 'زمان واقعی: $time';
  }

  @override
  String get jumpToToday => 'رفتن به امروز';

  @override
  String get dateAndHijri => 'تاریخ / هجری';

  @override
  String get selectedLocation => 'موقعیت انتخاب‌شده';

  @override
  String nextPrayerLabel(String prayerName) {
    return 'بعدی: $prayerName';
  }

  @override
  String currentPrayerLabel(String prayerName) {
    return 'اکنون: $prayerName';
  }

  @override
  String startsAt(String prayerName, String time) {
    return '$prayerName در $time شروع می‌شود';
  }

  @override
  String get continueReading => 'ادامه خواندن';

  @override
  String get lastRead => 'آخرین خوانده شده';

  @override
  String get resume => 'از سرگیری';

  @override
  String get startReading => 'شروع خواندن';

  @override
  String get verses => 'آیات';

  @override
  String get ayah => 'آیه';

  @override
  String get edit => 'ویرایش';

  @override
  String get searchAll => 'همه';

  @override
  String get searchArabic => 'عربی';

  @override
  String get searchQuranHint => 'Search Quran, Surah, 2:255, Translation...';

  @override
  String get searchFiltersAndOptions => 'فیلترها و گزینه‌های جستجو';

  @override
  String get exactPhrase => 'عبارت دقیق';

  @override
  String surahsFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString سوره یافت شد',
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
      other: '$countString آیه یافت شد',
    );
    return '$_temp0';
  }

  @override
  String noMatchingSurahs(String query) {
    return 'No Surahs matching \"$query\"';
  }

  @override
  String get noResultsFound => 'نتیجه‌ای یافت نشد';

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
  String get noActiveShortcuts => 'میانبر فعالی یافت نشد';

  @override
  String get customize => 'شخصی‌سازی';

  @override
  String get bismillahPreview => 'پیش‌نمایش بسم الله';

  @override
  String get tajweedRules => 'قواعد تجوید';

  @override
  String get makki => 'مکی';

  @override
  String get madani => 'مدنی';

  @override
  String get exactPhraseMatch => 'تطبیق دقیق عبارت';

  @override
  String get matchExactWordsDesc => 'تطبیق کلمات دقیق در یک دنباله پیوسته';

  @override
  String get filterBySurah => 'فیلتر بر اساس سوره';

  @override
  String get all114SurahsEntireQuran => 'همه ۱۱۴ سوره (کل قرآن)';

  @override
  String get revelationType => 'نوع نزول';

  @override
  String get searchInTranslations => 'جستجو در ترجمه‌ها';

  @override
  String get searchInTafsirs => 'جستجو در تفاسیر';

  @override
  String activeCount(int selected, int total) {
    return '$selected/$total فعال';
  }

  @override
  String get recentSearches => 'جستجوهای اخیر';

  @override
  String get clearAll => 'پاک کردن همه';

  @override
  String get searchGuideTitle => 'جستجو در قرآن کریم';

  @override
  String get searchGuideDescription =>
      'بر اساس نام سوره، شماره آیه (مانند 2:255) یا کلمات در ترجمه‌ها و تفاسیر جستجو کنید.';

  @override
  String get madani15Line => '۱۵ خطی مدنی';

  @override
  String get totalPagesCount => '۶۰۴ صفحه';

  @override
  String get wordAudio => 'صوت کلمات';

  @override
  String get offlineReady => 'آماده به صورت آفلاین';

  @override
  String get vectorFonts => 'فونت‌های برداری';

  @override
  String get madaniMushafLayout => 'طرح مصحف مدنی';

  @override
  String get kfgqpcDescription => 'مجتمع چاپ قرآن ملک فهد (V4)';

  @override
  String get downloadingMushafPackage => 'در حال دانلود بسته مصحف...';

  @override
  String get extractingAndInstallingData => 'در حال استخراج و نصب داده‌ها...';

  @override
  String get settingUpOfflinePages => 'در حال آماده‌سازی صفحات آفلاین...';

  @override
  String get fetchingLayoutArchive => 'در حال دریافت آرشیو طرح...';

  @override
  String get keepAppOpenDuringDownload =>
      'لطفاً تا پایان دانلود، برنامه را باز نگه دارید.';

  @override
  String get downloadFailed => 'دانلود ناموفق بود';

  @override
  String get retryDownload => 'تلاش مجدد برای دانلود';

  @override
  String get packageSize => 'حجم بسته';

  @override
  String get loadingMushafPage => 'در حال بارگذاری صفحه مصحف...';

  @override
  String get quickPageJump => 'پرش سریع به صفحه';

  @override
  String get searchSurahHint => 'جستجوی سوره با نام یا شماره...';

  @override
  String get fullscreen => 'تمام صفحه';

  @override
  String get back => 'بازگشت';

  @override
  String get script => 'رسم الخط';

  @override
  String get muted => 'بی‌صدا';

  @override
  String get alerts => 'هشدارها';

  @override
  String get off => 'خاموش';

  @override
  String get on => 'روشن';

  @override
  String get homeAndLockWidgets => 'ویجت‌های صفحه اصلی و قفل';

  @override
  String get glanceableWidgets => 'ویجت‌های در یک نگاه';

  @override
  String get glanceableWidgetsDesc =>
      'آیات روزانه و اوقات نماز را روی صفحه اصلی و قفل خود نمایش دهید.';

  @override
  String get ayahWidgetDisplayMode => 'حالت نمایش ویجت آیه';

  @override
  String get dailyInspiringAyah => 'آیه الهام‌بخش روزانه (منتخب)';

  @override
  String get dailyInspiringAyahDesc =>
      'هر روز نیمه‌شب با بیش از ۳۶۵ آیه عمیق و برگزیده تغییر می‌کند.';

  @override
  String get lastReadAyah => 'آخرین آیه خوانده شده';

  @override
  String get lastReadAyahDesc =>
      'با آخرین موقعیت خواندن شما برای ادامه آسان همگام می‌شود.';

  @override
  String get pinnedCustomVerse => 'آیه سفارشی سنجاق‌شده';

  @override
  String get randomDailyAyah => 'آیه تصادفی روزانه';

  @override
  String get randomDailyAyahDesc =>
      'هر روز آیه‌ای تصادفی را برای تأمل تازه انتخاب می‌کند.';

  @override
  String get updateAllWidgetsNow => 'به‌روزرسانی همه ویجت‌ها';

  @override
  String get widgetsUpdatedSuccessfully =>
      'ویجت‌ها با موفقیت به‌روزرسانی شدند!';

  @override
  String get ayahPinnedToWidgets => 'آیه در ویجت‌های صفحه اصلی و قفل سنجاق شد!';

  @override
  String get pinToWidgets => 'سنجاق به ویجت‌ها';

  @override
  String get selectPinnedAyah => 'انتخاب آیه برای سنجاق';

  @override
  String get saveAndApplyToWidget => 'ذخیره و اعمال روی ویجت';

  @override
  String get howToAddWidgets => 'نحوه افزودن ویجت‌ها';

  @override
  String get customizeWidgetAyahAndPrayers => 'سفارشی‌سازی آیه و نمازهای ویجت';

  @override
  String get customizeWidgetAyahAndPrayersDesc =>
      'بین آیات منتخب روزانه، آخرین خوانده شده یا آیات سنجاق‌شده سفارشی انتخاب کنید';

  @override
  String get accountAndSync => 'حساب کاربری و همگام‌سازی ابری';

  @override
  String get signIn => 'ورود';

  @override
  String get signUp => 'ایجاد حساب';

  @override
  String get signOut => 'خروج';

  @override
  String get deleteAccount => 'حذف حساب و داده‌ها';

  @override
  String get deleteAccountTitle => 'حساب حذف شود؟';

  @override
  String get deleteAccountWarning =>
      'این عمل حساب شما و تمام یادداشت‌ها، نشانک‌ها و تاریخچه خواندن همگام‌شده در ابر را برای همیشه حذف خواهد کرد. این عمل غیرقابل بازگشت است.';

  @override
  String get deleteAccountConfirm => 'بله، همه چیز را حذف کن';

  @override
  String get syncNow => 'همگام‌سازی اکنون';

  @override
  String get syncing => 'در حال همگام‌سازی...';

  @override
  String get syncSuccess => 'داده‌ها با موفقیت همگام‌سازی شدند!';

  @override
  String get syncFailed =>
      'همگام‌سازی ناموفق بود. اتصال اینترنت خود را بررسی کنید.';

  @override
  String get googleSignIn => 'ادامه با گوگل';

  @override
  String get email => 'آدرس ایمیل';

  @override
  String get password => 'رمز عبور';

  @override
  String get fullName => 'نام کامل';

  @override
  String get forgotPassword => 'رمز عبور را فراموش کرده‌اید؟';

  @override
  String get sendResetLink => 'ارسال پیوند بازنشانی';

  @override
  String get resetPasswordEmailSent =>
      'پیوند بازنشانی رمز عبور به ایمیل شما ارسال شد!';

  @override
  String get continueAsGuest => 'ادامه به عنوان مهمان';

  @override
  String get alreadyHaveAccount => 'از قبل حساب کاربری دارید؟ وارد شوید';

  @override
  String get dontHaveAccount => 'حساب کاربری ندارید؟ ثبت نام کنید';

  @override
  String get privacyPolicyNotice =>
      'با ادامه، شما با شرایط خدمات و خط مشی رازداری ما موافقت می‌کنید.';

  @override
  String get guestUser => 'کاربر مهمان';

  @override
  String get syncedCloudBackup => 'همگام‌سازی ابری';

  @override
  String get syncedCloudBackupDesc =>
      'یادداشت‌ها، سنجاق‌ها و تاریخچه خواندن خود را در همه دستگاه‌هایتان همگام نگه دارید.';

  @override
  String get alHadith => 'الحدیث';

  @override
  String get hadithCompanion => 'همراه';

  @override
  String get hadithCompanionDesc => 'صحیح بخاری، مسلم و مجموعه‌های معتبر حدیث.';

  @override
  String get open => 'باز کردن';

  @override
  String get install => 'نصب';

  @override
  String get companionApps => 'برنامه‌های همراه';

  @override
  String get hadithCollectionsBrief => 'بخاری، مسلم و غیره';

  @override
  String get explore => 'کاوش';

  @override
  String get ourIslamicCompanionApps => 'برنامه‌های همراه اسلامی ما';

  @override
  String get ourIslamicCompanionAppsDesc =>
      'صرفاً برای رضای خدا (صدقه جاریه) با تجربه‌ای ۱۰۰٪ رایگان و بدون تبلیغات برای امت اسلامی توسعه یافته است.';

  @override
  String get reminderRingtone => 'صدای یادآور';

  @override
  String get chooseRingtone => 'انتخاب زنگ';

  @override
  String get chooseRingtoneDescription =>
      'از صداهای سیستم یا فایل‌های صوتی دستگاه انتخاب کنید';

  @override
  String get defaultSound => 'پیش‌فرض برنامه (notification_sound.wav)';

  @override
  String get systemNotification => 'اعلان پیش‌فرض سیستم';

  @override
  String get systemAlarm => 'هشدار پیش‌فرض سیستم';

  @override
  String get systemRingtone => 'زنگ تماس سیستم';

  @override
  String get previewSound => 'پیش‌شنیدن صدا';

  @override
  String get stopPreview => 'توقف پخش';

  @override
  String get testNotification => 'ارسال اعلان آزمایشی';

  @override
  String get testNotificationSent =>
      'اعلان آزمایشی ارسال شد! اعلان‌های خود را بررسی کنید.';

  @override
  String get quickPresets => 'گزینه‌های سریع';

  @override
  String get reminderModeOff => 'خاموش';

  @override
  String get reminderModeNotification => 'اعلان';

  @override
  String get reminderModeAlarm => 'هشدار';

  @override
  String get testAlarm => 'آزمایش هشدار';

  @override
  String get testAlarmSent => 'آزمایش هشدار تمام صفحه ارسال شد';

  @override
  String get stopAlarm => 'توقف هشدار';

  @override
  String get snooze => 'تعویق';

  @override
  String get snoozed10Min => 'برای ۱۰ دقیقه به تعویق افتاد';

  @override
  String get fullScreenAlarmPermission => 'مجوز هشدار تمام صفحه';

  @override
  String get fullScreenAlarmPermissionDesc =>
      'اجازه دهید هشدارها هنگام قفل بودن گوشی صفحه را روشن کنند';

  @override
  String get grantPermission => 'اعطای مجوز';

  @override
  String get adhanSound => 'اذان اصیل';

  @override
  String get batteryOptimizationTitle => 'معافیت بهینه‌سازی باتری';

  @override
  String get batteryOptimizationDesc =>
      'اجازه دهید برنامه در پس‌زمینه اجرا شود تا هشدارهای نماز به‌موقع به صدا درآیند';

  @override
  String get prayerGuidanceSetupTitle => 'راهنما و تنظیمات یادآورهای نماز';

  @override
  String get prayerGuidanceSetupDesc =>
      'پیکربندی هشدارهای بیدارباش، صدای اذان و مجوزها';

  @override
  String get neverMissAPrayer => 'هرگز نمازی را از دست ندهید';

  @override
  String get prayerGuidanceHeaderDesc =>
      'بین هشدارهای تمام‌صفحه با اذان یا اعلان‌های ملایم انتخاب کنید';

  @override
  String get howRemindersWork => 'نحوه کارکرد یادآورها';

  @override
  String get fullScreenAlarmModeTitle => 'هشدار تمام‌صفحه';

  @override
  String get fullScreenAlarmModeDesc =>
      'صفحه را روی صفحه قفل با اذان، خطاطی و توقف/تعویق روشن می‌کند. عالی برای فجر.';

  @override
  String get gentleNotificationModeTitle => 'اعلان ملایم';

  @override
  String get gentleNotificationModeDesc =>
      'بنر اعلان استاندارد با صدا. بدون مزاحمت و مناسب ساعت کاری.';

  @override
  String get presetBalanced => 'متعادل';

  @override
  String get presetBalancedSubtitle => 'فجر هشدار ⏰ + بقیه اعلان 🔔';

  @override
  String get presetAllAlarms => 'تمام هشدارها';

  @override
  String get presetAllAlarmsSubtitle => 'هشدار تمام‌صفحه برای تمام نمازها';

  @override
  String get presetAllNotifications => 'تمام اعلان‌ها';

  @override
  String get presetAllNotificationsSubtitle => 'فقط اعلان‌های ملایم';

  @override
  String get saveAndReturn => 'ذخیره و بازگشت';

  @override
  String get saveAndGetStarted => 'ذخیره و شروع';

  @override
  String get granted => 'اعطا شد';

  @override
  String get requiredPermissions => 'مجوزهای مورد نیاز';

  @override
  String get skip => 'رد کردن';

  @override
  String get skipForNow => 'فعلاً رد شود';

  @override
  String get exactAlarmPermission => 'هشدارهای دقیق';

  @override
  String get exactAlarmPermissionDesc =>
      'اعلان‌ها را دقیقاً در زمان‌های نماز فعال می‌کند';

  @override
  String get appDefaultTone => 'صدای پیش‌فرض برنامه';

  @override
  String get systemAlarmTone => 'صدای زنگ سیستم';

  @override
  String get customCoordinatesOrAddress => 'مختصات سفارشی / نشانی';

  @override
  String get customCoordinatesOrAddressDesc =>
      'نشانی را جستجو کنید یا عرض و طول جغرافیایی را وارد کنید';

  @override
  String get addressOrTownHint => 'نشانی یا نام شهر';

  @override
  String get latitudeRangeLabel => 'عرض (-90..90)';

  @override
  String get longitudeRangeLabel => 'طول (-180..180)';

  @override
  String get optionalCityLabelHint => 'شهر / برچسب اختیاری';

  @override
  String get invalidLatitudeError => 'عرض جغرافیایی باید بین -90 و 90 باشد';

  @override
  String get invalidLongitudeError => 'طول جغرافیایی باید بین -180 و 180 باشد';

  @override
  String get lowCompassAccuracyCalibration =>
      'دقت قطب‌نما کم است — برای کالیبره کردن گوشی را به شکل ۸ حرکت دهید';

  @override
  String get distanceLabel => 'فاصله';
}
