// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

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
    return 'Tafsir không có sẵn cho $ayahKey';
  }

  @override
  String tafsirFoundAt(String anotherAyahLinkKey) {
    return 'Tafsir có thể được tìm thấy tại: $anotherAyahLinkKey';
  }

  @override
  String tafsirJumpTo(String anotherAyahLinkKey) {
    return 'Chuyển đến $anotherAyahLinkKey';
  }

  @override
  String get hizb => 'Hizb';

  @override
  String get juz => 'Juz';

  @override
  String get page => 'Trang';

  @override
  String get ruku => 'Ruku';

  @override
  String get languageSettings => 'Cài đặt Ngôn ngữ';

  @override
  String surahAyah(String surahName, String ayahKey) {
    return '$surahName, $ayahKey';
  }

  @override
  String ayahsCount(String count) {
    return '$count Ayah';
  }

  @override
  String get saveAndDownload => 'Lưu & Tải xuống';

  @override
  String get appSetup => 'App Setup';

  @override
  String get appLanguage => 'Ngôn ngữ ứng dụng';

  @override
  String get selectAppLanguage => 'Chọn ngôn ngữ ứng dụng...';

  @override
  String get pleaseSelectOne => 'Vui lòng chọn một';

  @override
  String get quranTranslationLanguage => 'Ngôn ngữ dịch Kinh Qur\'an';

  @override
  String get selectTranslationLanguage => 'Chọn ngôn ngữ dịch...';

  @override
  String get quranTranslationBook => 'Sách dịch Kinh Qur\'an';

  @override
  String get selectTranslationBook => 'Chọn sách dịch...';

  @override
  String get quranTafsirLanguage => 'Ngôn ngữ Tafsir Kinh Qur\'an';

  @override
  String get selectTafsirLanguage => 'Chọn ngôn ngữ tafsir...';

  @override
  String get quranTafsirBook => 'Sách Tafsir Kinh Qur\'an';

  @override
  String get selectTafsirBook => 'Chọn sách tafsir...';

  @override
  String get quranScriptAndStyle => 'Chữ viết & Kiểu chữ Kinh Qur\'an';

  @override
  String get justAMoment => 'Vui lòng đợi một lát...';

  @override
  String processProgress(String processName, String percentage) {
    return '$processName $percentage';
  }

  @override
  String get success => 'Thành công';

  @override
  String get retry => 'Thử lại';

  @override
  String get unableToDownloadResources =>
      'Không thể tải xuống tài nguyên...\nĐã có lỗi xảy ra';

  @override
  String get downloadingSegmentedQuranRecitation =>
      'Đang tải xuống bản đọc Kinh Qur\'an từng từ';

  @override
  String get processingSegmentedQuranRecitation =>
      'Đang xử lý bản đọc Kinh Qur\'an từng từ';

  @override
  String get footnote => 'Chú thích cuối trang';

  @override
  String get tafsir => 'Tafsir';

  @override
  String get wordByWord => 'Từng từ';

  @override
  String get pleaseSelectRequiredOption => 'Vui lòng chọn tùy chọn cần thiết';

  @override
  String get rememberHomeTab => 'Ghi nhớ Tab Trang chủ';

  @override
  String get rememberHomeTabSubtitle =>
      'Ứng dụng sẽ ghi nhớ tab được mở lần cuối trên màn hình chính.';

  @override
  String get wakeLock => 'Giữ màn hình luôn bật';

  @override
  String get wakeLockSubtitle => 'Ngăn màn hình tự động tắt.';

  @override
  String get settings => 'Cài đặt';

  @override
  String get appTheme => 'Chủ đề ứng dụng';

  @override
  String get quranStyle => 'Kiểu chữ Kinh Qur\'an';

  @override
  String get changeTheme => 'Thay đổi Chủ đề';

  @override
  String get verseCount => 'Số lượng câu (Ayah): ';

  @override
  String get translation => 'Bản dịch';

  @override
  String get tafsirNotFound => 'Không tìm thấy';

  @override
  String get moreInfo => 'thêm thông tin';

  @override
  String get playAudio => 'Phát Âm thanh';

  @override
  String get preview => 'Xem trước';

  @override
  String get loading => 'Đang tải...';

  @override
  String get errorFetchingAddress => 'Lỗi khi lấy địa chỉ';

  @override
  String get addressNotAvailable => 'Không có địa chỉ';

  @override
  String get latitude => 'Vĩ độ: ';

  @override
  String get longitude => 'Kinh độ: ';

  @override
  String get name => 'Tên: ';

  @override
  String get location => 'Vị trí: ';

  @override
  String get parameters => 'Thông số: ';

  @override
  String get selectCalculationMethod => 'Chọn phương pháp tính giờ cầu nguyện';

  @override
  String get shareSelectAyahs => 'Chia sẻ các Ayah đã chọn';

  @override
  String get selectionEmpty => 'Chưa chọn câu kinh nào';

  @override
  String get generatingImagePleaseWait => 'Đang tạo ảnh... Vui lòng đợi';

  @override
  String get asImage => 'Dưới dạng Ảnh';

  @override
  String get asText => 'Dưới dạng Văn bản';

  @override
  String get playFromSelectedAyah => 'Phát từ Ayah đã chọn';

  @override
  String get toTafsir => 'Đến Tafsir';

  @override
  String get selectAyah => 'Chọn Ayah';

  @override
  String get toAyah => 'Đến Ayah';

  @override
  String get searchForASurah => 'Tìm kiếm một surah';

  @override
  String get bugReportTitle => 'Báo cáo lỗi';

  @override
  String get audioCached => 'Âm thanh đã được lưu vào bộ nhớ đệm';

  @override
  String get others => 'Khác';

  @override
  String get quranTranslationAyahOneMustEnabled =>
      'Kinh Qur\'an|Bản dịch|Ayah, Phải bật ít nhất một mục';

  @override
  String get quranFontSize => 'Cỡ chữ Kinh Qur\'an';

  @override
  String get quranLineHeight => 'Chiều cao dòng Kinh Qur\'an';

  @override
  String get translationAndTafsirFontSize => 'Cỡ chữ Bản dịch & Tafsir';

  @override
  String get quranAyah => 'Ayah Kinh Qur\'an';

  @override
  String get topToolbar => 'Thanh công cụ trên';

  @override
  String get keepOpenWordByWord => 'Luôn mở phần dịch Từng từ';

  @override
  String get wordByWordHighlight => 'Tô sáng Từng từ';

  @override
  String get quranScriptSettings => 'Cài đặt chữ viết Kinh Qur\'an';

  @override
  String surahName(String nameSimple) {
    return '$nameSimple';
  }

  @override
  String get pageNumber => 'Trang: ';

  @override
  String get quranResources => 'Tài nguyên Kinh Qur\'an';

  @override
  String alreadySelected(String name) {
    return 'Ngôn ngữ \'$name\' đã được chọn.';
  }

  @override
  String get unableToGetCompassData => 'Không thể lấy dữ liệu la bàn';

  @override
  String get deviceDoesNotHaveSensors => 'Thiết bị không có cảm biến!';

  @override
  String get north => 'B';

  @override
  String get east => 'Đ';

  @override
  String get south => 'N';

  @override
  String get west => 'T';

  @override
  String get address => 'Địa chỉ: ';

  @override
  String get change => 'Thay đổi';

  @override
  String get calculationMethod => 'Phương pháp tính toán: ';

  @override
  String get downloadPrayerTime => 'Tải xuống Giờ cầu nguyện';

  @override
  String get calculationMethodsListEmpty =>
      'Danh sách phương pháp tính toán trống.';

  @override
  String get noCalculationMethodWithLocationData =>
      'Không tìm thấy phương pháp tính toán nào với dữ liệu vị trí.';

  @override
  String get prayerSettings => 'Cài đặt Cầu nguyện';

  @override
  String get reminderSettings => 'Cài đặt Nhắc nhở';

  @override
  String get adjustReminderTime => 'Điều chỉnh Thời gian Nhắc nhở';

  @override
  String get enforceAlarmSound => 'Bắt buộc phát âm thanh báo thức';

  @override
  String get enforceAlarmSoundDescription =>
      'Nếu được bật, tính năng này sẽ phát báo thức ở mức âm lượng được đặt ở đây, ngay cả khi âm thanh điện thoại của bạn ở mức thấp. Điều này đảm bảo bạn không bỏ lỡ báo thức do âm lượng điện thoại thấp.';

  @override
  String get volume => 'Âm lượng';

  @override
  String get atPrayerTime => 'Vào giờ cầu nguyện';

  @override
  String minBefore(int minutes) {
    return '$minutes phút trước';
  }

  @override
  String minAfter(int minutes) {
    return '$minutes phút sau';
  }

  @override
  String prayerTimeIsAt(String prayerName, String prayerTime) {
    return 'Giờ $prayerName là vào $prayerTime';
  }

  @override
  String itsTimeOf(String prayerName) {
    return 'Đã đến giờ $prayerName';
  }

  @override
  String get stopTheAdhan => 'Dừng Adhan';

  @override
  String dateFoundEmpty(String date) {
    return 'Không tìm thấy dữ liệu cho ngày $date';
  }

  @override
  String get today => 'Hôm nay';

  @override
  String get left => 'Còn lại';

  @override
  String reminderAdded(String prayerName) {
    return 'Đã thêm nhắc nhở cho $prayerName';
  }

  @override
  String get allowNotificationPermission =>
      'Vui lòng cho phép quyền thông báo để sử dụng tính năng này';

  @override
  String reminderRemoved(String prayerName) {
    return 'Đã xóa nhắc nhở cho $prayerName';
  }

  @override
  String get getPrayerTimesAndQibla => 'Lấy Giờ cầu nguyện và Qibla';

  @override
  String get getPrayerTimesAndQiblaDescription =>
      'Tính toán Giờ cầu nguyện và Qibla cho bất kỳ vị trí nào.';

  @override
  String get getFromGPS => 'Lấy từ GPS';

  @override
  String get or => 'Hoặc';

  @override
  String get selectYourCity => 'Chọn Thành phố của bạn';

  @override
  String get noteAboutGPS =>
      'Lưu ý: Nếu bạn không muốn sử dụng GPS hoặc cảm thấy không an toàn, bạn có thể chọn thành phố của mình.';

  @override
  String get downloadingLocationResources =>
      'Đang tải xuống tài nguyên vị trí...';

  @override
  String get somethingWentWrong => 'Đã có lỗi xảy ra';

  @override
  String get selectYourCountry => 'Chọn Quốc gia của bạn';

  @override
  String get searchForACountry => 'Tìm kiếm quốc gia';

  @override
  String get selectYourAdministrator => 'Chọn Khu vực Hành chính của bạn';

  @override
  String get searchForAnAdministrator => 'Tìm kiếm khu vực hành chính';

  @override
  String get searchForACity => 'Tìm kiếm thành phố';

  @override
  String get pleaseEnableLocationService => 'Vui lòng bật dịch vụ vị trí';

  @override
  String get donateUs => 'Ủng hộ chúng tôi';

  @override
  String get underDevelopment => 'Đang phát triển';

  @override
  String get versionLoading => 'Đang tải...';

  @override
  String get alQuran => 'Al Qur\'an';

  @override
  String get mainMenu => 'Menu Chính';

  @override
  String get notes => 'Ghi chú';

  @override
  String get pinned => 'Đã ghim';

  @override
  String get jumpToAyah => 'Chuyển đến Ayah';

  @override
  String get shareMultipleAyah => 'Chia sẻ nhiều Ayah';

  @override
  String get shareThisApp => 'Chia sẻ ứng dụng này';

  @override
  String get giveRating => 'Đánh giá';

  @override
  String get bugReport => 'Báo cáo lỗi';

  @override
  String get privacyPolicy => 'Chính sách Bảo mật';

  @override
  String get aboutTheApp => 'Về ứng dụng';

  @override
  String get resetTheApp => 'Đặt lại ứng dụng';

  @override
  String get resetAppWarningTitle => 'Đặt lại Dữ liệu Ứng dụng';

  @override
  String get resetAppWarningMessage =>
      'Bạn có chắc chắn muốn đặt lại ứng dụng không? Tất cả dữ liệu của bạn sẽ bị mất và bạn sẽ cần phải thiết lập lại ứng dụng từ đầu.';

  @override
  String get cancel => 'Hủy';

  @override
  String get reset => 'Đặt lại';

  @override
  String get shareAppSubject => 'Hãy xem ứng dụng Al Qur\'an này!';

  @override
  String shareAppBody(String appLink) {
    return 'Assalamualaikum! Hãy xem ứng dụng Al Qur\'an này để đọc và suy ngẫm hàng ngày. Ứng dụng giúp kết nối với lời của Allah. Tải xuống tại đây: $appLink';
  }

  @override
  String get openDrawerTooltip => 'Mở Menu';

  @override
  String get quran => 'Qur\'an';

  @override
  String get prayer => 'Cầu nguyện';

  @override
  String get qibla => 'Qibla';

  @override
  String get audio => 'Âm thanh';

  @override
  String get surah => 'Surah';

  @override
  String get pages => 'Trang';

  @override
  String get note => 'Ghi chú:';

  @override
  String get linkedAyahs => 'Các Ayah được liên kết:';

  @override
  String get emptyNoteCollection =>
      'Bộ sưu tập ghi chú này trống.\nThêm vài ghi chú để xem chúng ở đây.';

  @override
  String get emptyPinnedCollection =>
      'Chưa có Ayah nào được ghim vào bộ sưu tập này.\nGhim Ayah để xem chúng ở đây.';

  @override
  String get noContentAvailable => 'Không có nội dung.';

  @override
  String failedToLoadCollections(String error) {
    return 'Tải bộ sưu tập thất bại: $error';
  }

  @override
  String searchByCollectionName(String collectionType) {
    return 'Tìm theo tên $collectionType...';
  }

  @override
  String get sortBy => 'Sắp xếp theo';

  @override
  String noCollectionAddedYet(String collectionType) {
    return 'Chưa có $collectionType nào được thêm';
  }

  @override
  String pinnedItemsCount(int count) {
    return '$count mục đã ghim';
  }

  @override
  String notesCount(int count) {
    return '$count ghi chú';
  }

  @override
  String get emptyNameNotAllowed => 'Tên không được để trống';

  @override
  String updatedTo(String collectionName) {
    return 'Đã cập nhật thành $collectionName';
  }

  @override
  String get changeName => 'Đổi tên';

  @override
  String get changeColor => 'Đổi màu';

  @override
  String get colorUpdated => 'Đã cập nhật màu';

  @override
  String collectionDeleted(String collectionName) {
    return 'Đã xóa $collectionName';
  }

  @override
  String get delete => 'Xóa';

  @override
  String get save => 'Lưu';

  @override
  String get collectionNameCannotBeEmpty =>
      'Tên bộ sưu tập không được để trống.';

  @override
  String get addedNewCollection => 'Đã thêm Bộ sưu tập mới';

  @override
  String ayahCount(int count) {
    return '$count Ayah';
  }

  @override
  String get byNameAtoZ => 'Tên A-Z';

  @override
  String get byNameZtoA => 'Tên Z-A';

  @override
  String get byElementNumberAscending => 'Số lượng phần tử tăng dần';

  @override
  String get byElementNumberDescending => 'Số lượng phần tử giảm dần';

  @override
  String get byUpdateDateAscending => 'Ngày cập nhật tăng dần';

  @override
  String get byUpdateDateDescending => 'Ngày cập nhật giảm dần';

  @override
  String get byCreateDateAscending => 'Ngày tạo tăng dần';

  @override
  String get byCreateDateDescending => 'Ngày tạo giảm dần';

  @override
  String get translationNotFound => 'Không tìm thấy bản dịch';

  @override
  String get translationTitle => 'Bản dịch:';

  @override
  String get footNoteTitle => 'Chú thích:';

  @override
  String get wordByWordTranslation => 'Dịch từng từ:';

  @override
  String get tafsirButton => 'Tafsir';

  @override
  String get shareButton => 'Chia sẻ';

  @override
  String get addNoteButton => 'Thêm ghi chú';

  @override
  String get pinToCollectionButton => 'Ghim vào bộ sưu tập';

  @override
  String get shareAsText => 'Chia sẻ dưới dạng văn bản';

  @override
  String get copiedWithTafsir => 'Đã sao chép kèm Tafsir';

  @override
  String get shareAsImage => 'Chia sẻ dưới dạng hình ảnh';

  @override
  String get shareWithTafsir => 'Chia sẻ kèm Tafsir';

  @override
  String get notFound => 'Không tìm thấy';

  @override
  String get noteContentCannotBeEmpty =>
      'Nội dung ghi chú không được để trống.';

  @override
  String get noteSavedSuccessfully => 'Đã lưu ghi chú thành công!';

  @override
  String get selectCollections => 'Chọn bộ sưu tập';

  @override
  String get addNote => 'Thêm ghi chú';

  @override
  String get writeCollectionName => 'Nhập tên bộ sưu tập...';

  @override
  String get noCollectionsYetAddANewOne =>
      'Chưa có bộ sưu tập nào. Hãy thêm một cái mới!';

  @override
  String get pleaseWriteYourNoteFirst => 'Vui lòng viết ghi chú của bạn trước.';

  @override
  String get noCollectionSelected => 'Chưa chọn bộ sưu tập';

  @override
  String get saveNote => 'Lưu ghi chú';

  @override
  String get nextSelectCollections => 'Tiếp theo: Chọn bộ sưu tập';

  @override
  String get addToPinned => 'Thêm vào mục đã ghim';

  @override
  String get pinnedSavedSuccessfully => 'Đã lưu ghim thành công!';

  @override
  String get savePinned => 'Lưu mục đã ghim';

  @override
  String get closeAudioController => 'Đóng trình điều khiển âm thanh';

  @override
  String get previous => 'Trước';

  @override
  String get rewind => 'Tua lại';

  @override
  String get fastForward => 'Tua đi';

  @override
  String get playNextAyah => 'Phát Ayah tiếp theo';

  @override
  String get repeat => 'Lặp lại';

  @override
  String get playAsPlaylist => 'Phát dưới dạng danh sách';

  @override
  String style(String style) {
    return 'Kiểu: $style';
  }

  @override
  String get stopAndClose => 'Dừng & Đóng';

  @override
  String get play => 'Phát';

  @override
  String get pause => 'Tạm dừng';

  @override
  String get selectReciter => 'Chọn người đọc';

  @override
  String source(String source) {
    return 'Nguồn: $source';
  }

  @override
  String get newText => 'Mới';

  @override
  String get more => 'Thêm: ';

  @override
  String get cacheNotFound => 'Không tìm thấy bộ nhớ đệm';

  @override
  String get cacheSize => 'Kích thước bộ nhớ đệm';

  @override
  String error(String error) {
    return 'Lỗi: $error';
  }

  @override
  String get clean => 'Dọn dẹp';

  @override
  String get lastModified => 'Sửa đổi lần cuối';

  @override
  String get oneYearAgo => '1 năm trước';

  @override
  String monthsAgo(String number) {
    return '$number tháng trước';
  }

  @override
  String weeksAgo(String number) {
    return '$number tuần trước';
  }

  @override
  String daysAgo(String number) {
    return '$number ngày trước';
  }

  @override
  String hoursAgo(int hour) {
    return '$hour giờ trước';
  }

  @override
  String get aboutAlQuran => 'Về Al Qur\'an';

  @override
  String get appFullName => 'Al Qur\'an (Tafsir, Cầu nguyện, Qibla, Âm thanh)';

  @override
  String get appDescription =>
      'Một ứng dụng Hồi giáo toàn diện cho Android, iOS, MacOS, Web, Linux và Windows, cung cấp việc đọc Kinh Qur\'an với Tafsir & nhiều bản dịch (bao gồm cả dịch từng từ), thời gian cầu nguyện trên toàn thế giới với thông báo, la bàn Qibla, và phần đọc âm thanh đồng bộ từng từ.';

  @override
  String get dataSourcesNote =>
      'Lưu ý: Văn bản Kinh Qur\'an, Tafsir, các bản dịch, và tài nguyên âm thanh được lấy từ Quran.com, Everyayah.com, và các nguồn mở đã được xác minh khác.';

  @override
  String get adFreePromise =>
      'Ứng dụng này được xây dựng để tìm kiếm sự hài lòng của Allah. Do đó, nó hoàn toàn không có quảng cáo và sẽ luôn như vậy.';

  @override
  String get coreFeatures => 'Các tính năng chính';

  @override
  String get coreFeaturesDescription =>
      'Khám phá các chức năng chính làm cho Al Qur\'an v3 trở thành một công cụ không thể thiếu cho các hoạt động Hồi giáo hàng ngày của bạn:';

  @override
  String get prayerTimesTitle => 'Giờ cầu nguyện & Cảnh báo';

  @override
  String get prayerTimesDescription =>
      'Thời gian cầu nguyện chính xác cho bất kỳ địa điểm nào trên toàn thế giới bằng nhiều phương pháp tính toán khác nhau. Đặt lời nhắc với thông báo Adhan.';

  @override
  String get qiblaDirectionTitle => 'Hướng Qibla';

  @override
  String get qiblaDirectionDescription =>
      'Dễ dàng tìm hướng Qibla với chế độ xem la bàn rõ ràng và chính xác.';

  @override
  String get translationTafsirTitle => 'Bản dịch & Tafsir Kinh Qur\'an';

  @override
  String get translationTafsirDescription =>
      'Truy cập hơn 120 sách dịch (bao gồm cả dịch từng từ) bằng 69 ngôn ngữ, và hơn 30 sách Tafsir.';

  @override
  String get wordByWordAudioTitle => 'Âm thanh & Tô sáng từng từ';

  @override
  String get wordByWordAudioDescription =>
      'Theo dõi phần đọc âm thanh và tô sáng đồng bộ từng từ để có trải nghiệm học tập sâu sắc.';

  @override
  String get ayahAudioRecitationTitle => 'Đọc âm thanh Ayah';

  @override
  String get ayahAudioRecitationDescription =>
      'Nghe các bài đọc Ayah đầy đủ từ hơn 40 người đọc nổi tiếng.';

  @override
  String get notesCloudBackupTitle => 'Ghi chú với Sao lưu trên đám mây';

  @override
  String get notesCloudBackupDescription =>
      'Lưu các ghi chú và suy ngẫm cá nhân, được sao lưu an toàn lên đám mây (tính năng đang phát triển/sắp ra mắt).';

  @override
  String get crossPlatformSupportTitle => 'Hỗ trợ đa nền tảng';

  @override
  String get crossPlatformSupportDescription =>
      'Được hỗ trợ trên Android, Web, Linux và Windows.';

  @override
  String get backgroundAudioPlaybackTitle => 'Phát âm thanh trong nền';

  @override
  String get backgroundAudioPlaybackDescription =>
      'Tiếp tục nghe đọc Kinh Qur\'an ngay cả khi ứng dụng đang chạy ở chế độ nền.';

  @override
  String get audioDataCachingTitle => 'Lưu trữ đệm Âm thanh & Dữ liệu';

  @override
  String get audioDataCachingDescription =>
      'Cải thiện khả năng phát và sử dụng ngoại tuyến với việc lưu trữ đệm dữ liệu âm thanh và Kinh Qur\'an mạnh mẽ.';

  @override
  String get minimalisticInterfaceTitle => 'Giao diện tối giản & Sạch sẽ';

  @override
  String get minimalisticInterfaceDescription =>
      'Giao diện dễ điều hướng, tập trung vào trải nghiệm người dùng và tính dễ đọc.';

  @override
  String get optimizedPerformanceTitle =>
      'Hiệu suất & Kích thước được tối ưu hóa';

  @override
  String get optimizedPerformanceDescription =>
      'Một ứng dụng giàu tính năng được thiết kế để nhẹ và có hiệu suất cao.';

  @override
  String get languageSupport => 'Hỗ trợ ngôn ngữ';

  @override
  String get languageSupportDescription =>
      'Ứng dụng này được thiết kế để có thể truy cập bởi khán giả toàn cầu với sự hỗ trợ cho các ngôn ngữ sau (và nhiều ngôn ngữ khác đang được thêm vào liên tục):';

  @override
  String get technologyAndResources => 'Công nghệ & Tài nguyên';

  @override
  String get technologyAndResourcesDescription =>
      'Ứng dụng này được xây dựng bằng các công nghệ tiên tiến và các tài nguyên đáng tin cậy:';

  @override
  String get flutterFrameworkTitle => 'Khung Flutter';

  @override
  String get flutterFrameworkDescription =>
      'Được xây dựng bằng Flutter để có trải nghiệm đa nền tảng đẹp mắt, được biên dịch gốc từ một cơ sở mã duy nhất.';

  @override
  String get advancedAudioEngineTitle => 'Công cụ âm thanh nâng cao';

  @override
  String get advancedAudioEngineDescription =>
      'Được cung cấp bởi các gói Flutter `just_audio` và `just_audio_background` để phát và kiểm soát âm thanh mạnh mẽ.';

  @override
  String get reliableQuranDataTitle => 'Dữ liệu Kinh Qur\'an đáng tin cậy';

  @override
  String get reliableQuranDataDescription =>
      'Văn bản, bản dịch, tafsir và âm thanh của Al Qur\'an được lấy từ các API mở và cơ sở dữ liệu đã được xác minh như Quran.com & Everyayah.com.';

  @override
  String get prayerTimeEngineTitle => 'Công cụ tính giờ cầu nguyện';

  @override
  String get prayerTimeEngineDescription =>
      'Sử dụng các phương pháp tính toán đã được thiết lập để có thời gian cầu nguyện chính xác. Thông báo được xử lý bởi `flutter_local_notifications` và các tác vụ nền.';

  @override
  String get crossPlatformSupport => 'Hỗ trợ đa nền tảng';

  @override
  String get crossPlatformSupportDescription2 =>
      'Tận hưởng quyền truy cập liền mạch trên nhiều nền tảng khác nhau:';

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
  String get ourLifetimePromise => 'Lời hứa trọn đời của chúng tôi';

  @override
  String get lifetimePromiseDescription =>
      'Cá nhân tôi hứa sẽ cung cấp hỗ trợ và bảo trì liên tục cho ứng dụng này trong suốt cuộc đời mình, In Sha Allah. Mục tiêu của tôi là đảm bảo ứng dụng này vẫn là một nguồn tài nguyên hữu ích cho Ummah trong nhiều năm tới.';

  @override
  String get fajr => 'Fajr';

  @override
  String get sunrise => 'Bình minh';

  @override
  String get noon => 'Trưa';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get asr => 'Asr';

  @override
  String get sunset => 'Hoàng hôn';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String get midnight => 'Nửa đêm';

  @override
  String get alarm => 'Báo thức';

  @override
  String get notification => 'Thông báo';

  @override
  String formattedAddress(
    String subAdministrativeArea,
    String administrativeArea,
    String country,
  ) {
    return '$subAdministrativeArea, $administrativeArea, $country';
  }

  @override
  String get quranScriptTajweed => 'Tajweed';

  @override
  String get quranScriptUthmani => 'Uthmani';

  @override
  String get quranScriptIndopak => 'Indopak';

  @override
  String get sajdaAyah => 'Ayah Sajda';

  @override
  String get required => 'Bắt buộc';

  @override
  String get optional => 'Tùy chọn';

  @override
  String get notificationScheduleWarning =>
      'Lưu ý: Thông báo hoặc Lời nhắc đã lên lịch có thể bị bỏ lỡ do các hạn chế về quy trình nền của hệ điều hành trên điện thoại của bạn. Ví dụ: Origin OS của Vivo, One UI của Samsung, ColorOS của Oppo, v.v. đôi khi sẽ hủy Thông báo hoặc Lời nhắc đã lên lịch. Vui lòng kiểm tra cài đặt hệ điều hành của bạn để ứng dụng không bị hạn chế khỏi quy trình nền.';

  @override
  String get scrollWithRecitation => 'Cuộn với đọc thuộc lòng';

  @override
  String get quickAccess => 'Truy cập nhanh';

  @override
  String get initiallyScrollAyah => 'Ban đầu cuộn đến ayah';

  @override
  String get tajweedGuide => 'Hướng dẫn Tajweed';

  @override
  String get scrollWithRecitationDesc =>
      'Khi được bật, ayah Kinh Qur\'an sẽ tự động cuộn đồng bộ với phần đọc lại âm thanh.';

  @override
  String get configuration => 'Cấu hình';

  @override
  String get restoreFromBackup => 'Khôi phục từ bản sao lưu';

  @override
  String get history => 'Lịch sử';

  @override
  String get search => 'Tìm kiếm';

  @override
  String get useAudioStream => 'Sử dụng luồng âm thanh';

  @override
  String get useAudioStreamDesc =>
      'Truyền phát âm thanh trực tiếp từ internet thay vì tải xuống.';

  @override
  String get notUseAudioStreamDesc =>
      'Tải xuống âm thanh để sử dụng ngoại tuyến và giảm mức tiêu thụ dữ liệu.';

  @override
  String get audioSettings => 'Cài đặt âm thanh';

  @override
  String get playbackSpeed => 'Tốc độ phát lại';

  @override
  String get playbackSpeedDesc => 'Điều chỉnh tốc độ đọc Kinh Qur\'an.';

  @override
  String get waitForCurrentDownloadToFinish =>
      'Vui lòng đợi quá trình tải xuống hiện tại kết thúc.';

  @override
  String get areYouSure => 'Bạn có chắc không?';

  @override
  String get checkYourInternetConnection =>
      'Kiểm tra kết nối internet của bạn.';

  @override
  String audioDownloadAlert(int requiredDownload, int totalVersesCount) {
    return 'Cần tải xuống $requiredDownload trong tổng số $totalVersesCount ayah.';
  }

  @override
  String get download => 'Tải xuống';

  @override
  String get audioDownload => 'Tải xuống âm thanh';

  @override
  String get am => 'SA';

  @override
  String get pm => 'CH';

  @override
  String get optimizingQuranScript => 'Tối ưu hóa kịch bản Kinh Qur\'an';

  @override
  String get supportOnGithub => 'Hỗ trợ trên GitHub';

  @override
  String get forbiddenSalatTimes => 'Thời gian cầu nguyện bị cấm';

  @override
  String get prayerTimes => 'Thời gian cầu nguyện';

  @override
  String get hanafi => 'Hanafi';

  @override
  String get shafie => 'Shafi\'i';

  @override
  String get suhurEnd => 'Kết thúc Suhur';

  @override
  String get iftarStart => 'Bắt đầu Iftar';

  @override
  String get tahajjudStart => 'Bắt đầu Tahajjud';

  @override
  String get tahajjud => 'Tahajjud';

  @override
  String get dhuha => 'Dhuha';

  @override
  String get indopakFont => 'Phông chữ Indopak';

  @override
  String get uthmaniFont => 'Phông chữ Uthmani';

  @override
  String get close => 'Đóng';

  @override
  String get goToSettings => 'Đi tới cài đặt';

  @override
  String get scriptSettingsUpdated => 'Đã cập nhật cài đặt tập lệnh';

  @override
  String get scriptSettingsUpdatedDescription =>
      'Chúng tôi đã đơn giản hóa các tùy chọn tập lệnh và thêm nhiều phông chữ hơn.';

  @override
  String get enterPageNumber => 'Nhập số trang từ 1 đến 604';

  @override
  String get deleteMushafData => 'Xóa dữ liệu Mushaf';

  @override
  String get deleteMushafDataDescription =>
      'Bạn có chắc chắn muốn xóa tất cả dữ liệu Mushaf không?';

  @override
  String get invalidPage => 'Trang không hợp lệ (1-604)';

  @override
  String get goToPage => 'Đi tới trang';

  @override
  String get resources => 'Tài nguyên';

  @override
  String get mushaf => 'Mushaf';

  @override
  String get circleJojomInQuranScript =>
      'Vòng tròn Jojom/Sukun dalam văn bản Quran';

  @override
  String get copy => 'Sao chép';

  @override
  String get share => 'Chia sẻ';

  @override
  String get warningMessageOnIndopakTajweedEnable =>
      'Chúng tôi đã phát hiện một số vấn đề kết xuất trên màu tajweed Indopak trên một số phông chữ. Vì vậy, bạn có thể thấy sự không nhất quán trên kết xuất màu văn bản. Bạn có chắc chắn muốn áp dụng tajweed trên Indopak không?';

  @override
  String get apply => 'Áp dụng';

  @override
  String get warning => 'Cảnh báo';

  @override
  String get hijri => 'Hijri';

  @override
  String get gregorian => 'Dương lịch';

  @override
  String get prayerTimesCalender => 'Lịch Thời gian Cầu nguyện';

  @override
  String get allowLocation => 'Cho phép vị trí';

  @override
  String get allowLocationDescription =>
      'Tự động cập nhật thời gian cầu nguyện.';

  @override
  String get manualLocation => 'Vị trí thủ công';

  @override
  String get manualLocationDescription =>
      'Chọn quốc gia và thành phố theo cách thủ công. Bạn cần cập nhật vị trí nếu bạn thay đổi thành phố.';

  @override
  String get selectLocation => 'Chọn vị trí';

  @override
  String get selectCountry => 'Chọn quốc gia';

  @override
  String get selectCity => 'Chọn thành phố';

  @override
  String get sunRising => 'Mặt trời mọc';

  @override
  String get sunSetting => 'Mặt trời lặn';

  @override
  String get sunTopOfTheHead => 'Mặt trời trên đỉnh đầu';

  @override
  String get salatTime => 'Thời gian cầu nguyện';

  @override
  String get forbiddenSalatTime => 'Thời gian cầu nguyện bị cấm';

  @override
  String get translationDatabase => 'Cơ sở dữ liệu dịch';

  @override
  String get translationDatabaseSubtitle => 'Đang tải văn bản dịch đã chọn';

  @override
  String get tafsirCommentary => 'Chú giải Tafsir';

  @override
  String get tafsirCommentarySubtitle => 'Đang chuẩn bị tài nguyên tafsir';

  @override
  String get wordByWordAnalysis => 'Phân tích từng từ';

  @override
  String get wordByWordAnalysisSubtitle => 'Thiết lập phân tích từ vựng';

  @override
  String get audioRecitationSegments => 'Các phân đoạn đọc âm thanh';

  @override
  String get audioRecitationSegmentsSubtitle =>
      'Cấu hình phân đoạn thời gian câu';

  @override
  String get locationQiblaMetadata => 'Dữ liệu vị trí & Qibla';

  @override
  String get locationQiblaMetadataSubtitle =>
      'Đang tải dữ liệu vị trí thành phố toàn cầu';

  @override
  String get preparingResources => 'Đang chuẩn bị tài nguyên...';

  @override
  String get setupCompletedOpeningQuran =>
      'Cấu hình hoàn tất! Đang mở Al-Quran...';

  @override
  String get unexpectedErrorSetup =>
      'Đã xảy ra lỗi không mong muốn trong quá trình thiết lập.';

  @override
  String get heading => 'Hướng';

  @override
  String get alignedWithKaaba => 'Đã hướng đúng Kaaba';

  @override
  String turnRight(Object degrees) {
    return 'Xoay $degrees° sang Phải';
  }

  @override
  String turnLeft(Object degrees) {
    return 'Xoay $degrees° sang Trái';
  }

  @override
  String get streamingAndNetwork => 'Phát trực tuyến & Mạng';

  @override
  String get next => 'Tiếp theo';

  @override
  String get now => 'Bây giờ';

  @override
  String get current => 'Hiện tại';

  @override
  String get active => 'Đang hoạt động';

  @override
  String get activeNow => 'Đang diễn ra';

  @override
  String get hours => 'Giờ';

  @override
  String get minutes => 'Phút';

  @override
  String get seconds => 'Giây';

  @override
  String get fastingAndVoluntaryTimes =>
      'Thời gian nhịn ăn & Cầu nguyện tự nguyện';

  @override
  String get imsak => 'Imsak';

  @override
  String get ishraqAndDuha => 'Ishraq & Duha';

  @override
  String get lastThirdOfNight => '1/3 đêm cuối';

  @override
  String get awqatAlNahy => 'Thời gian cấm cầu nguyện';

  @override
  String get forbiddenSunriseDescription =>
      'Từ lúc mặt trời mọc cho đến khi lên cao bằng ngọn giáo (~15 phút)';

  @override
  String get forbiddenNoonDescription =>
      'Khi mặt trời ở thiên đỉnh cho đến khi Dhuhr bắt đầu (~8 phút)';

  @override
  String get forbiddenSunsetDescription =>
      'Khi mặt trời chuyển vàng cho đến khi lặn hoàn toàn (~15 phút)';

  @override
  String get forbiddenTimesHadith =>
      'According to authentic Hadith in Sahih Muslim (832), \'Uqbah ibn \'Amir al-Juhani said:\n\n\"There are three times at which the Messenger of Allah (peace and blessings be upon him) forbade us to pray or to bury our dead:\n1. When the sun begins to rise until it is fully risen (~15 mins after sunrise).\n2. When the sun is at its height at midday until it has passed the meridian (~8-10 mins before Dhuhr).\n3. When the sun begins to set until it has completely set (~15 mins before Maghrib).\"';

  @override
  String get readMoreOnIslamQA => 'Đọc Fatwa đầy đủ trên IslamQA';

  @override
  String get asrJurisprudence => 'Trường phái luật Asr (Madhab)';

  @override
  String get shafieDescription => 'Tiêu chuẩn (Shafi\'i, Maliki, Hanbali)';

  @override
  String get hanafiDescription => 'Trường phái Hanafi';

  @override
  String get shafieShadow => 'Tiêu chuẩn (Bóng 1x)';

  @override
  String get hanafiShadow => 'Hanafi (Bóng 2x)';

  @override
  String get calculationAndJurisprudence => 'Phương pháp tính & Trường phái';

  @override
  String get notificationsAndAudio => 'Thông báo & Âm thanh';

  @override
  String get enablePrayerReminders => 'Bật nhắc nhở cầu nguyện';

  @override
  String get enablePrayerRemindersDescription =>
      'Nhận thông báo cho tất cả các giờ cầu nguyện sắp tới.';

  @override
  String get adjustReminderTimingDescription =>
      'Điều chỉnh thời gian nhắc nhở (+/- phút so với giờ cầu nguyện thực tế).';

  @override
  String get exactTime => 'Đúng giờ';

  @override
  String actualTime(String time) {
    return 'Thời gian thực: $time';
  }

  @override
  String get jumpToToday => 'Đến hôm nay';

  @override
  String get dateAndHijri => 'Ngày / Hồi lịch';

  @override
  String get selectedLocation => 'Vị trí đã chọn';

  @override
  String nextPrayerLabel(String prayerName) {
    return 'Tiếp theo: $prayerName';
  }

  @override
  String currentPrayerLabel(String prayerName) {
    return 'Hiện tại: $prayerName';
  }

  @override
  String startsAt(String prayerName, String time) {
    return '$prayerName bắt đầu lúc $time';
  }

  @override
  String get continueReading => 'Tiếp tục đọc';

  @override
  String get lastRead => 'Đọc lần cuối';

  @override
  String get resume => 'Tiếp tục';

  @override
  String get startReading => 'Bắt đầu đọc';

  @override
  String get verses => 'Câu';

  @override
  String get ayah => 'Câu';

  @override
  String get edit => 'Chỉnh sửa';

  @override
  String get searchAll => 'Tất cả';

  @override
  String get searchArabic => 'Tiếng Ả Rập';

  @override
  String get searchQuranHint => 'Search Quran, Surah, 2:255, Translation...';

  @override
  String get searchFiltersAndOptions => 'Bộ lọc & tùy chọn tìm kiếm';

  @override
  String get exactPhrase => 'Cụm từ chính xác';

  @override
  String surahsFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tìm thấy $countString Surah',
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
      other: 'Tìm thấy $countString câu kinh',
    );
    return '$_temp0';
  }

  @override
  String noMatchingSurahs(String query) {
    return 'No Surahs matching \"$query\"';
  }

  @override
  String get noResultsFound => 'Không tìm thấy kết quả';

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
  String get noActiveShortcuts => 'Không tìm thấy phím tắt hoạt động';

  @override
  String get customize => 'Tùy chỉnh';

  @override
  String get bismillahPreview => 'Xem trước Bismillah';

  @override
  String get tajweedRules => 'Quy tắc Tajweed';

  @override
  String get makki => 'Mecca';

  @override
  String get madani => 'Medina';

  @override
  String get exactPhraseMatch => 'Khớp cụm từ chính xác';

  @override
  String get matchExactWordsDesc =>
      'Khớp các từ chính xác theo trình tự liên tục';

  @override
  String get filterBySurah => 'Lọc theo Surah';

  @override
  String get all114SurahsEntireQuran => 'Tất cả 114 Surah (Toàn bộ Kinh Quran)';

  @override
  String get revelationType => 'Nơi mặc khải';

  @override
  String get searchInTranslations => 'Tìm kiếm trong bản dịch';

  @override
  String get searchInTafsirs => 'Tìm kiếm trong Tafsir';

  @override
  String activeCount(int selected, int total) {
    return '$selected/$total đang hoạt động';
  }

  @override
  String get recentSearches => 'Tìm kiếm gần đây';

  @override
  String get clearAll => 'Xóa tất cả';

  @override
  String get searchGuideTitle => 'Tìm kiếm trong Kinh Quran';

  @override
  String get searchGuideDescription =>
      'Tìm kiếm theo tên Surah, số câu (ví dụ 2:255) hoặc các từ trong bản dịch và tafsir.';

  @override
  String get madani15Line => 'Madani 15 dòng';

  @override
  String get totalPagesCount => '604 Trang';

  @override
  String get wordAudio => 'Âm thanh từng từ';

  @override
  String get offlineReady => 'Sẵn sàng ngoại tuyến';

  @override
  String get vectorFonts => 'Phông chữ vector';

  @override
  String get madaniMushafLayout => 'Bố cục Mushaf Madani';

  @override
  String get kfgqpcDescription => 'Tổ hợp In ấn Kinh Quran Vua Fahd (V4)';

  @override
  String get downloadingMushafPackage => 'Đang tải xuống gói Mushaf...';

  @override
  String get extractingAndInstallingData =>
      'Đang giải nén & cài đặt dữ liệu...';

  @override
  String get settingUpOfflinePages => 'Đang thiết lập các trang ngoại tuyến...';

  @override
  String get fetchingLayoutArchive => 'Đang lấy kho lưu trữ bố cục...';

  @override
  String get keepAppOpenDuringDownload =>
      'Vui lòng giữ ứng dụng mở cho đến khi tải xuống hoàn tất.';

  @override
  String get downloadFailed => 'Tải xuống thất bại';

  @override
  String get retryDownload => 'Thử tải lại';

  @override
  String get packageSize => 'Kích thước gói';

  @override
  String get loadingMushafPage => 'Đang tải trang Mushaf...';

  @override
  String get quickPageJump => 'Chuyển trang nhanh';

  @override
  String get searchSurahHint => 'Tìm kiếm Surah theo tên hoặc số...';

  @override
  String get fullscreen => 'Toàn màn hình';

  @override
  String get back => 'Quay lại';

  @override
  String get script => 'Chữ viết';

  @override
  String get muted => 'Tắt tiếng';

  @override
  String get alerts => 'Thông báo';

  @override
  String get off => 'Tắt';

  @override
  String get on => 'Bật';

  @override
  String get homeAndLockWidgets => 'Tiện ích Màn hình chính & Khóa';

  @override
  String get glanceableWidgets => 'Tiện ích xem nhanh';

  @override
  String get glanceableWidgetsDesc =>
      'Hiển thị các câu kinh hàng ngày và thời gian cầu nguyện trên màn hình chính và màn hình khóa.';

  @override
  String get ayahWidgetDisplayMode => 'Chế độ hiển thị tiện ích câu kinh';

  @override
  String get dailyInspiringAyah =>
      'Câu kinh truyền cảm hứng hàng ngày (Chọn lọc)';

  @override
  String get dailyInspiringAyahDesc =>
      'Thay đổi mỗi ngày vào lúc nửa đêm với hơn 365 câu kinh sâu sắc được chọn lọc.';

  @override
  String get lastReadAyah => 'Câu kinh đọc gần nhất';

  @override
  String get lastReadAyahDesc =>
      'Đồng bộ hóa với vị trí đọc gần nhất để tiếp tục chỉ bằng 1 lần chạm.';

  @override
  String get pinnedCustomVerse => 'Câu kinh ghim tùy chỉnh';

  @override
  String get randomDailyAyah => 'Câu kinh ngẫu nhiên hàng ngày';

  @override
  String get randomDailyAyahDesc =>
      'Chọn một câu kinh ngẫu nhiên mỗi ngày để suy ngẫm mới mẻ.';

  @override
  String get updateAllWidgetsNow => 'Cập nhật tất cả tiện ích ngay';

  @override
  String get widgetsUpdatedSuccessfully =>
      'Tiện ích đã được cập nhật thành công!';

  @override
  String get ayahPinnedToWidgets =>
      'Câu kinh đã được ghim vào tiện ích Màn hình chính & Khóa!';

  @override
  String get pinToWidgets => 'Ghim vào tiện ích';

  @override
  String get selectPinnedAyah => 'Chọn câu kinh để ghim';

  @override
  String get saveAndApplyToWidget => 'Lưu & Áp dụng cho tiện ích';

  @override
  String get howToAddWidgets => 'Cách thêm tiện ích';

  @override
  String get customizeWidgetAyahAndPrayers =>
      'Tùy chỉnh câu kinh & cầu nguyện trên tiện ích';

  @override
  String get customizeWidgetAyahAndPrayersDesc =>
      'Chọn giữa các câu kinh được chọn lọc hàng ngày, đọc gần nhất hoặc câu kinh đã ghim';

  @override
  String get accountAndSync => 'Tài khoản & Đồng bộ đám mây';

  @override
  String get signIn => 'Đăng nhập';

  @override
  String get signUp => 'Tạo tài khoản';

  @override
  String get signOut => 'Đăng xuất';

  @override
  String get deleteAccount => 'Xóa tài khoản & Dữ liệu';

  @override
  String get deleteAccountTitle => 'Xóa tài khoản?';

  @override
  String get deleteAccountWarning =>
      'Thao tác này sẽ xóa vĩnh viễn tài khoản của bạn và tất cả các ghi chú, dấu trang và lịch sử đọc đã đồng bộ khỏi đám mây. Hành động này không thể hoàn tác.';

  @override
  String get deleteAccountConfirm => 'Có, xóa tất cả';

  @override
  String get syncNow => 'Đồng bộ ngay';

  @override
  String get syncing => 'Đang đồng bộ...';

  @override
  String get syncSuccess => 'Dữ liệu đã được đồng bộ thành công!';

  @override
  String get syncFailed =>
      'Đồng bộ thất bại. Vui lòng kiểm tra kết nối internet của bạn.';

  @override
  String get googleSignIn => 'Tiếp tục với Google';

  @override
  String get email => 'Địa chỉ Email';

  @override
  String get password => 'Mật khẩu';

  @override
  String get fullName => 'Họ và tên';

  @override
  String get forgotPassword => 'Quên mật khẩu?';

  @override
  String get sendResetLink => 'Gửi liên kết đặt lại';

  @override
  String get resetPasswordEmailSent =>
      'Liên kết đặt lại mật khẩu đã được gửi đến email của bạn!';

  @override
  String get continueAsGuest => 'Tiếp tục với tư cách Khách';

  @override
  String get alreadyHaveAccount => 'Đã có tài khoản? Đăng nhập';

  @override
  String get dontHaveAccount => 'Chưa có tài khoản? Đăng ký';

  @override
  String get privacyPolicyNotice =>
      'Bằng cách tiếp tục, bạn đồng ý với Điều khoản dịch vụ & Chính sách quyền riêng tư của chúng tôi.';

  @override
  String get guestUser => 'Người dùng Khách';

  @override
  String get syncedCloudBackup => 'Đồng bộ đám mây';

  @override
  String get syncedCloudBackupDesc =>
      'Giữ ghi chú, ghim và lịch sử đọc của bạn được đồng bộ hóa trên tất cả các thiết bị.';

  @override
  String get alHadith => 'Al Hadith';

  @override
  String get hadithCompanion => 'Đồng hành';

  @override
  String get hadithCompanionDesc =>
      'Sahih al-Bukhari, Muslim & các bộ sưu tập Hadith xác thực.';

  @override
  String get open => 'Mở';

  @override
  String get install => 'Cài đặt';

  @override
  String get companionApps => 'Ứng dụng đồng hành';

  @override
  String get hadithCollectionsBrief => 'Bukhari, Muslim & thêm';

  @override
  String get explore => 'Khám phá';

  @override
  String get ourIslamicCompanionApps =>
      'Ứng dụng đồng hành Hồi giáo của chúng tôi';

  @override
  String get ourIslamicCompanionAppsDesc =>
      'Được phát triển hoàn toàn vì Allah (Sadaqah Jariyah) với trải nghiệm miễn phí 100% và không có quảng cáo cho Cộng đồng Hồi giáo.';

  @override
  String get reminderRingtone => 'Âm thanh nhắc nhở';

  @override
  String get chooseRingtone => 'Chọn nhạc chuông';

  @override
  String get chooseRingtoneDescription =>
      'Chọn từ âm thanh hệ thống hoặc âm thanh thiết bị';

  @override
  String get defaultSound => 'Mặc định ứng dụng (notification_sound.wav)';

  @override
  String get systemNotification => 'Thông báo mặc định của hệ thống';

  @override
  String get systemAlarm => 'Báo thức mặc định của hệ thống';

  @override
  String get systemRingtone => 'Nhạc chuông điện thoại của hệ thống';

  @override
  String get previewSound => 'Nghe thử âm thanh';

  @override
  String get stopPreview => 'Dừng nghe thử';

  @override
  String get testNotification => 'Gửi thông báo thử nghiệm';

  @override
  String get testNotificationSent =>
      'Đã gửi thông báo thử nghiệm! Kiểm tra thông báo của bạn.';

  @override
  String get quickPresets => 'Cài đặt nhanh';

  @override
  String get reminderModeOff => 'Tắt';

  @override
  String get reminderModeNotification => 'Thông báo';

  @override
  String get reminderModeAlarm => 'Báo thức';

  @override
  String get testAlarm => 'Kiểm tra báo thức';

  @override
  String get testAlarmSent => 'Đã gửi kiểm tra báo thức toàn màn hình';

  @override
  String get stopAlarm => 'Dừng báo thức';

  @override
  String get snooze => 'Báo lại';

  @override
  String get snoozed10Min => 'Đã báo lại trong 10 phút';

  @override
  String get fullScreenAlarmPermission => 'Quyền báo thức toàn màn hình';

  @override
  String get fullScreenAlarmPermissionDesc =>
      'Cho phép báo thức đánh thức màn hình khi điện thoại bị khóa';

  @override
  String get grantPermission => 'Cấp quyền';

  @override
  String get adhanSound => 'Âm Adhan';

  @override
  String get batteryOptimizationTitle => 'Miễn trừ tối ưu hóa pin';

  @override
  String get batteryOptimizationDesc =>
      'Cho phép ứng dụng chạy dưới nền để đảm bảo báo thức giờ cầu nguyện kích hoạt đúng giờ';

  @override
  String get prayerGuidanceSetupTitle =>
      'Hướng dẫn & Thiết lập nhắc nhở cầu nguyện';

  @override
  String get prayerGuidanceSetupDesc =>
      'Định cấu hình báo thức thức dậy, âm thanh Adhan và quyền';

  @override
  String get neverMissAPrayer => 'Không bao giờ bỏ lỡ giờ cầu nguyện';

  @override
  String get prayerGuidanceHeaderDesc =>
      'Chọn giữa Báo thức toàn màn hình với Adhan hoặc Thông báo nhẹ nhàng';

  @override
  String get howRemindersWork => 'Cách lời nhắc hoạt động';

  @override
  String get fullScreenAlarmModeTitle => 'Báo thức toàn màn hình';

  @override
  String get fullScreenAlarmModeDesc =>
      'Bật màn hình trên màn hình khóa với Adhan và nút Dừng/Báo lại. Lý tưởng cho giờ Fajr.';

  @override
  String get gentleNotificationModeTitle => 'Thông báo nhẹ nhàng';

  @override
  String get gentleNotificationModeDesc =>
      'Biểu ngữ thông báo chuẩn có âm thanh. Không gây phiền khi làm việc.';

  @override
  String get presetBalanced => 'Cân bằng';

  @override
  String get presetBalancedSubtitle => 'Fajr Báo thức ⏰ + Khác Thông báo 🔔';

  @override
  String get presetAllAlarms => 'Tất cả báo thức';

  @override
  String get presetAllAlarmsSubtitle =>
      'Báo thức toàn màn hình cho tất cả giờ cầu nguyện';

  @override
  String get presetAllNotifications => 'Tất cả thông báo';

  @override
  String get presetAllNotificationsSubtitle => 'Chỉ thông báo nhẹ nhàng';

  @override
  String get saveAndReturn => 'Lưu & Quay lại';

  @override
  String get saveAndGetStarted => 'Lưu & Bắt đầu';

  @override
  String get granted => 'Đã cấp';

  @override
  String get requiredPermissions => 'Quyền được yêu cầu';

  @override
  String get skip => 'Bỏ qua';

  @override
  String get skipForNow => 'Bỏ qua bây giờ';

  @override
  String get exactAlarmPermission => 'Báo thức chính xác';

  @override
  String get exactAlarmPermissionDesc =>
      'Kích hoạt thông báo chính xác vào giờ cầu nguyện';

  @override
  String get appDefaultTone => 'Âm mặc định ứng dụng';

  @override
  String get systemAlarmTone => 'Chuông báo thức hệ thống';

  @override
  String get customCoordinatesOrAddress => 'Tọa độ tùy chỉnh / Địa chỉ';

  @override
  String get customCoordinatesOrAddressDesc =>
      'Tìm địa chỉ hoặc nhập vĩ độ & kinh độ';

  @override
  String get addressOrTownHint => 'Địa chỉ hoặc tên thành phố';

  @override
  String get latitudeRangeLabel => 'Vĩ độ (-90..90)';

  @override
  String get longitudeRangeLabel => 'Kinh độ (-180..180)';

  @override
  String get optionalCityLabelHint => 'Thành phố / nhãn tùy chọn';

  @override
  String get invalidLatitudeError => 'Vĩ độ phải từ -90 đến 90';

  @override
  String get invalidLongitudeError => 'Kinh độ phải từ -180 đến 180';

  @override
  String get lowCompassAccuracyCalibration =>
      'Độ chính xác la bàn thấp — hãy xoay điện thoại theo hình số 8 để hiệu chỉnh';

  @override
  String get distanceLabel => 'Khoảng cách';
}
