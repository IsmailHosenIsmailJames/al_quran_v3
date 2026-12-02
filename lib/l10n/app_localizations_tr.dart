// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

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
    return '$ayahKey için tefsir mevcut değil';
  }

  @override
  String tafsirFoundAt(String anotherAyahLinkKey) {
    return 'Tefsir şu ayette bulunur: $anotherAyahLinkKey';
  }

  @override
  String tafsirJumpTo(String anotherAyahLinkKey) {
    return '$anotherAyahLinkKey\'ye git';
  }

  @override
  String get hizb => 'Hizb';

  @override
  String get juz => 'Cüz';

  @override
  String get page => 'Sayfa';

  @override
  String get ruku => 'Rükû';

  @override
  String get languageSettings => 'Dil Ayarları';

  @override
  String surahAyah(String surahName, String ayahKey) {
    return '$surahName $ayahKey';
  }

  @override
  String ayahsCount(String count) {
    return '$count Ayet';
  }

  @override
  String get saveAndDownload => 'Kaydet ve İndir';

  @override
  String get appSetup => 'App Setup';

  @override
  String get appLanguage => 'Uygulama Dili';

  @override
  String get selectAppLanguage => 'Uygulama dilini seçin...';

  @override
  String get pleaseSelectOne => 'Lütfen birini seçin';

  @override
  String get quranTranslationLanguage => 'Kur\'an Tercüme Dili';

  @override
  String get selectTranslationLanguage => 'Tercüme dilini seçin...';

  @override
  String get quranTranslationBook => 'Kur\'an Tercüme Kitabı';

  @override
  String get selectTranslationBook => 'Tercüme kitabını seçin...';

  @override
  String get quranTafsirLanguage => 'Kur\'an Tefsir Dili';

  @override
  String get selectTafsirLanguage => 'Tefsir dilini seçin...';

  @override
  String get quranTafsirBook => 'Kur\'an Tefsir Kitabı';

  @override
  String get selectTafsirBook => 'Tefsir kitabını seçin...';

  @override
  String get quranScriptAndStyle => 'Kur\'an Yazısı & Stili';

  @override
  String get justAMoment => 'Bir saniye...';

  @override
  String processProgress(String processName, String percentage) {
    return '$processName $percentage';
  }

  @override
  String get success => 'Başarılı';

  @override
  String get retry => 'Tekrar Dene';

  @override
  String get unableToDownloadResources =>
      'Kaynaklar indirilemedi...\nBir şeyler ters gitti';

  @override
  String get downloadingSegmentedQuranRecitation =>
      'Kelime Kelime Kur\'an Tilaveti İndiriliyor';

  @override
  String get processingSegmentedQuranRecitation =>
      'Kelime Kelime Kur\'an Tilaveti İşleniyor';

  @override
  String get footnote => 'Dipnot';

  @override
  String get tafsir => 'Tefsir';

  @override
  String get wordByWord => 'Kelime Kelime';

  @override
  String get pleaseSelectRequiredOption => 'Lütfen gerekli seçeneği seçin';

  @override
  String get rememberHomeTab => 'Ana Sekmeyi Hatırla';

  @override
  String get rememberHomeTabSubtitle =>
      'Uygulama, ana ekranda en son açılan sekmeyi hatırlar.';

  @override
  String get wakeLock => 'Ekranı Açık Tut';

  @override
  String get wakeLockSubtitle =>
      'Okuma sırasında ekranın otomatik olarak kapanmasını engeller.';

  @override
  String get settings => 'Ayarlar';

  @override
  String get appTheme => 'Uygulama Teması';

  @override
  String get quranStyle => 'Kur\'an Stili';

  @override
  String get changeTheme => 'Temayı Değiştir';

  @override
  String get verseCount => 'Ayet Sayısı: ';

  @override
  String get translation => 'Tercüme';

  @override
  String get tafsirNotFound => 'Bulunamadı';

  @override
  String get moreInfo => 'daha fazla bilgi';

  @override
  String get playAudio => 'Ses Çal';

  @override
  String get preview => 'Önizleme';

  @override
  String get loading => 'Yükleniyor...';

  @override
  String get errorFetchingAddress => 'Adres getirilirken hata';

  @override
  String get addressNotAvailable => 'Adres mevcut değil';

  @override
  String get latitude => 'Enlem: ';

  @override
  String get longitude => 'Boylam: ';

  @override
  String get name => 'İsim: ';

  @override
  String get location => 'Konum: ';

  @override
  String get parameters => 'Parametreler: ';

  @override
  String get selectCalculationMethod => 'Hesaplama Yöntemini Seçin';

  @override
  String get shareSelectAyahs => 'Seçili Ayetleri Paylaş';

  @override
  String get selectionEmpty => 'Hiçbir ayet seçilmedi';

  @override
  String get generatingImagePleaseWait =>
      'Görüntü Oluşturuluyor... Lütfen Bekleyin';

  @override
  String get asImage => 'Görüntü Olarak';

  @override
  String get asText => 'Metin Olarak';

  @override
  String get playFromSelectedAyah => 'Seçili Ayetten Çal';

  @override
  String get toTafsir => 'Tefsire Git';

  @override
  String get selectAyah => 'Ayet Seç';

  @override
  String get toAyah => 'Ayet\'e';

  @override
  String get searchForASurah => 'Bir sure ara';

  @override
  String get bugReportTitle => 'Hata Raporu';

  @override
  String get audioCached => 'Ses Önbelleğe Alındı';

  @override
  String get others => 'Diğerleri';

  @override
  String get quranTranslationAyahOneMustEnabled =>
      'Kur\'an|Tercüme|Ayet, Biri Etkin Olmalı';

  @override
  String get quranFontSize => 'Kur\'an Yazı Boyutu';

  @override
  String get quranLineHeight => 'Kur\'an Satır Yüksekliği';

  @override
  String get translationAndTafsirFontSize => 'Tercüme & Tefsir Yazı Boyutu';

  @override
  String get quranAyah => 'Kur\'an Ayeti';

  @override
  String get topToolbar => 'Üst Araç Çubuğu';

  @override
  String get keepOpenWordByWord => 'Kelime Kelime Açık Tut';

  @override
  String get wordByWordHighlight => 'Kelime Kelime Vurgu';

  @override
  String get quranScriptSettings => 'Kur\'an Yazı Ayarları';

  @override
  String surahName(String nameSimple) {
    return '$nameSimple';
  }

  @override
  String get pageNumber => 'Sayfa: ';

  @override
  String get quranResources => 'Kur\'an Kaynakları';

  @override
  String alreadySelected(String name) {
    return '\'$name\' dili zaten seçili.';
  }

  @override
  String get unableToGetCompassData => 'Pusula verisi alınamadı';

  @override
  String get deviceDoesNotHaveSensors => 'Cihazda sensör yok!';

  @override
  String get north => 'K';

  @override
  String get east => 'D';

  @override
  String get south => 'G';

  @override
  String get west => 'B';

  @override
  String get address => 'Adres: ';

  @override
  String get change => 'Değiştir';

  @override
  String get calculationMethod => 'Hesaplama Yöntemi: ';

  @override
  String get downloadPrayerTime => 'Namaz Vakitlerini İndir';

  @override
  String get calculationMethodsListEmpty => 'Hesaplama yöntemleri listesi boş.';

  @override
  String get noCalculationMethodWithLocationData =>
      'Konum verisiyle hiçbir hesaplama yöntemi bulunamadı.';

  @override
  String get prayerSettings => 'Namaz Ayarları';

  @override
  String get reminderSettings => 'Hatırlatma Ayarları';

  @override
  String get adjustReminderTime => 'Hatırlatma Zamanını Ayarla';

  @override
  String get enforceAlarmSound => 'Alarm Sesini Zorla';

  @override
  String get enforceAlarmSoundDescription =>
      'Etkinleştirilirse, bu özellik alarmı burada ayarlanan ses seviyesinde çalar, telefonunuzun sesi düşük olsa bile. Bu, düşük telefon sesi nedeniyle alarmı kaçırmamanızı sağlar.';

  @override
  String get volume => 'Ses Seviyesi';

  @override
  String get atPrayerTime => 'Namaz vaktinde';

  @override
  String minBefore(int minutes) {
    return '$minutes dakika önce';
  }

  @override
  String minAfter(int minutes) {
    return '$minutes dakika sonra';
  }

  @override
  String prayerTimeIsAt(String prayerName, String prayerTime) {
    return '$prayerName vakti $prayerTime\'de';
  }

  @override
  String itsTimeOf(String prayerName) {
    return '$prayerName vakti geldi';
  }

  @override
  String get stopTheAdhan => 'Ezanı Durdur';

  @override
  String dateFoundEmpty(String date) {
    return '$date Boş Bulundu';
  }

  @override
  String get today => 'Bugün';

  @override
  String get left => 'Kalan';

  @override
  String reminderAdded(String prayerName) {
    return '$prayerName için hatırlatma eklendi';
  }

  @override
  String get allowNotificationPermission =>
      'Bu özelliği kullanmak için bildirim iznine izin verin';

  @override
  String reminderRemoved(String prayerName) {
    return '$prayerName için hatırlatma kaldırıldı';
  }

  @override
  String get getPrayerTimesAndQibla => 'Namaz Vakitleri ve Kıble Al';

  @override
  String get getPrayerTimesAndQiblaDescription =>
      'Herhangi Bir Konum İçin Namaz Vakitlerini ve Kıbleyi Hesapla.';

  @override
  String get getFromGPS => 'GPS\'ten Al';

  @override
  String get or => 'Veya';

  @override
  String get selectYourCity => 'Şehrinizi Seçin';

  @override
  String get noteAboutGPS =>
      'Not: GPS kullanmak istemiyorsanız veya güvensiz hissediyorsanız, şehrinizi seçebilirsiniz.';

  @override
  String get downloadingLocationResources => 'Konum kaynakları indiriliyor...';

  @override
  String get somethingWentWrong => 'Bir şeyler ters gitti';

  @override
  String get selectYourCountry => 'Ülkenizi Seçin';

  @override
  String get searchForACountry => 'Bir ülke ara';

  @override
  String get selectYourAdministrator => 'İdari Bölgenizi Seçin';

  @override
  String get searchForAnAdministrator => 'İdari bölge ara';

  @override
  String get searchForACity => 'Bir şehir ara';

  @override
  String get pleaseEnableLocationService =>
      'Lütfen konum servisini etkinleştirin';

  @override
  String get donateUs => 'Bize Bağış Yapın';

  @override
  String get underDevelopment => 'Geliştirme aşamasında';

  @override
  String get versionLoading => 'Yükleniyor...';

  @override
  String get alQuran => 'Kur\'an';

  @override
  String get mainMenu => 'Ana Menü';

  @override
  String get notes => 'Notlar';

  @override
  String get pinned => 'Sabitlenmiş';

  @override
  String get jumpToAyah => 'Ayete Git';

  @override
  String get shareMultipleAyah => 'Birden Fazla Ayeti Paylaş';

  @override
  String get shareThisApp => 'Bu Uygulamayı Paylaş';

  @override
  String get giveRating => 'Puan Ver';

  @override
  String get bugReport => 'Hata Raporu';

  @override
  String get privacyPolicy => 'Gizlilik Politikası';

  @override
  String get aboutTheApp => 'Uygulama Hakkında';

  @override
  String get resetTheApp => 'Uygulamayı Sıfırla';

  @override
  String get resetAppWarningTitle => 'Uygulama Verilerini Sıfırla';

  @override
  String get resetAppWarningMessage =>
      'Uygulamayı sıfırlamak istediğinize emin misiniz? Tüm verileriniz silinecek ve uygulamayı baştan kurmanız gerekecek.';

  @override
  String get cancel => 'İptal';

  @override
  String get reset => 'Sıfırla';

  @override
  String get shareAppSubject => 'Bu Kur\'an Uygulamasını İnceleyin!';

  @override
  String shareAppBody(String appLink) {
    return 'Assalamualaikum! Günlük okuma ve tefekkür için bu Kur\'an uygulamasını inceleyin. Allah\'ın kelamıyla bağlantı kurmanıza yardımcı olur. Buradan indirin: $appLink';
  }

  @override
  String get openDrawerTooltip => 'Çekmeceyi Aç';

  @override
  String get quran => 'Kur\'an';

  @override
  String get prayer => 'Namaz';

  @override
  String get qibla => 'Kıble';

  @override
  String get audio => 'Ses';

  @override
  String get surah => 'Sure';

  @override
  String get pages => 'Sayfalar';

  @override
  String get note => 'Not:';

  @override
  String get linkedAyahs => 'Bağlı Ayetler:';

  @override
  String get emptyNoteCollection =>
      'Bu not koleksiyonu boş.\nBurada görmek için bazı notlar ekleyin.';

  @override
  String get emptyPinnedCollection =>
      'Bu koleksiyona henüz ayet sabitlenmemiş.\nGörmek için ayetleri sabitleyin.';

  @override
  String get noContentAvailable => 'İçerik mevcut değil.';

  @override
  String failedToLoadCollections(String error) {
    return 'Koleksiyonlar yüklenemedi: $error';
  }

  @override
  String searchByCollectionName(String collectionType) {
    return '$collectionType Adına Göre Ara...';
  }

  @override
  String get sortBy => 'Sırala';

  @override
  String noCollectionAddedYet(String collectionType) {
    return 'Henüz $collectionType eklenmemiş';
  }

  @override
  String pinnedItemsCount(int count) {
    return '$count sabitlenmiş öğe';
  }

  @override
  String notesCount(int count) {
    return '$count not';
  }

  @override
  String get emptyNameNotAllowed => 'Boş isim izin verilmez';

  @override
  String updatedTo(String collectionName) {
    return '$collectionName\'e güncellendi';
  }

  @override
  String get changeName => 'İsmi Değiştir';

  @override
  String get changeColor => 'Rengi Değiştir';

  @override
  String get colorUpdated => 'Renk güncellendi';

  @override
  String collectionDeleted(String collectionName) {
    return '$collectionName Silindi';
  }

  @override
  String get delete => 'Sil';

  @override
  String get save => 'Kaydet';

  @override
  String get collectionNameCannotBeEmpty => 'Koleksiyon adı boş olamaz.';

  @override
  String get addedNewCollection => 'Yeni Koleksiyon Eklendi';

  @override
  String ayahCount(int count) {
    return '$count Ayet';
  }

  @override
  String get byNameAtoZ => 'İsime Göre A-Z';

  @override
  String get byNameZtoA => 'İsime Göre Z-A';

  @override
  String get byElementNumberAscending => 'Öğe Numarasına Göre Artan';

  @override
  String get byElementNumberDescending => 'Öğe Numarasına Göre Azalan';

  @override
  String get byUpdateDateAscending => 'Güncelleme Tarihine Göre Artan';

  @override
  String get byUpdateDateDescending => 'Güncelleme Tarihine Göre Azalan';

  @override
  String get byCreateDateAscending => 'Oluşturma Tarihine Göre Artan';

  @override
  String get byCreateDateDescending => 'Oluşturma Tarihine Göre Azalan';

  @override
  String get translationNotFound => 'Tercüme Bulunamadı';

  @override
  String get translationTitle => 'Tercüme:';

  @override
  String get footNoteTitle => 'Dipnot:';

  @override
  String get wordByWordTranslation => 'Kelime Kelime Tercüme:';

  @override
  String get tafsirButton => 'Tefsir';

  @override
  String get shareButton => 'Paylaş';

  @override
  String get addNoteButton => 'Not Ekle';

  @override
  String get pinToCollectionButton => 'Koleksiyona Sabitle';

  @override
  String get shareAsText => 'Metin Olarak Paylaş';

  @override
  String get copiedWithTafsir => 'Tefsirle Kopyalandı';

  @override
  String get shareAsImage => 'Görüntü Olarak Paylaş';

  @override
  String get shareWithTafsir => 'Tefsirle Paylaş';

  @override
  String get notFound => 'Bulunamadı';

  @override
  String get noteContentCannotBeEmpty => 'Not içeriği boş olamaz.';

  @override
  String get noteSavedSuccessfully => 'Not başarıyla kaydedildi!';

  @override
  String get selectCollections => 'Koleksiyonları Seç';

  @override
  String get addNote => 'Not Ekle';

  @override
  String get writeCollectionName => 'Koleksiyon adını yazın...';

  @override
  String get noCollectionsYetAddANewOne =>
      'Henüz koleksiyon yok. Yeni bir tane ekleyin!';

  @override
  String get pleaseWriteYourNoteFirst => 'Lütfen önce notunuzu yazın.';

  @override
  String get noCollectionSelected => 'Koleksiyon seçilmedi';

  @override
  String get saveNote => 'Notu Kaydet';

  @override
  String get nextSelectCollections => 'Sonraki: Koleksiyonları Seç';

  @override
  String get addToPinned => 'Sabitlenmişlere Ekle';

  @override
  String get pinnedSavedSuccessfully => 'Sabitleme başarıyla kaydedildi!';

  @override
  String get savePinned => 'Sabitlemeyi Kaydet';

  @override
  String get closeAudioController => 'Ses Denetleyicisini Kapat';

  @override
  String get previous => 'Önceki';

  @override
  String get rewind => 'Geri Sar';

  @override
  String get fastForward => 'İleri Sar';

  @override
  String get playNextAyah => 'Sonraki Ayeti Çal';

  @override
  String get repeat => 'Tekrarla';

  @override
  String get playAsPlaylist => 'Çalma Listesi Olarak Çal';

  @override
  String style(String style) {
    return 'Stil: $style';
  }

  @override
  String get stopAndClose => 'Durdur & Kapat';

  @override
  String get play => 'Çal';

  @override
  String get pause => 'Duraklat';

  @override
  String get selectReciter => 'Okuyucu Seç';

  @override
  String source(String source) {
    return 'Kaynak: $source';
  }

  @override
  String get newText => 'Yeni';

  @override
  String get more => 'Daha Fazla: ';

  @override
  String get cacheNotFound => 'Önbellek Bulunamadı';

  @override
  String get cacheSize => 'Önbellek Boyutu';

  @override
  String error(String error) {
    return 'Hata: $error';
  }

  @override
  String get clean => 'Temizle';

  @override
  String get lastModified => 'Son Değiştirme';

  @override
  String get oneYearAgo => '1 Yıl önce';

  @override
  String monthsAgo(String number) {
    return '$number Ay önce';
  }

  @override
  String weeksAgo(String number) {
    return '$number Hafta önce';
  }

  @override
  String daysAgo(String number) {
    return '$number Gün önce';
  }

  @override
  String hoursAgo(int hour) {
    return '$hour Saat önce';
  }

  @override
  String get aboutAlQuran => 'Kur\'an Hakkında';

  @override
  String get appFullName => 'Kur\'an (Tefsir, Namaz, Kıble, Ses)';

  @override
  String get appDescription =>
      'Android, iOS, MacOS, Web, Linux ve Windows için kapsamlı bir İslami uygulama. Kur\'an okuma, tefsir ve birden fazla tercüme (kelime kelime dahil), dünya çapında namaz vakitleri, kıble pusulası ve senkronize kelime kelime sesli okuma sunar.';

  @override
  String get dataSourcesNote =>
      'Not: Kur\'an metinleri, tefsir, tercümeler ve ses kaynakları Quran.com, Everyayah.com ve diğer doğrulanmış açık kaynaklardan alınmıştır.';

  @override
  String get adFreePromise =>
      'Bu uygulama Allah\'ın rızasını kazanmak için yapılmıştır. Bu yüzden tamamen Reklamsızdır ve her zaman öyle kalacaktır.';

  @override
  String get coreFeatures => 'Temel Özellikler';

  @override
  String get coreFeaturesDescription =>
      'Al Quran v3\'ü günlük İslami uygulamalarınız için vazgeçilmez bir araç yapan ana işlevleri keşfedin:';

  @override
  String get prayerTimesTitle => 'Namaz Vakitleri & Uyarılar';

  @override
  String get prayerTimesDescription =>
      'Dünya çapında herhangi bir konum için doğru namaz vakitleri, çeşitli hesaplama yöntemleri kullanarak. Ezan bildirimleriyle hatırlatmalar ayarlayın.';

  @override
  String get qiblaDirectionTitle => 'Kıble Yönü';

  @override
  String get qiblaDirectionDescription =>
      'Net ve doğru bir pusula görünümüyle kıble yönünü kolayca bulun.';

  @override
  String get translationTafsirTitle => 'Kur\'an Tercüme & Tefsir';

  @override
  String get translationTafsirDescription =>
      '69 dilde 120+ tercüme kitabı (kelime kelime dahil) ve 30+ tefsir kitabı erişimi.';

  @override
  String get wordByWordAudioTitle => 'Kelime Kelime Ses & Vurgulama';

  @override
  String get wordByWordAudioDescription =>
      'Senkronize kelime kelime sesli okuma ve vurgulamayla sürükleyici bir öğrenme deneyimi için takip edin.';

  @override
  String get ayahAudioRecitationTitle => 'Ayet Sesli Okuma';

  @override
  String get ayahAudioRecitationDescription =>
      '40+ ünlü okuyucudan tam ayet okumalarını dinleyin.';

  @override
  String get notesCloudBackupTitle => 'Notlar ve Bulut Yedekleme';

  @override
  String get notesCloudBackupDescription =>
      'Kişisel notlar ve yansımalar kaydedin, buluta güvenli bir şekilde yedeklenir (geliştirme aşamasında/yakında).';

  @override
  String get crossPlatformSupportTitle => 'Çoklu Platform Desteği';

  @override
  String get crossPlatformSupportDescription =>
      'Android, Web, Linux ve Windows\'ta desteklenir.';

  @override
  String get backgroundAudioPlaybackTitle => 'Arka Plan Ses Çalma';

  @override
  String get backgroundAudioPlaybackDescription =>
      'Uygulama arka planda olsa bile Kur\'an okumasına devam edin.';

  @override
  String get audioDataCachingTitle => 'Ses & Veri Önbellekleme';

  @override
  String get audioDataCachingDescription =>
      'Sağlam ses ve Kur\'an veri önbelleklemesiyle geliştirilmiş oynatma ve çevrimdışı yetenekler.';

  @override
  String get minimalisticInterfaceTitle => 'Minimalist & Temiz Arayüz';

  @override
  String get minimalisticInterfaceDescription =>
      'Kullanıcı deneyimine ve okunabilirliğe odaklanan kolay gezinme arayüzü.';

  @override
  String get optimizedPerformanceTitle => 'Optimize Edilmiş Performans & Boyut';

  @override
  String get optimizedPerformanceDescription =>
      'Özellik dolu bir uygulama, hafif ve performant olacak şekilde tasarlandı.';

  @override
  String get languageSupport => 'Dil Desteği';

  @override
  String get languageSupportDescription =>
      'Bu uygulama küresel bir kitleye erişilebilir olacak şekilde tasarlandı ve şu dilleri destekliyor (ve daha fazlası sürekli ekleniyor):';

  @override
  String get technologyAndResources => 'Teknoloji & Kaynaklar';

  @override
  String get technologyAndResourcesDescription =>
      'Bu uygulama son teknoloji ve güvenilir kaynaklar kullanılarak yapıldı:';

  @override
  String get flutterFrameworkTitle => 'Flutter Çerçevesi';

  @override
  String get flutterFrameworkDescription =>
      'Tek bir kod tabanından güzel, yerel derlenmiş, çoklu platform deneyimi için Flutter ile yapıldı.';

  @override
  String get advancedAudioEngineTitle => 'Gelişmiş Ses Motoru';

  @override
  String get advancedAudioEngineDescription =>
      'Sağlam ses çalma ve kontrol için `just_audio` ve `just_audio_background` Flutter paketleri tarafından desteklenir.';

  @override
  String get reliableQuranDataTitle => 'Güvenilir Kur\'an Verileri';

  @override
  String get reliableQuranDataDescription =>
      'Kur\'an metinleri, tercümeler, tefsirler ve sesler, Quran.com & Everyayah.com gibi doğrulanmış açık API\'ler ve veritabanlarından alınır.';

  @override
  String get prayerTimeEngineTitle => 'Namaz Vakti Motoru';

  @override
  String get prayerTimeEngineDescription =>
      'Doğru namaz vakitleri için yerleşik hesaplama yöntemleri kullanır. Bildirimler `flutter_local_notifications` ve arka plan görevleri tarafından yönetilir.';

  @override
  String get crossPlatformSupport => 'Çoklu Platform Desteği';

  @override
  String get crossPlatformSupportDescription2 =>
      'Çeşitli platformlarda kesintisiz erişimin keyfini çıkarın:';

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
  String get ourLifetimePromise => 'Ömür Boyu Taahhüdümüz';

  @override
  String get lifetimePromiseDescription =>
      'İnşallah, ömrüm yettiğince bu uygulamaya sürekli destek ve geliştirme sağlayacağıma şahsen söz veriyorum. Amacım, bu uygulamanın ümmet için nesiller boyu faydalı bir kaynak olarak kalmasıdır.';

  @override
  String get fajr => 'Sabah';

  @override
  String get sunrise => 'Gündoğumu';

  @override
  String get noon => 'Öğle';

  @override
  String get dhuhr => 'Öğle';

  @override
  String get asr => 'İkindi';

  @override
  String get sunset => 'Gün batımı';

  @override
  String get maghrib => 'Akşam';

  @override
  String get isha => 'Yatsı';

  @override
  String get midnight => 'Gece Yarısı';

  @override
  String get alarm => 'Alarm';

  @override
  String get notification => 'Bildirim';

  @override
  String formattedAddress(
    String subAdministrativeArea,
    String administrativeArea,
    String country,
  ) {
    return '$subAdministrativeArea, $administrativeArea, $country';
  }

  @override
  String get quranScriptTajweed => 'Tecvid';

  @override
  String get quranScriptUthmani => 'Osmanlı';

  @override
  String get quranScriptIndopak => 'Indopak';

  @override
  String get sajdaAyah => 'Secde Ayeti';

  @override
  String get required => 'Gerekli';

  @override
  String get optional => 'İsteğe Bağlı';

  @override
  String get notificationScheduleWarning =>
      'Not: Zamanlanmış Bildirim veya Hatırlatma, telefonunuzun OS arka plan işlem kısıtlamaları nedeniyle kaçırılabilir. Örneğin: Vivo\'nun Origin OS, Samsung\'un One UI, Oppo\'nun ColorOS vb. bazen zamanlanmış Bildirim veya Hatırlatmayı öldürür. Lütfen OS ayarlarınızı kontrol edin ve uygulamayı arka plan işleminden kısıtlamayın.';

  @override
  String get scrollWithRecitation => 'Okumayla Kaydır';

  @override
  String get quickAccess => 'Hızlı Erişim';

  @override
  String get initiallyScrollAyah => 'Başlangıçta ayete kaydır';

  @override
  String get tajweedGuide => 'Tecvid Rehberi';

  @override
  String get scrollWithRecitationDesc =>
      'Etkinleştirildiğinde, Kur\'an ayeti sesli okumayla senkronize olarak otomatik kayar.';

  @override
  String get configuration => 'Yapılandırma';

  @override
  String get restoreFromBackup => 'Yedekten Geri Yükle';

  @override
  String get history => 'Geçmiş';

  @override
  String get search => 'Ara';

  @override
  String get useAudioStream => 'Ses Akışı Kullan';

  @override
  String get useAudioStreamDesc =>
      'Sesleri indirmek yerine doğrudan internetten akıt.';

  @override
  String get notUseAudioStreamDesc =>
      'Çevrimdışı kullanım için ses indir ve veri tüketimini azalt.';

  @override
  String get audioSettings => 'Ses Ayarları';

  @override
  String get playbackSpeed => 'Çalma Hızı';

  @override
  String get playbackSpeedDesc => 'Kur\'an Okuma hızını ayarla.';

  @override
  String get waitForCurrentDownloadToFinish =>
      'Lütfen mevcut indirmenin bitmesini bekleyin.';

  @override
  String get areYouSure => 'Emin misiniz?';

  @override
  String get checkYourInternetConnection =>
      'İnternet bağlantınızı kontrol edin.';

  @override
  String audioDownloadAlert(int requiredDownload, int totalVersesCount) {
    return '$totalVersesCount ayetten $requiredDownload indirilmesi gerekiyor.';
  }

  @override
  String get download => 'İndir';

  @override
  String get audioDownload => 'Ses İndirme';

  @override
  String get am => 'ÖÖ';

  @override
  String get pm => 'ÖS';

  @override
  String get optimizingQuranScript => 'Kur\'an Yazısını Optimize Ediliyor';

  @override
  String get supportOnGithub => 'GitHub\'da Destekleyin';

  @override
  String get forbiddenSalatTimes => 'Kerahat Vakitleri';

  @override
  String get prayerTimes => 'Namaz Vakitleri';

  @override
  String get hanafi => 'Hanefi';

  @override
  String get shafie => 'Şafii';

  @override
  String get suhurEnd => 'Sahur Bitişi';

  @override
  String get iftarStart => 'İftar Vakti';

  @override
  String get tahajjudStart => 'Teheccüd Başlangıcı';

  @override
  String get tahajjud => 'Teheccüd';

  @override
  String get dhuha => 'Kuşluk';

  @override
  String get indopakFont => 'İndopak Yazı Tipi';

  @override
  String get uthmaniFont => 'Osmani Yazı Tipi';

  @override
  String get close => 'Kapat';

  @override
  String get goToSettings => 'Ayarlara Git';

  @override
  String get scriptSettingsUpdated => 'Yazı Ayarları Güncellendi';

  @override
  String get scriptSettingsUpdatedDescription =>
      'Yazı seçeneklerimizi basitleştirdik ve daha fazla yazı tipi ekledik.';

  @override
  String get enterPageNumber => '1 ile 604 arasında bir sayfa numarası girin';

  @override
  String get deleteMushafData => 'Mushaf Verilerini Sil';

  @override
  String get deleteMushafDataDescription =>
      'Tüm Mushaf verilerini silmek istediğinizden emin misiniz?';

  @override
  String get invalidPage => 'Geçersiz sayfa (1-604)';

  @override
  String get goToPage => 'Sayfaya Git';

  @override
  String get resources => 'Kaynaklar';

  @override
  String get mushaf => 'Mushaf';

  @override
  String get circleJojomInQuranScript => 'Kur\'an Hattında Yuvarlak Cezm/Sükun';

  @override
  String get copy => 'Kopyala';

  @override
  String get share => 'Paylaş';

  @override
  String get warningMessageOnIndopakTajweedEnable =>
      'Bazı yazı tiplerinde Indopak tecvid renginde bazı oluşturma sorunları bulduk. Bu nedenle, betik renk oluşturmada tutarsızlık görebilirsiniz. Indopak\'ta tecvid uygulamak istediğinizden emin misiniz?';

  @override
  String get apply => 'Uygula';

  @override
  String get warning => 'Uyarı';

  @override
  String get hijri => 'Hicri';

  @override
  String get gregorian => 'Miladi';

  @override
  String get prayerTimesCalender => 'Namaz Vakitleri Takvimi';

  @override
  String get allowLocation => 'Konuma İzin Ver';

  @override
  String get allowLocationDescription =>
      'Namaz vakitlerini otomatik günceller.';

  @override
  String get manualLocation => 'Manuel Konum';

  @override
  String get manualLocationDescription =>
      'Ülke ve şehri manuel seçin. Şehir değiştirirseniz konumu güncellemeniz gerekir.';

  @override
  String get selectLocation => 'Konum Seçin';

  @override
  String get selectCountry => 'Ülke Seçin';

  @override
  String get selectCity => 'Şehir Seçin';

  @override
  String get sunRising => 'Güneşin Doğuşu';

  @override
  String get sunSetting => 'Güneşin Batışı';

  @override
  String get sunTopOfTheHead => 'Güneşin Tepede Olması';

  @override
  String get salatTime => 'Namaz Vakti';

  @override
  String get forbiddenSalatTime => 'Kerahat Vakti';

  @override
  String get translationDatabase => 'Meal Veritabanı';

  @override
  String get translationDatabaseSubtitle => 'Seçilen meal metni indiriliyor';

  @override
  String get tafsirCommentary => 'Tefsir Açıklaması';

  @override
  String get tafsirCommentarySubtitle => 'Tefsir kaynakları hazırlanıyor';

  @override
  String get wordByWordAnalysis => 'Kelime Kelime Tahlil';

  @override
  String get wordByWordAnalysisSubtitle => 'Kelime kelime anlam hazırlanıyor';

  @override
  String get audioRecitationSegments => 'Sesli Tilavet Segmentleri';

  @override
  String get audioRecitationSegmentsSubtitle =>
      'Ayet zamanlama segmentleri ayarlanıyor';

  @override
  String get locationQiblaMetadata => 'Konum ve Kıble Verileri';

  @override
  String get locationQiblaMetadataSubtitle =>
      'Küresel şehir konum verileri indiriliyor';

  @override
  String get preparingResources => 'Kaynaklar hazırlanıyor...';

  @override
  String get setupCompletedOpeningQuran =>
      'Kurulum tamamlandı! Kur\'an-ı Kerim açılıyor...';

  @override
  String get unexpectedErrorSetup =>
      'Kurulum sırasında beklenmeyen bir hata oluştu.';

  @override
  String get heading => 'Pusula Yönü';

  @override
  String get alignedWithKaaba => 'Kabe ile Hizalandı';

  @override
  String turnRight(Object degrees) {
    return '$degrees° Sağa Dönün';
  }

  @override
  String turnLeft(Object degrees) {
    return '$degrees° Sola Dönün';
  }

  @override
  String get streamingAndNetwork => 'Akış ve Ağ';

  @override
  String get next => 'Sonraki';

  @override
  String get now => 'Şimdi';

  @override
  String get current => 'Mevcut';

  @override
  String get active => 'Aktif';

  @override
  String get activeNow => 'Şimdi Aktif';

  @override
  String get hours => 'Saat';

  @override
  String get minutes => 'Dakika';

  @override
  String get seconds => 'Saniye';

  @override
  String get fastingAndVoluntaryTimes => 'Oruç ve Nafile Vakitleri';

  @override
  String get imsak => 'İmsak';

  @override
  String get ishraqAndDuha => 'İşrak ve Duha';

  @override
  String get lastThirdOfNight => 'Gecenin Son Üçte Biri';

  @override
  String get awqatAlNahy => 'Kerahat Vakitleri';

  @override
  String get forbiddenSunriseDescription =>
      'Güneşin doğuşundan bir mızrak boyu yükselmesine kadar (~15 dk)';

  @override
  String get forbiddenNoonDescription =>
      'Güneş tam tepedeyken zeval vaktine kadar (~8 dk)';

  @override
  String get forbiddenSunsetDescription =>
      'Güneşin sararmasından batışına kadar (~15 dk)';

  @override
  String get forbiddenTimesHadith =>
      'Sahih-i Müslim\'de (832) Ukbe b. Âmir\'den rivayet edildiğine göre:\n\n\"Resûlullah (s.a.v.) bize üç vakitte namaz kılmayı veya ölülerimizi defnetmeyi yasakladı:\n1. Güneş doğmaya başladığında yükselene kadar.\n2. Öğle vakti güneş tam tepedeyken batıya meyletmesine kadar.\n3. Güneş batmaya yüz tuttuğunda batana kadar.\"';

  @override
  String get readMoreOnIslamQA => 'IslamQA\'da Tam Fetvayı Oku';

  @override
  String get asrJurisprudence => 'İkindi Vakti Mezhebi';

  @override
  String get shafieDescription => 'Cumhur (Şafii, Maliki, Hanbeli)';

  @override
  String get hanafiDescription => 'Hanefi Mezhebi';

  @override
  String get shafieShadow => 'Standart (Gölge 1 katı)';

  @override
  String get hanafiShadow => 'Hanefi (Gölge 2 katı)';

  @override
  String get calculationAndJurisprudence => 'Hesaplama ve Fıkıh';

  @override
  String get notificationsAndAudio => 'Bildirimler ve Ses';

  @override
  String get enablePrayerReminders => 'Namaz Hatırlatıcılarını Aç';

  @override
  String get enablePrayerRemindersDescription =>
      'Gelecek tüm namaz vakitleri için bildirim uyarısı alın.';

  @override
  String get adjustReminderTimingDescription =>
      'Namaz vaktinden önce/sonra hatırlatma dakikası ayarlayın (+/- dk).';

  @override
  String get exactTime => 'Tam Vakti';

  @override
  String actualTime(String time) {
    return 'Gerçek Vakit: $time';
  }

  @override
  String get jumpToToday => 'Bugüne Git';

  @override
  String get dateAndHijri => 'Tarih / Hicri';

  @override
  String get selectedLocation => 'Seçilen Konum';

  @override
  String nextPrayerLabel(String prayerName) {
    return 'Sonraki: $prayerName';
  }

  @override
  String currentPrayerLabel(String prayerName) {
    return 'Şimdi: $prayerName';
  }

  @override
  String startsAt(String prayerName, String time) {
    return '$prayerName $time vaktinde başlar';
  }

  @override
  String get continueReading => 'Okumaya Devam Et';

  @override
  String get lastRead => 'Son Okunan';

  @override
  String get resume => 'Devam Et';

  @override
  String get startReading => 'Okumaya Başla';

  @override
  String get verses => 'Ayet';

  @override
  String get ayah => 'Ayet';

  @override
  String get edit => 'Düzenle';

  @override
  String get searchAll => 'Tümü';

  @override
  String get searchArabic => 'Arapça';

  @override
  String get searchQuranHint => 'Kur\'an, Sure, 2:255, Meal ara...';

  @override
  String get searchFiltersAndOptions => 'Arama Filtreleri ve Seçenekleri';

  @override
  String get exactPhrase => 'Tam İfade';

  @override
  String surahsFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString Sure bulundu',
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
      other: '$countString Ayet bulundu',
    );
    return '$_temp0';
  }

  @override
  String noMatchingSurahs(String query) {
    return '\"$query\" ile eşleşen sure bulunamadı';
  }

  @override
  String get noResultsFound => 'Sonuç bulunamadı';

  @override
  String get trySearchingFor =>
      'Bir sure adı, ayet numarası (örn. 2:255) veya konuları aramayı deneyin';

  @override
  String allSurahsCount(int count) {
    return 'Tüm Sureler ($count)';
  }

  @override
  String activeShortcutsCount(int count) {
    return 'Aktif Kısayollar ($count)';
  }

  @override
  String get noActiveShortcuts => 'Aktif kısayol bulunamadı';

  @override
  String get customize => 'Özelleştir';

  @override
  String get bismillahPreview => 'Besmele Önizleme';

  @override
  String get tajweedRules => 'Tecvid Kuralları';

  @override
  String get makki => 'Mekkî';

  @override
  String get madani => 'Medenî';

  @override
  String get exactPhraseMatch => 'Tam İfade Eşleşmesi';

  @override
  String get matchExactWordsDesc =>
      'Kelimeleri ardışık sırada tam olarak eşleştir';

  @override
  String get filterBySurah => 'Sureye Göre Filtrele';

  @override
  String get all114SurahsEntireQuran => 'Tüm 114 Sure (Tüm Kur\'an)';

  @override
  String get revelationType => 'İniş Yeri';

  @override
  String get searchInTranslations => 'Meallerde Ara';

  @override
  String get searchInTafsirs => 'Tefsirlerde Ara';

  @override
  String activeCount(int selected, int total) {
    return '$selected/$total aktif';
  }

  @override
  String get recentSearches => 'Son Aramalar';

  @override
  String get clearAll => 'Tümünü Temizle';

  @override
  String get searchGuideTitle => 'Kur\'an-ı Kerim\'de Ara';

  @override
  String get searchGuideDescription =>
      'Sure adı, ayet numarası (örn. 2:255) veya meal ve tefsirlerdeki kelimelerle arayın.';

  @override
  String get madani15Line => '15 Satır Medine';

  @override
  String get totalPagesCount => '604 Sayfa';

  @override
  String get wordAudio => 'Kelime Sesi';

  @override
  String get offlineReady => 'Çevrimdışı Hazır';

  @override
  String get vectorFonts => 'Vektör Yazı Tipleri';

  @override
  String get madaniMushafLayout => 'Medine Mushaf Düzeni';

  @override
  String get kfgqpcDescription => 'Kral Fehd Kur\'an Basım Kompleksi (V4)';

  @override
  String get downloadingMushafPackage => 'Mushaf Paketi İndiriliyor...';

  @override
  String get extractingAndInstallingData =>
      'Veriler Çıkarılıyor ve Kuruluyor...';

  @override
  String get settingUpOfflinePages => 'Çevrimdışı sayfalar ayarlanıyor...';

  @override
  String get fetchingLayoutArchive => 'Düzen arşivi alınıyor...';

  @override
  String get keepAppOpenDuringDownload =>
      'Lütfen indirme tamamlanana kadar uygulamayı açık tutun.';

  @override
  String get downloadFailed => 'İndirme Başarısız';

  @override
  String get retryDownload => 'İndirmeyi Tekrar Dene';

  @override
  String get packageSize => 'Paket Boyutu';

  @override
  String get loadingMushafPage => 'Mushaf Sayfası Yükleniyor...';

  @override
  String get quickPageJump => 'Hızlı Sayfa Geçişi';

  @override
  String get searchSurahHint => 'Sureyi isim veya numara ile ara...';

  @override
  String get fullscreen => 'Tam Ekran';

  @override
  String get back => 'Geri';

  @override
  String get script => 'Yazı';

  @override
  String get muted => 'Sessiz';

  @override
  String get alerts => 'Uyarılar';

  @override
  String get off => 'Kapalı';

  @override
  String get on => 'Açık';

  @override
  String get homeAndLockWidgets => 'Ana Ekran ve Kilit Ekranı Araçları';

  @override
  String get glanceableWidgets => 'Hızlı Bakış Araçları';

  @override
  String get glanceableWidgetsDesc =>
      'Ana ekranınızda ve kilit ekranınızda günlük ayetleri ve namaz vakitlerini görüntüleyin.';

  @override
  String get ayahWidgetDisplayMode => 'Ayet Widget Görüntüleme Modu';

  @override
  String get dailyInspiringAyah => 'Günlük İlham Veren Ayet (Seçilmiş)';

  @override
  String get dailyInspiringAyahDesc =>
      '365\'ten fazla seçilmiş ayetle her gün gece yarısı değişir.';

  @override
  String get lastReadAyah => 'Son Okunan Ayet';

  @override
  String get lastReadAyahDesc =>
      'Tek dokunuşla hemen devam etmek için son okuma konumunuzla senkronize olur.';

  @override
  String get pinnedCustomVerse => 'Sabitlenmiş Özel Ayet';

  @override
  String get randomDailyAyah => 'Rastgele Günlük Ayet';

  @override
  String get randomDailyAyahDesc =>
      'Taze bir tefekkür için her gün rastgele bir ayet seçer.';

  @override
  String get updateAllWidgetsNow => 'Tüm Widget\'ları Şimdi Güncelle';

  @override
  String get widgetsUpdatedSuccessfully => 'Widget\'lar başarıyla güncellendi!';

  @override
  String get ayahPinnedToWidgets =>
      'Ayet Ana Ekran ve Kilit Ekranı Araçlarına sabitlendi!';

  @override
  String get pinToWidgets => 'Widget\'lara Sabitle';

  @override
  String get selectPinnedAyah => 'Sabitlenecek Ayeti Seçin';

  @override
  String get saveAndApplyToWidget => 'Kaydet ve Widget\'a Uygula';

  @override
  String get howToAddWidgets => 'Widget Nasıl Eklenir';

  @override
  String get customizeWidgetAyahAndPrayers =>
      'Widget Ayet ve Namaz Vakitlerini Özelleştirin';

  @override
  String get customizeWidgetAyahAndPrayersDesc =>
      'Günlük seçilmiş, son okunan veya özel sabitlenmiş ayetler arasından seçim yapın';

  @override
  String get accountAndSync => 'Hesap ve Bulut Senkronizasyonu';

  @override
  String get signIn => 'Giriş Yap';

  @override
  String get signUp => 'Hesap Oluştur';

  @override
  String get signOut => 'Çıkış Yap';

  @override
  String get deleteAccount => 'Hesabı ve Verileri Sil';

  @override
  String get deleteAccountTitle => 'Hesap Silinsin mi?';

  @override
  String get deleteAccountWarning =>
      'Bu işlem hesabınızı ve buluttaki tüm senkronize notlarınızı, yer imlerinizi ve okuma geçmişinizi kalıcı olarak silecektir. Bu işlem geri alınamaz.';

  @override
  String get deleteAccountConfirm => 'Evet, Her Şeyi Sil';

  @override
  String get syncNow => 'Şimdi Senkronize Et';

  @override
  String get syncing => 'Senkronize ediliyor...';

  @override
  String get syncSuccess => 'Veriler başarıyla senkronize edildi!';

  @override
  String get syncFailed =>
      'Senkronizasyon başarısız oldu. Lütfen internet bağlantınızı kontrol edin.';

  @override
  String get googleSignIn => 'Google ile Devam Et';

  @override
  String get email => 'E-posta Adresi';

  @override
  String get password => 'Şifre';

  @override
  String get fullName => 'Tam İsim';

  @override
  String get forgotPassword => 'Şifrenizi mi unuttunuz?';

  @override
  String get sendResetLink => 'Sıfırlama Bağlantısı Gönder';

  @override
  String get resetPasswordEmailSent =>
      'Şifre sıfırlama bağlantısı e-postanıza gönderildi!';

  @override
  String get continueAsGuest => 'Misafir Olarak Devam Et';

  @override
  String get alreadyHaveAccount => 'Zaten bir hesabınız var mı? Giriş Yap';

  @override
  String get dontHaveAccount => 'Hesabınız yok mu? Kaydolun';

  @override
  String get privacyPolicyNotice =>
      'Devam ederek Hizmet Şartlarımızı ve Gizlilik Politikamızı kabul etmiş olursunuz.';

  @override
  String get guestUser => 'Misafir Kullanıcı';

  @override
  String get syncedCloudBackup => 'Bulut Senkronizasyonu';

  @override
  String get syncedCloudBackupDesc =>
      'Notlarınızı, yer imlerinizi ve okuma geçmişinizi tüm cihazlarınızda senkronize tutun.';

  @override
  String get alHadith => 'Hadis-i Şerif';

  @override
  String get hadithCompanion => 'Yoldaş';

  @override
  String get hadithCompanionDesc =>
      'Sahih-i Buhari, Müslim ve sahih hadis külliyatı.';

  @override
  String get open => 'Aç';

  @override
  String get install => 'Yükle';

  @override
  String get companionApps => 'Kardeş Uygulamalar';

  @override
  String get hadithCollectionsBrief => 'Buhari, Müslim ve fazlası';

  @override
  String get explore => 'Keşfet';

  @override
  String get ourIslamicCompanionApps => 'İslami Kardeş Uygulamalarımız';

  @override
  String get ourIslamicCompanionAppsDesc =>
      'Müslüman Ümmeti için tamamen Allah rızası için (Sadaka-i Cariye) %100 ücretsiz ve reklamsız olarak geliştirilmiştir.';

  @override
  String get reminderRingtone => 'Hatırlatıcı Sesi';

  @override
  String get chooseRingtone => 'Zil Sesi Seç';

  @override
  String get chooseRingtoneDescription =>
      'Sistem seslerinden veya cihaz seslerinden seçin';

  @override
  String get defaultSound => 'Uygulama Varsayılanı (notification_sound.wav)';

  @override
  String get systemNotification => 'Sistem Varsayılan Bildirimi';

  @override
  String get systemAlarm => 'Sistem Varsayılan Alarmı';

  @override
  String get systemRingtone => 'Sistem Telefon Zil Sesi';

  @override
  String get previewSound => 'Sesi Önizle';

  @override
  String get stopPreview => 'Önizlemeyi Durdur';

  @override
  String get testNotification => 'Test Bildirimi Gönder';

  @override
  String get testNotificationSent =>
      'Test bildirimi gönderildi! Bildirimlerinizi kontrol edin.';

  @override
  String get quickPresets => 'Hızlı Önayarlar';

  @override
  String get reminderModeOff => 'Kapalı';

  @override
  String get reminderModeNotification => 'Bildirim';

  @override
  String get reminderModeAlarm => 'Alarm';

  @override
  String get testAlarm => 'Alarmı Test Et';

  @override
  String get testAlarmSent => 'Tam ekran alarm testi gönderildi';

  @override
  String get stopAlarm => 'Alarmı Durdur';

  @override
  String get snooze => 'Ertele';

  @override
  String get snoozed10Min => '10 dakika ertelendi';

  @override
  String get fullScreenAlarmPermission => 'Tam Ekran Alarm İzni';

  @override
  String get fullScreenAlarmPermissionDesc =>
      'Telefon kilitliyken alarmların ekranı uyandırmasına izin verin';

  @override
  String get grantPermission => 'İzin Ver';

  @override
  String get adhanSound => 'Özgün Ezan';

  @override
  String get batteryOptimizationTitle => 'Pil Optimizasyonu Muafiyeti';

  @override
  String get batteryOptimizationDesc =>
      'Namaz alarmlarının vaktinde çalmasını sağlamak için uygulamanın arka planda çalışmasına izin verin';

  @override
  String get prayerGuidanceSetupTitle =>
      'Namaz Hatırlatıcı Rehberi ve Kurulumu';

  @override
  String get prayerGuidanceSetupDesc =>
      'Uyanma alarmlarını, ezan sesini ve izinleri yapılandırın';

  @override
  String get neverMissAPrayer => 'Hiçbir Namazı Kaçırmayın';

  @override
  String get prayerGuidanceHeaderDesc =>
      'Ezanlı Tam Ekran Alarmlar veya hafif bildirimler arasında seçim yapın';

  @override
  String get howRemindersWork => 'Hatırlatıcılar Nasıl Çalışır';

  @override
  String get fullScreenAlarmModeTitle => 'Tam Ekran Alarm';

  @override
  String get fullScreenAlarmModeDesc =>
      'Ekranı kilit ekranı üzerinden ezan, hat sanatı ve Durdur/Ertele ile uyandırır. Sabah namazı için idealdir.';

  @override
  String get gentleNotificationModeTitle => 'Hafif Bildirim';

  @override
  String get gentleNotificationModeDesc =>
      'Sesli standart bildirim başlığı. Rahatsız etmez, mesai saatleri için idealdir.';

  @override
  String get presetBalanced => 'Dengeli';

  @override
  String get presetBalancedSubtitle => 'Sabah Alarm ⏰ + Diğerleri Bildirim 🔔';

  @override
  String get presetAllAlarms => 'Tüm Alarmlar';

  @override
  String get presetAllAlarmsSubtitle => 'Tüm namazlar için tam ekran alarm';

  @override
  String get presetAllNotifications => 'Tüm Bildirimler';

  @override
  String get presetAllNotificationsSubtitle => 'Yalnızca hafif bildirimler';

  @override
  String get saveAndReturn => 'Kaydet ve Geri Dön';

  @override
  String get saveAndGetStarted => 'Kaydet ve Başla';

  @override
  String get granted => 'Verildi';

  @override
  String get requiredPermissions => 'Gerekli İzinler';

  @override
  String get skip => 'Geç';

  @override
  String get skipForNow => 'Şimdilik geç';

  @override
  String get exactAlarmPermission => 'Tam Zamanlı Alarmlar';

  @override
  String get exactAlarmPermissionDesc =>
      'Namaz vakitlerinde tam vaktinde bildirim gönderir';

  @override
  String get appDefaultTone => 'Uygulama Varsayılan Sesi';

  @override
  String get systemAlarmTone => 'Sistem Alarm Sesi';

  @override
  String get customCoordinatesOrAddress => 'Özel Koordinatlar / Adres';

  @override
  String get customCoordinatesOrAddressDesc =>
      'Bir adres arayın veya enlem ve boylam girin';

  @override
  String get addressOrTownHint => 'Adres veya şehir adı';

  @override
  String get latitudeRangeLabel => 'Enlem (-90..90)';

  @override
  String get longitudeRangeLabel => 'Boylam (-180..180)';

  @override
  String get optionalCityLabelHint => 'İsteğe bağlı şehir / etiket';

  @override
  String get invalidLatitudeError => 'Enlem -90 ile 90 arasında olmalıdır';

  @override
  String get invalidLongitudeError => 'Boylam -180 ile 180 arasında olmalıdır';

  @override
  String get lowCompassAccuracyCalibration =>
      'Pusula doğruluğu düşük — kalibre etmek için telefonu 8 şeklinde sallayın';

  @override
  String get distanceLabel => 'Mesafe';
}
