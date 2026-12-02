// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Azerbaijani (`az`).
class AppLocalizationsAz extends AppLocalizations {
  AppLocalizationsAz([String locale = 'az']) : super(locale);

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
    return '$ayahKey üçün təfsir mövcud deyil';
  }

  @override
  String tafsirFoundAt(String anotherAyahLinkKey) {
    return 'Təfsir burada tapılacaq: $anotherAyahLinkKey';
  }

  @override
  String tafsirJumpTo(String anotherAyahLinkKey) {
    return '$anotherAyahLinkKey-ə keç';
  }

  @override
  String get hizb => 'Hizb';

  @override
  String get juz => 'Cüz';

  @override
  String get page => 'Səhifə';

  @override
  String get ruku => 'Rüku';

  @override
  String get languageSettings => 'Dil Parametrləri';

  @override
  String surahAyah(String surahName, String ayahKey) {
    return '$surahName $ayahKey';
  }

  @override
  String ayahsCount(String count) {
    return '$count Ayə';
  }

  @override
  String get saveAndDownload => 'Yadda saxla və endir';

  @override
  String get appSetup => 'App Setup';

  @override
  String get appLanguage => 'Tətbiq Dili';

  @override
  String get selectAppLanguage => 'Tətbiq dilini seçin...';

  @override
  String get pleaseSelectOne => 'Zəhmət olmasa birini seçin';

  @override
  String get quranTranslationLanguage => 'Quran Tərcümə Dili';

  @override
  String get selectTranslationLanguage => 'Tərcümə dilini seçin...';

  @override
  String get quranTranslationBook => 'Quran Tərcümə Kitabı';

  @override
  String get selectTranslationBook => 'Tərcümə kitabını seçin...';

  @override
  String get quranTafsirLanguage => 'Quran Təfsir Dili';

  @override
  String get selectTafsirLanguage => 'Təfsir dilini seçin...';

  @override
  String get quranTafsirBook => 'Quran Təfsir Kitabı';

  @override
  String get selectTafsirBook => 'Təfsir kitabını seçin...';

  @override
  String get quranScriptAndStyle => 'Quran Xətti və Üslubu';

  @override
  String get justAMoment => 'Bir az gözləyin...';

  @override
  String processProgress(String processName, String percentage) {
    return '$processName $percentage';
  }

  @override
  String get success => 'Uğurlu';

  @override
  String get retry => 'Yenidən cəhd et';

  @override
  String get unableToDownloadResources =>
      'Resursları yükləmək mümkün olmadı...\nXəta baş verdi';

  @override
  String get downloadingSegmentedQuranRecitation =>
      'Kəlmə-kəlmə Quran Tilavəti Yüklənir';

  @override
  String get processingSegmentedQuranRecitation =>
      'Kəlmə-kəlmə Quran Tilavəti Emal Edilir';

  @override
  String get footnote => 'Qeyd';

  @override
  String get tafsir => 'Təfsir';

  @override
  String get wordByWord => 'Sözbəsöz';

  @override
  String get pleaseSelectRequiredOption =>
      'Zəhmət olmasa, tələb olunan seçimi edin';

  @override
  String get rememberHomeTab => 'Əsas Səhifəni Yadda Saxla';

  @override
  String get rememberHomeTabSubtitle =>
      'Tətbiq əsas ekranda son açılan səhifəni yadda saxlayacaq.';

  @override
  String get wakeLock => 'Ekranı Açıq Saxla';

  @override
  String get wakeLockSubtitle => 'Ekranın avtomatik sönməsinin qarşısını alır.';

  @override
  String get settings => 'Parametrlər';

  @override
  String get appTheme => 'Tətbiq Mövzusu';

  @override
  String get quranStyle => 'Quran Üslubu';

  @override
  String get changeTheme => 'Mövzunu Dəyiş';

  @override
  String get verseCount => 'Ayə Sayı: ';

  @override
  String get translation => 'Tərcümə';

  @override
  String get tafsirNotFound => 'Tapılmadı';

  @override
  String get moreInfo => 'daha çox məlumat';

  @override
  String get playAudio => 'Səsi Oxut';

  @override
  String get preview => 'Önizləmə';

  @override
  String get loading => 'Yüklənir...';

  @override
  String get errorFetchingAddress => 'Ünvanı alarkən xəta baş verdi';

  @override
  String get addressNotAvailable => 'Ünvan mövcud deyil';

  @override
  String get latitude => 'Enlik: ';

  @override
  String get longitude => 'Uzunluq: ';

  @override
  String get name => 'Ad: ';

  @override
  String get location => 'Məkan: ';

  @override
  String get parameters => 'Parametrlər: ';

  @override
  String get selectCalculationMethod => 'Namaz Vaxtı Hesablama Metodunu Seçin';

  @override
  String get shareSelectAyahs => 'Seçilmiş Ayələri Paylaş';

  @override
  String get selectionEmpty => 'Heç bir ayə seçilməyib';

  @override
  String get generatingImagePleaseWait =>
      'Şəkil Yaradılır... Zəhmət olmasa Gözləyin';

  @override
  String get asImage => 'Şəkil Kimi';

  @override
  String get asText => 'Mətn Kimi';

  @override
  String get playFromSelectedAyah => 'Seçilmiş Ayədən Oxut';

  @override
  String get toTafsir => 'Təfsirə Keç';

  @override
  String get selectAyah => 'Ayə Seç';

  @override
  String get toAyah => 'Ayəyə Keç';

  @override
  String get searchForASurah => 'Surə axtarın';

  @override
  String get bugReportTitle => 'Xəta Hesabatı';

  @override
  String get audioCached => 'Səs Keşləndi';

  @override
  String get others => 'Digərləri';

  @override
  String get quranTranslationAyahOneMustEnabled =>
      'Quran|Tərcümə|Ayə, Biri Aktiv Olmalıdır';

  @override
  String get quranFontSize => 'Quran Şrift Ölçüsü';

  @override
  String get quranLineHeight => 'Quran Sətir Hündürlüyü';

  @override
  String get translationAndTafsirFontSize => 'Tərcümə və Təfsir Şrift Ölçüsü';

  @override
  String get quranAyah => 'Quran Ayəsi';

  @override
  String get topToolbar => 'Yuxarı Alətlər Paneli';

  @override
  String get keepOpenWordByWord => 'Sözbəsöz Tərcüməni Açıq Saxla';

  @override
  String get wordByWordHighlight => 'Sözbəsöz İşarələmə';

  @override
  String get quranScriptSettings => 'Quran Xətti Parametrləri';

  @override
  String surahName(String nameSimple) {
    return '$nameSimple';
  }

  @override
  String get pageNumber => 'Səhifə: ';

  @override
  String get quranResources => 'Quran Resursları';

  @override
  String alreadySelected(String name) {
    return '\'$name\' dili artıq seçilib.';
  }

  @override
  String get unableToGetCompassData =>
      'Kompas məlumatlarını almaq mümkün olmadı';

  @override
  String get deviceDoesNotHaveSensors => 'Cihazda sensorlar yoxdur!';

  @override
  String get north => 'Şm';

  @override
  String get east => 'Ş';

  @override
  String get south => 'C';

  @override
  String get west => 'Q';

  @override
  String get address => 'Ünvan: ';

  @override
  String get change => 'Dəyişdir';

  @override
  String get calculationMethod => 'Hesablama Metodu: ';

  @override
  String get downloadPrayerTime => 'Namaz Vaxtlarını Yüklə';

  @override
  String get calculationMethodsListEmpty =>
      'Hesablama metodları siyahısı boşdur.';

  @override
  String get noCalculationMethodWithLocationData =>
      'Məkan məlumatları ilə heç bir hesablama metodu tapılmadı.';

  @override
  String get prayerSettings => 'Namaz Parametrləri';

  @override
  String get reminderSettings => 'Xatırlatma Parametrləri';

  @override
  String get adjustReminderTime => 'Xatırlatma Vaxtını Tənzimlə';

  @override
  String get enforceAlarmSound => 'Siqnal Səsini Məcburi Et';

  @override
  String get enforceAlarmSoundDescription =>
      'Əgər aktivdirsə, bu funksiya telefonunuzun səsi az olsa belə, siqnalı burada təyin edilmiş səs səviyyəsində səsləndirəcək. Bu, telefonun səs səviyyəsinin aşağı olması səbəbindən siqnalı qaçırmamağınızı təmin edir.';

  @override
  String get volume => 'Səs Səviyyəsi';

  @override
  String get atPrayerTime => 'Namaz vaxtında';

  @override
  String minBefore(int minutes) {
    return '$minutes dəqiqə əvvəl';
  }

  @override
  String minAfter(int minutes) {
    return '$minutes dəqiqə sonra';
  }

  @override
  String prayerTimeIsAt(String prayerName, String prayerTime) {
    return '$prayerName vaxtı $prayerTime-dır';
  }

  @override
  String itsTimeOf(String prayerName) {
    return 'İndi $prayerName vaxtıdır';
  }

  @override
  String get stopTheAdhan => 'Azanı Dayandır';

  @override
  String dateFoundEmpty(String date) {
    return '$date üçün məlumat tapılmadı';
  }

  @override
  String get today => 'Bu gün';

  @override
  String get left => 'Qalıb';

  @override
  String reminderAdded(String prayerName) {
    return '$prayerName üçün xatırlatma əlavə edildi';
  }

  @override
  String get allowNotificationPermission =>
      'Bu funksiyanı istifadə etmək üçün zəhmət olmasa bildiriş icazəsi verin';

  @override
  String reminderRemoved(String prayerName) {
    return '$prayerName üçün xatırlatma silindi';
  }

  @override
  String get getPrayerTimesAndQibla => 'Namaz Vaxtlarını və Qibləni Al';

  @override
  String get getPrayerTimesAndQiblaDescription =>
      'İstənilən Məkan üçün Namaz Vaxtlarını və Qibləni Hesablayın.';

  @override
  String get getFromGPS => 'GPS-dən al';

  @override
  String get or => 'Və ya';

  @override
  String get selectYourCity => 'Şəhərinizi Seçin';

  @override
  String get noteAboutGPS =>
      'Qeyd: Əgər GPS istifadə etmək istəmirsinizsə və ya özünüzü təhlükəsiz hiss etmirsinizsə, şəhərinizi seçə bilərsiniz.';

  @override
  String get downloadingLocationResources => 'Məkan resursları yüklənir...';

  @override
  String get somethingWentWrong => 'Xəta baş verdi';

  @override
  String get selectYourCountry => 'Ölkənizi Seçin';

  @override
  String get searchForACountry => 'Ölkə axtarın';

  @override
  String get selectYourAdministrator => 'İnzibati Ərazinizi Seçin';

  @override
  String get searchForAnAdministrator => 'İnzibati ərazi axtarın';

  @override
  String get searchForACity => 'Şəhər axtarın';

  @override
  String get pleaseEnableLocationService =>
      'Zəhmət olmasa, məkan xidmətini aktivləşdirin';

  @override
  String get donateUs => 'Bizə İanə Edin';

  @override
  String get underDevelopment => 'Hazırlanma mərhələsindədir';

  @override
  String get versionLoading => 'Yüklənir...';

  @override
  String get alQuran => 'əl-Quran';

  @override
  String get mainMenu => 'Əsas Menyu';

  @override
  String get notes => 'Qeydlər';

  @override
  String get pinned => 'Bərkidilmişlər';

  @override
  String get jumpToAyah => 'Ayəyə Keç';

  @override
  String get shareMultipleAyah => 'Birdən Çox Ayə Paylaş';

  @override
  String get shareThisApp => 'Bu Tətbiqi Paylaş';

  @override
  String get giveRating => 'Qiymət Ver';

  @override
  String get bugReport => 'Xəta Bildir';

  @override
  String get privacyPolicy => 'Məxfilik Siyasəti';

  @override
  String get aboutTheApp => 'Tətbiq Haqqında';

  @override
  String get resetTheApp => 'Tətbiqi Sıfırla';

  @override
  String get resetAppWarningTitle => 'Tətbiq Məlumatlarını Sıfırla';

  @override
  String get resetAppWarningMessage =>
      'Tətbiqi sıfırlamaq istədiyinizə əminsinizmi? Bütün məlumatlarınız silinəcək və tətbiqi yenidən qurmalı olacaqsınız.';

  @override
  String get cancel => 'Ləğv et';

  @override
  String get reset => 'Sıfırla';

  @override
  String get shareAppSubject => 'Bu əl-Quran tətbiqinə bax!';

  @override
  String shareAppBody(String appLink) {
    return 'Əssəlamu Aleykum! Gündəlik oxu və təfəkkür üçün bu əl-Quran tətbiqinə baxın. Allahın kəlamı ilə bağ qurmağa kömək edir. Buradan yükləyin: $appLink';
  }

  @override
  String get openDrawerTooltip => 'Menyunu Aç';

  @override
  String get quran => 'Quran';

  @override
  String get prayer => 'Namaz';

  @override
  String get qibla => 'Qiblə';

  @override
  String get audio => 'Səs';

  @override
  String get surah => 'Surə';

  @override
  String get pages => 'Səhifələr';

  @override
  String get note => 'Qeyd:';

  @override
  String get linkedAyahs => 'Əlaqəli Ayələr:';

  @override
  String get emptyNoteCollection =>
      'Bu qeyd kolleksiyası boşdur.\nOnları burada görmək üçün bir neçə qeyd əlavə edin.';

  @override
  String get emptyPinnedCollection =>
      'Hələlik bu kolleksiyaya bərkidilmiş Ayə yoxdur.\nOnları burada görmək üçün Ayələri bərkidin.';

  @override
  String get noContentAvailable => 'Məzmun mövcud deyil.';

  @override
  String failedToLoadCollections(String error) {
    return 'Kolleksiyaları yükləmək alınmadı: $error';
  }

  @override
  String searchByCollectionName(String collectionType) {
    return '$collectionType Adına görə axtar...';
  }

  @override
  String get sortBy => 'Sırala';

  @override
  String noCollectionAddedYet(String collectionType) {
    return 'Hələ heç bir $collectionType əlavə edilməyib';
  }

  @override
  String pinnedItemsCount(int count) {
    return '$count bərkidilmiş element';
  }

  @override
  String notesCount(int count) {
    return '$count qeyd';
  }

  @override
  String get emptyNameNotAllowed => 'Boş ad icazə verilmir';

  @override
  String updatedTo(String collectionName) {
    return '$collectionName olaraq yeniləndi';
  }

  @override
  String get changeName => 'Adı Dəyiş';

  @override
  String get changeColor => 'Rəngi Dəyiş';

  @override
  String get colorUpdated => 'Rəng yeniləndi';

  @override
  String collectionDeleted(String collectionName) {
    return '$collectionName Silindi';
  }

  @override
  String get delete => 'Sil';

  @override
  String get save => 'Yadda saxla';

  @override
  String get collectionNameCannotBeEmpty => 'Kolleksiya adı boş ola bilməz.';

  @override
  String get addedNewCollection => 'Yeni Kolleksiya Əlavə Edildi';

  @override
  String ayahCount(int count) {
    return '$count Ayə';
  }

  @override
  String get byNameAtoZ => 'Ad A-Z';

  @override
  String get byNameZtoA => 'Ad Z-A';

  @override
  String get byElementNumberAscending => 'Element Sayına görə Artan';

  @override
  String get byElementNumberDescending => 'Element Sayına görə Azalan';

  @override
  String get byUpdateDateAscending => 'Yeniləmə Tarixinə görə Artan';

  @override
  String get byUpdateDateDescending => 'Yeniləmə Tarixinə görə Azalan';

  @override
  String get byCreateDateAscending => 'Yaradılma Tarixinə görə Artan';

  @override
  String get byCreateDateDescending => 'Yaradılma Tarixinə görə Azalan';

  @override
  String get translationNotFound => 'Tərcümə Tapılmadı';

  @override
  String get translationTitle => 'Tərcümə:';

  @override
  String get footNoteTitle => 'Qeyd:';

  @override
  String get wordByWordTranslation => 'Sözbəsöz Tərcümə:';

  @override
  String get tafsirButton => 'Təfsir';

  @override
  String get shareButton => 'Paylaş';

  @override
  String get addNoteButton => 'Qeyd Əlavə et';

  @override
  String get pinToCollectionButton => 'Kolleksiyaya Bərkit';

  @override
  String get shareAsText => 'Mətn kimi paylaş';

  @override
  String get copiedWithTafsir => 'Təfsirlə birlikdə kopyalandı';

  @override
  String get shareAsImage => 'Şəkil kimi paylaş';

  @override
  String get shareWithTafsir => 'Təfsirlə birlikdə paylaş';

  @override
  String get notFound => 'Tapılmadı';

  @override
  String get noteContentCannotBeEmpty => 'Qeyd məzmunu boş ola bilməz.';

  @override
  String get noteSavedSuccessfully => 'Qeyd uğurla yadda saxlanıldı!';

  @override
  String get selectCollections => 'Kolleksiyaları Seç';

  @override
  String get addNote => 'Qeyd Əlavə et';

  @override
  String get writeCollectionName => 'Kolleksiya adını yazın...';

  @override
  String get noCollectionsYetAddANewOne =>
      'Hələ kolleksiya yoxdur. Yeni birini əlavə edin!';

  @override
  String get pleaseWriteYourNoteFirst =>
      'Zəhmət olmasa, əvvəlcə qeydinizi yazın.';

  @override
  String get noCollectionSelected => 'Heç bir Kolleksiya seçilməyib';

  @override
  String get saveNote => 'Qeydi Yadda Saxla';

  @override
  String get nextSelectCollections => 'Növbəti: Kolleksiyaları Seç';

  @override
  String get addToPinned => 'Bərkidilmişlərə Əlavə et';

  @override
  String get pinnedSavedSuccessfully => 'Uğurla bərkidildi!';

  @override
  String get savePinned => 'Bərkidilmişi Yadda Saxla';

  @override
  String get closeAudioController => 'Səs Nəzarətçisini Bağla';

  @override
  String get previous => 'Əvvəlki';

  @override
  String get rewind => 'Geri çək';

  @override
  String get fastForward => 'İrəli çək';

  @override
  String get playNextAyah => 'Növbəti Ayəni Oxut';

  @override
  String get repeat => 'Təkrarla';

  @override
  String get playAsPlaylist => 'Pleylist Kimi Oxut';

  @override
  String style(String style) {
    return 'Üslub: $style';
  }

  @override
  String get stopAndClose => 'Dayandır və Bağla';

  @override
  String get play => 'Oxut';

  @override
  String get pause => 'Fasilə';

  @override
  String get selectReciter => 'Qari Seç';

  @override
  String source(String source) {
    return 'Mənbə: $source';
  }

  @override
  String get newText => 'Yeni';

  @override
  String get more => 'Daha çox: ';

  @override
  String get cacheNotFound => 'Keş Tapılmadı';

  @override
  String get cacheSize => 'Keş Ölçüsü';

  @override
  String error(String error) {
    return 'Xəta: $error';
  }

  @override
  String get clean => 'Təmizlə';

  @override
  String get lastModified => 'Son Dəyişiklik';

  @override
  String get oneYearAgo => '1 il əvvəl';

  @override
  String monthsAgo(String number) {
    return '$number ay əvvəl';
  }

  @override
  String weeksAgo(String number) {
    return '$number həftə əvvəl';
  }

  @override
  String daysAgo(String number) {
    return '$number gün əvvəl';
  }

  @override
  String hoursAgo(int hour) {
    return '$hour saat əvvəl';
  }

  @override
  String get aboutAlQuran => 'əl-Quran Haqqında';

  @override
  String get appFullName => 'əl-Quran (Təfsir, Namaz, Qiblə, Səs)';

  @override
  String get appDescription =>
      'Android, iOS, MacOS, Web, Linux və Windows üçün hərtərəfli İslami tətbiq. Təfsir və çoxsaylı tərcümələr (sözbəsöz daxil olmaqla) ilə Quran oxuma, bildirişlərlə dünya üzrə namaz vaxtları, Qiblə kompasları və sinxronlaşdırılmış sözbəsöz səsli tilavət təklif edir.';

  @override
  String get dataSourcesNote =>
      'Qeyd: Quran mətnləri, Təfsir, tərcümələr və səs resursları Quran.com, Everyayah.com və digər təsdiqlənmiş açıq mənbələrdən əldə edilir.';

  @override
  String get adFreePromise =>
      'Bu tətbiq Allahın razılığını qazanmaq üçün yaradılmışdır. Buna görə də, tamamilə Reklamsızdır və həmişə də belə olacaq.';

  @override
  String get coreFeatures => 'Əsas Xüsusiyyətlər';

  @override
  String get coreFeaturesDescription =>
      'əl-Quran v3-ü gündəlik İslami əməlləriniz üçün əvəzolunmaz bir vasitəyə çevirən əsas funksionallıqları kəşf edin:';

  @override
  String get prayerTimesTitle => 'Namaz Vaxtları və Bildirişlər';

  @override
  String get prayerTimesDescription =>
      'Müxtəlif hesablama metodlarından istifadə edərək dünya üzrə istənilən məkan üçün dəqiq namaz vaxtları. Azan bildirişləri ilə xatırlatmalar qurun.';

  @override
  String get qiblaDirectionTitle => 'Qiblə İstiqaməti';

  @override
  String get qiblaDirectionDescription =>
      'Aydın və dəqiq kompas görünüşü ilə Qiblə istiqamətini asanlıqla tapın.';

  @override
  String get translationTafsirTitle => 'Quran Tərcüməsi və Təfsiri';

  @override
  String get translationTafsirDescription =>
      '69 dildə 120-dən çox tərcümə kitabına (sözbəsöz daxil olmaqla) və 30-dan çox Təfsir kitabına giriş əldə edin.';

  @override
  String get wordByWordAudioTitle => 'Sözbəsöz Səs və İşarələmə';

  @override
  String get wordByWordAudioDescription =>
      'Daha dərin öyrənmə təcrübəsi üçün sinxronlaşdırılmış sözbəsöz səsli tilavət və işarələmə ilə izləyin.';

  @override
  String get ayahAudioRecitationTitle => 'Ayə Səsli Tilavəti';

  @override
  String get ayahAudioRecitationDescription =>
      '40-dan çox məşhur qarinin tam Ayə tilavətlərini dinləyin.';

  @override
  String get notesCloudBackupTitle => 'Bulud Ehtiyat Nüsxəsi ilə Qeydlər';

  @override
  String get notesCloudBackupDescription =>
      'Şəxsi qeydləri və düşüncələri yadda saxlayın, təhlükəsiz şəkildə buludda ehtiyat nüsxəsi yaradılır (funksiya hazırlanma mərhələsindədir/tezliklə əlavə olunacaq).';

  @override
  String get crossPlatformSupportTitle => 'Çoxplatformalı Dəstək';

  @override
  String get crossPlatformSupportDescription =>
      'Android, Web, Linux və Windows-da dəstəklənir.';

  @override
  String get backgroundAudioPlaybackTitle => 'Arxa Planda Səs Oxutma';

  @override
  String get backgroundAudioPlaybackDescription =>
      'Tətbiq arxa planda olduqda belə Quran tilavətini dinləməyə davam edin.';

  @override
  String get audioDataCachingTitle => 'Səs və Məlumatların Keşlənməsi';

  @override
  String get audioDataCachingDescription =>
      'Güclü səs və Quran məlumatlarının keşlənməsi ilə təkmilləşdirilmiş oxutma və oflayn imkanlar.';

  @override
  String get minimalisticInterfaceTitle => 'Minimalist və Təmiz İnterfeys';

  @override
  String get minimalisticInterfaceDescription =>
      'İstifadəçi təcrübəsinə və oxunaqlılığa fokuslanmış, asan naviqasiyalı interfeys.';

  @override
  String get optimizedPerformanceTitle =>
      'Optimallaşdırılmış Performans və Ölçü';

  @override
  String get optimizedPerformanceDescription =>
      'Yüngül və yüksək performanslı olması üçün nəzərdə tutulmuş zəngin funksiyalı bir tətbiq.';

  @override
  String get languageSupport => 'Dil Dəstəyi';

  @override
  String get languageSupportDescription =>
      'Bu tətbiq qlobal auditoriya üçün əlçatan olması məqsədi ilə aşağıdakı dilləri dəstəkləyir (və davamlı olaraq daha çoxu əlavə edilir):';

  @override
  String get technologyAndResources => 'Texnologiya və Resurslar';

  @override
  String get technologyAndResourcesDescription =>
      'Bu tətbiq ən son texnologiyalar və etibarlı resurslardan istifadə edilərək yaradılmışdır:';

  @override
  String get flutterFrameworkTitle => 'Flutter Freymvorku';

  @override
  String get flutterFrameworkDescription =>
      'Vahid kod bazasından gözəl, nativ kompilyasiya edilmiş, çoxplatformalı təcrübə üçün Flutter ilə yaradılmışdır.';

  @override
  String get advancedAudioEngineTitle => 'Qabaqcıl Səs Mühərriki';

  @override
  String get advancedAudioEngineDescription =>
      'Güclü səs oxutma və nəzarət üçün `just_audio` və `just_audio_background` Flutter paketləri ilə təchiz edilmişdir.';

  @override
  String get reliableQuranDataTitle => 'Etibarlı Quran Məlumatları';

  @override
  String get reliableQuranDataDescription =>
      'əl-Quran mətnləri, tərcümələri, təfsirləri və səsləri Quran.com və Everyayah.com kimi təsdiqlənmiş açıq API-lərdən və məlumat bazalarından əldə edilir.';

  @override
  String get prayerTimeEngineTitle => 'Namaz Vaxtı Mühərriki';

  @override
  String get prayerTimeEngineDescription =>
      'Dəqiq namaz vaxtları üçün qurulmuş hesablama metodlarından istifadə edir. Bildirişlər `flutter_local_notifications` və arxa plan tapşırıqları ilə idarə olunur.';

  @override
  String get crossPlatformSupport => 'Çoxplatformalı Dəstək';

  @override
  String get crossPlatformSupportDescription2 =>
      'Müxtəlif platformalarda problemsiz girişdən həzz alın:';

  @override
  String get android => 'Android';

  @override
  String get ios => 'iOS';

  @override
  String get macos => 'macOS';

  @override
  String get web => 'Veb';

  @override
  String get linux => 'Linux';

  @override
  String get windows => 'Windows';

  @override
  String get ourLifetimePromise => 'Ömürlük Əhdimiz';

  @override
  String get lifetimePromiseDescription =>
      'İnşallah, ömrüm boyu bu tətbiq üçün davamlı dəstək və təkmilləşdirmə təmin edəcəyəm. Məqsədim bu tətbiqin illər boyu Ümmət üçün faydalı bir vəsilə olaraq qalmasıdır.';

  @override
  String get fajr => 'Sübh';

  @override
  String get sunrise => 'Günəş';

  @override
  String get noon => 'Günorta';

  @override
  String get dhuhr => 'Zöhr';

  @override
  String get asr => 'Əsr';

  @override
  String get sunset => 'Gün batımı';

  @override
  String get maghrib => 'Məğrib';

  @override
  String get isha => 'İşa';

  @override
  String get midnight => 'Gecəyarısı';

  @override
  String get alarm => 'Siqnal';

  @override
  String get notification => 'Bildiriş';

  @override
  String formattedAddress(
    String subAdministrativeArea,
    String administrativeArea,
    String country,
  ) {
    return '$subAdministrativeArea, $administrativeArea, $country';
  }

  @override
  String get quranScriptTajweed => 'Təcvid';

  @override
  String get quranScriptUthmani => 'Osman';

  @override
  String get quranScriptIndopak => 'İndopak';

  @override
  String get sajdaAyah => 'Səcdə Ayəsi';

  @override
  String get required => 'Vacib';

  @override
  String get optional => 'İstəyə bağlı';

  @override
  String get notificationScheduleWarning =>
      'Qeyd: Planlaşdırılmış Bildiriş və ya Xatırlatma telefonunuzun ƏS arxa fon proses məhdudiyyətləri səbəbindən əldən verilə bilər. Məsələn: Vivo-nun Origin ƏS, Samsung-un One UI, Oppo-nun ColorOS və s. bəzən planlaşdırılmış Bildiriş və ya Xatırlatmanı dayandırır. Tətbiqin arxa fon prosesindən məhdudlaşdırılmaması üçün lütfən ƏS parametrlərinizi yoxlayın.';

  @override
  String get scrollWithRecitation => 'Tilavətlə Sürüşdürün';

  @override
  String get quickAccess => 'Sürətli Giriş';

  @override
  String get initiallyScrollAyah => 'Başlanğıcda ayəyə sürüşdürün';

  @override
  String get tajweedGuide => 'Təcvid Bələdçisi';

  @override
  String get scrollWithRecitationDesc =>
      'Aktiv olduqda, Quran ayəsi səsli tilavət ilə sinxron olaraq avtomatik sürüşdürüləcək.';

  @override
  String get configuration => 'Konfiqurasiya';

  @override
  String get restoreFromBackup => 'Yedəkdən Geri Yüklə';

  @override
  String get history => 'Tarix';

  @override
  String get search => 'Axtarış';

  @override
  String get useAudioStream => 'Audio Axınından istifadə edin';

  @override
  String get useAudioStreamDesc =>
      'Yükləmək əvəzinə internetdən birbaşa səs axını.';

  @override
  String get notUseAudioStreamDesc =>
      'Oflayn istifadə üçün audio yükləyin və məlumat istehlakını azaldın.';

  @override
  String get audioSettings => 'Səs Parametrləri';

  @override
  String get playbackSpeed => 'Oynatma Sürəti';

  @override
  String get playbackSpeedDesc => 'Quran tilavətinin sürətini tənzimləyin.';

  @override
  String get waitForCurrentDownloadToFinish =>
      'Zəhmət olmasa, cari endirmənin bitməsini gözləyin.';

  @override
  String get areYouSure => 'Əminsiniz?';

  @override
  String get checkYourInternetConnection => 'İnternet bağlantınızı yoxlayın.';

  @override
  String audioDownloadAlert(int requiredDownload, int totalVersesCount) {
    return '$totalVersesCount ayədən $requiredDownload yükləmək lazımdır.';
  }

  @override
  String get download => 'Yüklə';

  @override
  String get audioDownload => 'Səs Yükləmə';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get optimizingQuranScript => 'Quran Mətninin Optimallaşdırılması';

  @override
  String get supportOnGithub => 'GitHub-da dəstək';

  @override
  String get forbiddenSalatTimes => 'Qadağan olunmuş namaz vaxtları';

  @override
  String get prayerTimes => 'Namaz vaxtları';

  @override
  String get hanafi => 'Hənəfi';

  @override
  String get shafie => 'Şafii';

  @override
  String get suhurEnd => 'Səhər yeməyinin bitməsi';

  @override
  String get iftarStart => 'İftar başlanğıcı';

  @override
  String get tahajjudStart => 'Təhəccüd başlanğıcı';

  @override
  String get tahajjud => 'Təhəccüd';

  @override
  String get dhuha => 'Duha';

  @override
  String get indopakFont => 'İndopak Şrifti';

  @override
  String get uthmaniFont => 'Osmani Şrifti';

  @override
  String get close => 'Bağla';

  @override
  String get goToSettings => 'Ayarlara get';

  @override
  String get scriptSettingsUpdated => 'Mətn ayarları yeniləndi';

  @override
  String get scriptSettingsUpdatedDescription =>
      'Mətn seçimlərimizi sadələşdirdik və daha çox şrift əlavə etdik.';

  @override
  String get enterPageNumber =>
      '1 ilə 604 arasında bir səhifə nömrəsi daxil edin';

  @override
  String get deleteMushafData => 'Müshaf məlumatlarını sil';

  @override
  String get deleteMushafDataDescription =>
      'Bütün Müshaf məlumatlarını silmək istədiyinizə əminsiniz?';

  @override
  String get invalidPage => 'Yanlış səhifə (1-604)';

  @override
  String get goToPage => 'Səhifəyə get';

  @override
  String get resources => 'Resurslar';

  @override
  String get mushaf => 'Müshaf';

  @override
  String get circleJojomInQuranScript => 'Quran skriptində dairəvi cəzm/sükun';

  @override
  String get copy => 'Kopyala';

  @override
  String get share => 'Paylaş';

  @override
  String get warningMessageOnIndopakTajweedEnable =>
      'Bəzi şriftlərdə İndopak təcvid rəngi üzərində bəzi göstərmə problemləri tapdıq. Buna görə, skript rənginin göstərilməsində uyğunsuzluq görə bilərsiniz. İndopak üzərində təcvid tətbiq etmək istədiyinizə əminsiniz?';

  @override
  String get apply => 'Tətbiq et';

  @override
  String get warning => 'Xəbərdarlıq';

  @override
  String get hijri => 'Hicri';

  @override
  String get gregorian => 'Qriqorian';

  @override
  String get prayerTimesCalender => 'Namaz Vaxtları Təqvimi';

  @override
  String get allowLocation => 'Məkanı icazə ver';

  @override
  String get allowLocationDescription =>
      'Namaz vaxtlarını avtomatik yeniləyir.';

  @override
  String get manualLocation => 'Əl ilə məkan';

  @override
  String get manualLocationDescription =>
      'Ölkəni və şəhəri əl ilə seçin. Şəhəri dəyişsəniz, məkanı yeniləməlisiniz.';

  @override
  String get selectLocation => 'Məkanı seçin';

  @override
  String get selectCountry => 'Ölkəni seçin';

  @override
  String get selectCity => 'Şəhəri seçin';

  @override
  String get sunRising => 'Günəşin çıxması';

  @override
  String get sunSetting => 'Günəşin batması';

  @override
  String get sunTopOfTheHead => 'Günəşin Təpədə Olması';

  @override
  String get salatTime => 'Namaz Vaxtı';

  @override
  String get forbiddenSalatTime => 'Məkruh Namaz Vaxtı';

  @override
  String get translationDatabase => 'Tərcümə bazası';

  @override
  String get translationDatabaseSubtitle => 'Seçilmiş tərcümə mətni endirilir';

  @override
  String get tafsirCommentary => 'Təfsir';

  @override
  String get tafsirCommentarySubtitle => 'Təfsir resursları hazırlanır';

  @override
  String get wordByWordAnalysis => 'Söz-söz təhlil';

  @override
  String get wordByWordAnalysisSubtitle => 'Lüğət tərkibi hazırlanır';

  @override
  String get audioRecitationSegments => 'Audio qiraət seqmentləri';

  @override
  String get audioRecitationSegmentsSubtitle =>
      'Ayə vaxt seqmentləri tənzimlənir';

  @override
  String get locationQiblaMetadata => 'Məkan və Qiblə məlumatları';

  @override
  String get locationQiblaMetadataSubtitle =>
      'Qlobal şəhər məkan məlumatları endirilir';

  @override
  String get preparingResources => 'Resurslar hazırlanır...';

  @override
  String get setupCompletedOpeningQuran =>
      'Quraşdırma tamamlandı! Quran açılır...';

  @override
  String get unexpectedErrorSetup =>
      'Quraşdırma zamanı gözlənilməz xəta baş verdi.';

  @override
  String get heading => 'İstiqamət';

  @override
  String get alignedWithKaaba => 'Kəbə ilə eyni istiqamətdə';

  @override
  String turnRight(Object degrees) {
    return '$degrees° Sağa dönün';
  }

  @override
  String turnLeft(Object degrees) {
    return '$degrees° Sola dönün';
  }

  @override
  String get streamingAndNetwork => 'Yayım və Şəbəkə';

  @override
  String get next => 'Növbəti';

  @override
  String get now => 'İndi';

  @override
  String get current => 'Hazırkı';

  @override
  String get active => 'Aktiv';

  @override
  String get activeNow => 'İndi aktiv';

  @override
  String get hours => 'Saat';

  @override
  String get minutes => 'Dəqiqə';

  @override
  String get seconds => 'Saniyə';

  @override
  String get fastingAndVoluntaryTimes => 'Oruc və Nəfilə Vaxtları';

  @override
  String get imsak => 'İmsak';

  @override
  String get ishraqAndDuha => 'İşraq və Duha';

  @override
  String get lastThirdOfNight => 'Gecənin son üçdə biri';

  @override
  String get awqatAlNahy => 'Namazın Qadağan Olunduğu Vaxtlar';

  @override
  String get forbiddenSunriseDescription =>
      'Günəş doğandan bir nizə boyu qalxana qədər (~15 dəq)';

  @override
  String get forbiddenNoonDescription =>
      'Günəş tam təpədə olanda zaval vaxtına qədər (~8 dəq)';

  @override
  String get forbiddenSunsetDescription =>
      'Günəş saralandan tam batana qədər (~15 dəq)';

  @override
  String get forbiddenTimesHadith =>
      'According to authentic Hadith in Sahih Muslim (832), \'Uqbah ibn \'Amir al-Juhani said:\n\n\"There are three times at which the Messenger of Allah (peace and blessings be upon him) forbade us to pray or to bury our dead:\n1. When the sun begins to rise until it is fully risen (~15 mins after sunrise).\n2. When the sun is at its height at midday until it has passed the meridian (~8-10 mins before Dhuhr).\n3. When the sun begins to set until it has completely set (~15 mins before Maghrib).\"';

  @override
  String get readMoreOnIslamQA => 'IslamQA-da Tam Fətvanı Oxu';

  @override
  String get asrJurisprudence => 'Əsr Vaxtı Məzhəbi';

  @override
  String get shafieDescription => 'Standart (Şafii, Maliki, Hənbəli)';

  @override
  String get hanafiDescription => 'Hənəfi Məzhəbi';

  @override
  String get shafieShadow => 'Standart (Kölgə 1x)';

  @override
  String get hanafiShadow => 'Hənəfi (Kölgə 2x)';

  @override
  String get calculationAndJurisprudence => 'Hesablama və Məzhəb';

  @override
  String get notificationsAndAudio => 'Bildirişlər və Səs';

  @override
  String get enablePrayerReminders => 'Namaz Xatırlatmalarını Aktiv Edin';

  @override
  String get enablePrayerRemindersDescription =>
      'Gələcək bütün namaz vaxtları üçün bildirişlər alın.';

  @override
  String get adjustReminderTimingDescription =>
      'Namazın dəqiq vaxtından xatırlatma vaxtını tənzimləyin (+/- dəq).';

  @override
  String get exactTime => 'Dəqiq Vaxt';

  @override
  String actualTime(String time) {
    return 'Faktiki: $time';
  }

  @override
  String get jumpToToday => 'Bu günə keç';

  @override
  String get dateAndHijri => 'Tarix / Hicri';

  @override
  String get selectedLocation => 'Seçilmiş Məkan';

  @override
  String nextPrayerLabel(String prayerName) {
    return 'Növbəti: $prayerName';
  }

  @override
  String currentPrayerLabel(String prayerName) {
    return 'İndi: $prayerName';
  }

  @override
  String startsAt(String prayerName, String time) {
    return '$prayerName $time başlayır';
  }

  @override
  String get continueReading => 'Oxumağa davam et';

  @override
  String get lastRead => 'Son oxunan';

  @override
  String get resume => 'Davam et';

  @override
  String get startReading => 'Oxumağa başla';

  @override
  String get verses => 'Ayələr';

  @override
  String get ayah => 'Ayə';

  @override
  String get edit => 'Düzəliş et';

  @override
  String get searchAll => 'Hamısı';

  @override
  String get searchArabic => 'Ərəbcə';

  @override
  String get searchQuranHint => 'Search Quran, Surah, 2:255, Translation...';

  @override
  String get searchFiltersAndOptions => 'Search Filters & Options';

  @override
  String get exactPhrase => 'Dəqiq İfadə';

  @override
  String surahsFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString surə tapıldı',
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
      other: '$countString ayə tapıldı',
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
  String get customize => 'Fərdiləşdir';

  @override
  String get bismillahPreview => 'Bismillah önizləməsi';

  @override
  String get tajweedRules => 'Təcvid qaydaları';

  @override
  String get makki => 'Məkkə';

  @override
  String get madani => 'Mədinə';

  @override
  String get exactPhraseMatch => 'Dəqiq İfadə Uyğunluğu';

  @override
  String get matchExactWordsDesc =>
      'Ardıcıl ardıcıllıqla dəqiq sözləri uyğunlaşdırın';

  @override
  String get filterBySurah => 'Surəyə görə filtrləyin';

  @override
  String get all114SurahsEntireQuran => 'Bütün 114 surə (Bütün Quran)';

  @override
  String get revelationType => 'Nazil olma yeri';

  @override
  String get searchInTranslations => 'Tərcümələrdə axtarın';

  @override
  String get searchInTafsirs => 'Təfsirlərdə axtarın';

  @override
  String activeCount(int selected, int total) {
    return '$selected/$total aktiv';
  }

  @override
  String get recentSearches => 'Son axtarışlar';

  @override
  String get clearAll => 'Hamısını təmizlə';

  @override
  String get searchGuideTitle => 'Müqəddəs Quranda axtarın';

  @override
  String get searchGuideDescription =>
      'Surə adı, ayə nömrəsi (məs. 2:255) və ya tərcümə və təfsirlərdəki sözlərlə axtarın.';

  @override
  String get madani15Line => '15 Sətirli Mədinə';

  @override
  String get totalPagesCount => '604 Səhifə';

  @override
  String get wordAudio => 'Söz Səsi';

  @override
  String get offlineReady => 'Oflayn Hazır';

  @override
  String get vectorFonts => 'Vektor Şriftləri';

  @override
  String get madaniMushafLayout => 'Mədinə Müshəf Tərtibatı';

  @override
  String get kfgqpcDescription => 'Kral Fəhd Quran Çap Kompleksi (V4)';

  @override
  String get downloadingMushafPackage => 'Müshəf Paketi Endirilir...';

  @override
  String get extractingAndInstallingData =>
      'Məlumatlar Çıxarılır və Quraşdırılır...';

  @override
  String get settingUpOfflinePages => 'Oflayn səhifələr qurulur...';

  @override
  String get fetchingLayoutArchive => 'Tərtibat arxivi əldə edilir...';

  @override
  String get keepAppOpenDuringDownload =>
      'Zəhmət olmasa, endirmə tamamlanana qədər tətbiqi açıq saxlayın.';

  @override
  String get downloadFailed => 'Endirmə Uğursuz Oldu';

  @override
  String get retryDownload => 'Yenidən Endir';

  @override
  String get packageSize => 'Paket Ölçüsü';

  @override
  String get loadingMushafPage => 'Müshəf Səhifəsi Yüklənir...';

  @override
  String get quickPageJump => 'Sürətli Səhifə Keçidi';

  @override
  String get searchSurahHint => 'Surəni ad və ya nömrə ilə axtarın...';

  @override
  String get fullscreen => 'Tam Ekran';

  @override
  String get back => 'Geri';

  @override
  String get script => 'Xətt';

  @override
  String get muted => 'Səssiz';

  @override
  String get alerts => 'Xəbərdarlıqlar';

  @override
  String get off => 'Bağlı';

  @override
  String get on => 'Açıq';

  @override
  String get homeAndLockWidgets => 'Əsas və Kilid Ekranı Vidcetləri';

  @override
  String get glanceableWidgets => 'Baxış Vidcetləri';

  @override
  String get glanceableWidgetsDesc =>
      'Əsas və kilid ekranınızda gündəlik ayələri və namaz vaxtlarını göstərin.';

  @override
  String get ayahWidgetDisplayMode => 'Ayə Vidceti Göstərmə Modu';

  @override
  String get dailyInspiringAyah => 'Gündəlik İlhamverici Ayə (Seçilmiş)';

  @override
  String get dailyInspiringAyahDesc =>
      '365-dən çox seçilmiş ayə ilə hər gün gecə yarısı dəyişir.';

  @override
  String get lastReadAyah => 'Son Oxunmuş Ayə';

  @override
  String get lastReadAyahDesc =>
      'Bir toxunuşla davam etmək üçün son oxu mövqeyinizlə sinxronlaşır.';

  @override
  String get pinnedCustomVerse => 'Sancılanmış Xüsusi Ayə';

  @override
  String get randomDailyAyah => 'Təsadüfi Gündəlik Ayə';

  @override
  String get randomDailyAyahDesc =>
      'Hər gün yeni düşüncələr üçün təsadüfi bir ayə seçir.';

  @override
  String get updateAllWidgetsNow => 'Bütün Vidcetləri İndi Yeniləyin';

  @override
  String get widgetsUpdatedSuccessfully => 'Vidcetlər uğurla yeniləndi!';

  @override
  String get ayahPinnedToWidgets =>
      'Ayə Əsas və Kilid Ekranı Vidcetlərinə sancıldı!';

  @override
  String get pinToWidgets => 'Vidcetlərə Sanc';

  @override
  String get selectPinnedAyah => 'Sancılacaq Ayəni Seçin';

  @override
  String get saveAndApplyToWidget => 'Yadda Saxla və Vidcetə Tətbiq Et';

  @override
  String get howToAddWidgets => 'Vidcetləri Necə Əlavə Etməli';

  @override
  String get customizeWidgetAyahAndPrayers =>
      'Vidcet Ayəsini və Namazlarını Fərdiləşdirin';

  @override
  String get customizeWidgetAyahAndPrayersDesc =>
      'Gündəlik seçilmiş, son oxunmuş və ya xüsusi sancılmış ayələr arasında seçim edin';

  @override
  String get accountAndSync => 'Hesab və Bulud Sinxronizasiyası';

  @override
  String get signIn => 'Daxil ol';

  @override
  String get signUp => 'Hesab Yarat';

  @override
  String get signOut => 'Çıxış';

  @override
  String get deleteAccount => 'Hesabı və Məlumatları Sil';

  @override
  String get deleteAccountTitle => 'Hesab Silinsin?';

  @override
  String get deleteAccountWarning =>
      'Bu, hesabınızı və buluddakı bütün sinxronlaşdırılmış qeydlərinizi, əlfəcinlərinizi və oxu tarixçənizi həmişəlik siləcək. Bu əməliyyat geri qaytarıla bilməz.';

  @override
  String get deleteAccountConfirm => 'Bəli, Hər Şeyi Sil';

  @override
  String get syncNow => 'İndi Sinxronlaşdırın';

  @override
  String get syncing => 'Sinxronlaşdırılır...';

  @override
  String get syncSuccess => 'Məlumatlar uğurla sinxronlaşdırıldı!';

  @override
  String get syncFailed =>
      'Sinxronizasiya uğursuz oldu. İnternet bağlantınızı yoxlayın.';

  @override
  String get googleSignIn => 'Google ilə davam edin';

  @override
  String get email => 'E-poçt Ünvanı';

  @override
  String get password => 'Şifrə';

  @override
  String get fullName => 'Tam Ad';

  @override
  String get forgotPassword => 'Şifrəni unutmusunuz?';

  @override
  String get sendResetLink => 'Sıfırlama Linki Göndər';

  @override
  String get resetPasswordEmailSent =>
      'Şifrə sıfırlama linki e-poçtunuza göndərildi!';

  @override
  String get continueAsGuest => 'Qonaq kimi davam edin';

  @override
  String get alreadyHaveAccount => 'Artıq hesabınız var? Daxil olun';

  @override
  String get dontHaveAccount => 'Hesabınız yoxdur? Qeydiyyatdan keçin';

  @override
  String get privacyPolicyNotice =>
      'Davam etməklə Xidmət Şərtlərimiz və Məxfilik Siyasətimizlə razılaşırsınız.';

  @override
  String get guestUser => 'Qonaq İstifadəçi';

  @override
  String get syncedCloudBackup => 'Bulud Sinxronizasiyası';

  @override
  String get syncedCloudBackupDesc =>
      'Qeydlərinizi, sancaqlı ayələrinizi və oxu tarixçənizi bütün cihazlarınızda sinxron saxlayın.';

  @override
  String get alHadith => 'Əl-Hədis';

  @override
  String get hadithCompanion => 'Yoldaş';

  @override
  String get hadithCompanionDesc =>
      'Səhih əl-Buxari, Müslüm və mötəbər hədis topluları.';

  @override
  String get open => 'Aç';

  @override
  String get install => 'Quraşdır';

  @override
  String get companionApps => 'Köməkçi Tətbiqlər';

  @override
  String get hadithCollectionsBrief => 'Buxari, Müslüm və s.';

  @override
  String get explore => 'Kəşf et';

  @override
  String get ourIslamicCompanionApps => 'İslami Köməkçi Tətbiqlərimiz';

  @override
  String get ourIslamicCompanionAppsDesc =>
      'Müsəlman Ümməti üçün tamamilə Allah rizası üçün (Sədəqeyi-Cariyə) 100% pulsuz və reklamsız hazırlanmışdır.';

  @override
  String get reminderRingtone => 'Xatırlatma səsi';

  @override
  String get chooseRingtone => 'Zəng melodiyası seçin';

  @override
  String get chooseRingtoneDescription =>
      'Sistem səslərindən və ya cihaz audio fayllarından seçin';

  @override
  String get defaultSound => 'Tətbiq standartı (notification_sound.wav)';

  @override
  String get systemNotification => 'Sistem standart bildirişi';

  @override
  String get systemAlarm => 'Sistem standart zəngli saatı';

  @override
  String get systemRingtone => 'Sistem telefon zəngi';

  @override
  String get previewSound => 'Səsə qabaqcadan baxış';

  @override
  String get stopPreview => 'Önizləməni dayandırın';

  @override
  String get testNotification => 'Test bildirişi göndərin';

  @override
  String get testNotificationSent =>
      'Test bildirişi göndərildi! Bildirişlərinizi yoxlayın.';

  @override
  String get quickPresets => 'Sürətli seçimlər';

  @override
  String get reminderModeOff => 'Bağlı';

  @override
  String get reminderModeNotification => 'Bildiriş';

  @override
  String get reminderModeAlarm => 'Zəngli saat';

  @override
  String get testAlarm => 'Zəngli saatı sına';

  @override
  String get testAlarmSent => 'Tam ekran zəngli saat testi göndərildi';

  @override
  String get stopAlarm => 'Zəngli saatı saxla';

  @override
  String get snooze => 'Təxirə sal';

  @override
  String get snoozed10Min => '10 dəqiqə təxirə salındı';

  @override
  String get fullScreenAlarmPermission => 'Tam ekran zəngli saat icazəsi';

  @override
  String get fullScreenAlarmPermissionDesc =>
      'Telefon kilitli olduqda zəngli saatın ekranı oyatmasına icazə verin';

  @override
  String get grantPermission => 'İcazə verin';

  @override
  String get adhanSound => 'Həqiqi Azan';

  @override
  String get batteryOptimizationTitle => 'Batareya optimallaşdırma istisnası';

  @override
  String get batteryOptimizationDesc =>
      'Namaz zənglərinin vaxtında çalması üçün tətbiqin arxa fonda işləməsinə icazə verin';

  @override
  String get prayerGuidanceSetupTitle =>
      'Namaz xatırlatmaları bələdçisi və quraşdırma';

  @override
  String get prayerGuidanceSetupDesc =>
      'Oyatma zəngləri, azan səsi və icazələri tənzimləyin';

  @override
  String get neverMissAPrayer => 'Heç bir namazı qaçırmayın';

  @override
  String get prayerGuidanceHeaderDesc =>
      'Azanlı tam ekran zəngləri və ya mülayim bildirişlər arasında seçim edin';

  @override
  String get howRemindersWork => 'Xatırlatmalar necə işləyir';

  @override
  String get fullScreenAlarmModeTitle => 'Tam ekran zəngli saat';

  @override
  String get fullScreenAlarmModeDesc =>
      'Ekranı kilid ekranı üzərində azan və xəttatlıqla oyadır. Sübh namazı üçün idealdır.';

  @override
  String get gentleNotificationModeTitle => 'Mülayim bildiriş';

  @override
  String get gentleNotificationModeDesc =>
      'Xatırlatma səsi olan standart bildiriş. İş saatları üçün idealdır.';

  @override
  String get presetBalanced => 'Balanslı';

  @override
  String get presetBalancedSubtitle =>
      'Sübh zəngli saat ⏰ + Digərləri bildiriş 🔔';

  @override
  String get presetAllAlarms => 'Bütün namazlar zəngli saat';

  @override
  String get presetAllAlarmsSubtitle =>
      'Bütün namazlar üçün tam ekran zəngli saat';

  @override
  String get presetAllNotifications => 'Bütün bildirişlər';

  @override
  String get presetAllNotificationsSubtitle => 'Yalnız mülayim bildirişlər';

  @override
  String get saveAndReturn => 'Saxla və qayıt';

  @override
  String get saveAndGetStarted => 'Saxla və başla';

  @override
  String get granted => 'İcazə verildi';

  @override
  String get requiredPermissions => 'Tələb olunan icazələr';

  @override
  String get skip => 'Keç';

  @override
  String get skipForNow => 'Hələlik keç';

  @override
  String get exactAlarmPermission => 'Dəqiq siqnallar';

  @override
  String get exactAlarmPermissionDesc =>
      'Namaz vaxtlarında dəqiq bildirişləri işə salır';

  @override
  String get appDefaultTone => 'Tətbiqin standart səsi';

  @override
  String get systemAlarmTone => 'Sistem siqnal səsi';

  @override
  String get customCoordinatesOrAddress => 'Xüsusi Koordinatlar / Ünvan';

  @override
  String get customCoordinatesOrAddressDesc =>
      'Ünvan axtarın və ya enlik və uzunluq daxil edin';

  @override
  String get addressOrTownHint => 'Ünvan və ya şəhər adı';

  @override
  String get latitudeRangeLabel => 'Enlik (-90..90)';

  @override
  String get longitudeRangeLabel => 'Uzunluq (-180..180)';

  @override
  String get optionalCityLabelHint => 'İstəyə bağlı şəhər / etiket';

  @override
  String get invalidLatitudeError => 'Enlik -90 ilə 90 arasında olmalıdır';

  @override
  String get invalidLongitudeError => 'Uzunluq -180 ilə 180 arasında olmalıdır';

  @override
  String get lowCompassAccuracyCalibration =>
      'Kompas dəqiqliyi aşağıdır — kalibrləmək üçün telefonu 8 şəklində hərəkət etdirin';

  @override
  String get distanceLabel => 'Məsafə';
}
