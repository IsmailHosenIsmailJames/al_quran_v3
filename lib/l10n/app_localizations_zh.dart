// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String tafsirAppBarTitle(
    String nameSimple,
    String nameArabic,
    String ayahKey,
  ) {
    return '$nameSimple（$nameArabic） - $ayahKey';
  }

  @override
  String tafsirNotAvailable(String ayahKey) {
    return '$ayahKey 的塔夫西尔不可用';
  }

  @override
  String tafsirFoundAt(String anotherAyahLinkKey) {
    return '塔夫西尔可在：$anotherAyahLinkKey';
  }

  @override
  String tafsirJumpTo(String anotherAyahLinkKey) {
    return '跳转到 $anotherAyahLinkKey';
  }

  @override
  String get hizb => '希兹布';

  @override
  String get juz => '朱兹';

  @override
  String get page => '页';

  @override
  String get ruku => '鲁库';

  @override
  String get languageSettings => '语言设置';

  @override
  String surahAyah(String surahName, String ayahKey) {
    return '$surahName $ayahKey';
  }

  @override
  String ayahsCount(String count) {
    return '$count 经节';
  }

  @override
  String get saveAndDownload => '保存并下载';

  @override
  String get appSetup => 'App Setup';

  @override
  String get appLanguage => '应用语言';

  @override
  String get selectAppLanguage => '选择应用语言...';

  @override
  String get pleaseSelectOne => '请选择一个';

  @override
  String get quranTranslationLanguage => '古兰经翻译语言';

  @override
  String get selectTranslationLanguage => '选择翻译语言...';

  @override
  String get quranTranslationBook => '古兰经翻译书籍';

  @override
  String get selectTranslationBook => '选择翻译书籍...';

  @override
  String get quranTafsirLanguage => '古兰经塔夫西尔语言';

  @override
  String get selectTafsirLanguage => '选择塔夫西尔语言...';

  @override
  String get quranTafsirBook => '古兰经塔夫西尔书籍';

  @override
  String get selectTafsirBook => '选择塔夫西尔书籍...';

  @override
  String get quranScriptAndStyle => '古兰经字体与风格';

  @override
  String get justAMoment => '稍等片刻...';

  @override
  String processProgress(String processName, String percentage) {
    return '$processName $percentage';
  }

  @override
  String get success => '成功';

  @override
  String get retry => '重试';

  @override
  String get unableToDownloadResources => '无法下载资源...\n出了点问题';

  @override
  String get downloadingSegmentedQuranRecitation => '正在下载逐字古兰经诵读';

  @override
  String get processingSegmentedQuranRecitation => '正在处理逐字古兰经诵读';

  @override
  String get footnote => '脚注';

  @override
  String get tafsir => '塔夫西尔';

  @override
  String get wordByWord => '逐字';

  @override
  String get pleaseSelectRequiredOption => '请选择所需选项';

  @override
  String get rememberHomeTab => '记住首页标签';

  @override
  String get rememberHomeTabSubtitle => '应用将记住首页中最后打开的标签。';

  @override
  String get wakeLock => '保持屏幕常亮';

  @override
  String get wakeLockSubtitle => '防止屏幕自动关闭。';

  @override
  String get settings => '设置';

  @override
  String get appTheme => '应用主题';

  @override
  String get quranStyle => '古兰经风格';

  @override
  String get changeTheme => '更改主题';

  @override
  String get verseCount => '经节数：';

  @override
  String get translation => '翻译';

  @override
  String get tafsirNotFound => '未找到';

  @override
  String get moreInfo => '更多信息';

  @override
  String get playAudio => '播放音频';

  @override
  String get preview => '预览';

  @override
  String get loading => '加载中...';

  @override
  String get errorFetchingAddress => '获取地址出错';

  @override
  String get addressNotAvailable => '地址不可用';

  @override
  String get latitude => '纬度：';

  @override
  String get longitude => '经度：';

  @override
  String get name => '名称：';

  @override
  String get location => '位置：';

  @override
  String get parameters => '参数：';

  @override
  String get selectCalculationMethod => '选择祈祷时间计算方法';

  @override
  String get shareSelectAyahs => '分享选中的经节';

  @override
  String get selectionEmpty => '未选择任何经文';

  @override
  String get generatingImagePleaseWait => '生成图像... 请稍等';

  @override
  String get asImage => '作为图像';

  @override
  String get asText => '作为文本';

  @override
  String get playFromSelectedAyah => '从选中的经节播放';

  @override
  String get toTafsir => '到塔夫西尔';

  @override
  String get selectAyah => '选择经节';

  @override
  String get toAyah => '到经节';

  @override
  String get searchForASurah => '搜索章节';

  @override
  String get bugReportTitle => 'bug报告';

  @override
  String get audioCached => '音频已缓存';

  @override
  String get others => '其他';

  @override
  String get quranTranslationAyahOneMustEnabled => '古兰经|翻译|经节，必须启用一个';

  @override
  String get quranFontSize => '古兰经字体大小';

  @override
  String get quranLineHeight => '古兰经行高';

  @override
  String get translationAndTafsirFontSize => '翻译与塔夫西尔字体大小';

  @override
  String get quranAyah => '古兰经经节';

  @override
  String get topToolbar => '顶部工具栏';

  @override
  String get keepOpenWordByWord => '保持逐字打开';

  @override
  String get wordByWordHighlight => '逐字高亮';

  @override
  String get quranScriptSettings => '古兰经字体设置';

  @override
  String surahName(String nameSimple) {
    return '$nameSimple';
  }

  @override
  String get pageNumber => '页码：';

  @override
  String get quranResources => '古兰经资源';

  @override
  String alreadySelected(String name) {
    return '语言 \'$name\' 已选中。';
  }

  @override
  String get unableToGetCompassData => '无法获取罗盘数据';

  @override
  String get deviceDoesNotHaveSensors => '设备没有传感器！';

  @override
  String get north => '北';

  @override
  String get east => '东';

  @override
  String get south => '南';

  @override
  String get west => '西';

  @override
  String get address => '地址：';

  @override
  String get change => '更改';

  @override
  String get calculationMethod => '计算方法：';

  @override
  String get downloadPrayerTime => '下载礼拜时间';

  @override
  String get calculationMethodsListEmpty => '计算方法列表为空。';

  @override
  String get noCalculationMethodWithLocationData => '找不到带有位置数据的计算方法。';

  @override
  String get prayerSettings => '礼拜设置';

  @override
  String get reminderSettings => '提醒设置';

  @override
  String get adjustReminderTime => '调整提醒时间';

  @override
  String get enforceAlarmSound => '强制闹铃声音';

  @override
  String get enforceAlarmSoundDescription =>
      '如果启用，此功能将以此处设置的音量播放闹铃，即使手机声音很低。这确保您不会因手机音量低而错过闹铃。';

  @override
  String get volume => '音量';

  @override
  String get atPrayerTime => '在礼拜时间';

  @override
  String minBefore(int minutes) {
    return '$minutes 分钟前';
  }

  @override
  String minAfter(int minutes) {
    return '$minutes 分钟后';
  }

  @override
  String prayerTimeIsAt(String prayerName, String prayerTime) {
    return '$prayerName 在 $prayerTime';
  }

  @override
  String itsTimeOf(String prayerName) {
    return '现在是 $prayerName 的时间';
  }

  @override
  String get stopTheAdhan => '停止宣礼';

  @override
  String dateFoundEmpty(String date) {
    return '$date 为空';
  }

  @override
  String get today => '今天';

  @override
  String get left => '剩余';

  @override
  String reminderAdded(String prayerName) {
    return '$prayerName 的提醒已添加';
  }

  @override
  String get allowNotificationPermission => '请允许通知权限以使用此功能';

  @override
  String reminderRemoved(String prayerName) {
    return '$prayerName 的提醒已移除';
  }

  @override
  String get getPrayerTimesAndQibla => '获取礼拜时间和克尔白方向';

  @override
  String get getPrayerTimesAndQiblaDescription => '为任何给定位置计算礼拜时间和克尔白方向。';

  @override
  String get getFromGPS => '从 GPS 获取';

  @override
  String get or => '或';

  @override
  String get selectYourCity => '选择您的城市';

  @override
  String get noteAboutGPS => '注意：如果您不想使用 GPS 或觉得不安全，您可以选择您的城市。';

  @override
  String get downloadingLocationResources => '下载位置资源...';

  @override
  String get somethingWentWrong => '出了点问题';

  @override
  String get selectYourCountry => '选择您的国家';

  @override
  String get searchForACountry => '搜索国家';

  @override
  String get selectYourAdministrator => '选择您的行政区';

  @override
  String get searchForAnAdministrator => '搜索行政区';

  @override
  String get searchForACity => '搜索城市';

  @override
  String get pleaseEnableLocationService => '请启用位置服务';

  @override
  String get donateUs => '捐赠我们';

  @override
  String get underDevelopment => '开发中';

  @override
  String get versionLoading => '加载中...';

  @override
  String get alQuran => '古兰经';

  @override
  String get mainMenu => '主菜单';

  @override
  String get notes => '笔记';

  @override
  String get pinned => '已固定';

  @override
  String get jumpToAyah => '跳转到经节';

  @override
  String get shareMultipleAyah => '分享多个经节';

  @override
  String get shareThisApp => '分享此应用';

  @override
  String get giveRating => '给予评分';

  @override
  String get bugReport => 'bug报告';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get aboutTheApp => '关于应用';

  @override
  String get resetTheApp => '重置应用';

  @override
  String get resetAppWarningTitle => '重置应用数据';

  @override
  String get resetAppWarningMessage => '您确定要重置应用吗？所有数据将丢失，您需要从头设置应用。';

  @override
  String get cancel => '取消';

  @override
  String get reset => '重置';

  @override
  String get shareAppSubject => '看看这个古兰经应用！';

  @override
  String shareAppBody(String appLink) {
    return '阿萨拉姆阿拉伊库姆！看看这个古兰经应用，用于日常阅读和反思。它帮助与安拉的话语连接。在此下载：$appLink';
  }

  @override
  String get openDrawerTooltip => '打开抽屉';

  @override
  String get quran => '古兰经';

  @override
  String get prayer => '礼拜';

  @override
  String get qibla => '克尔白';

  @override
  String get audio => '音频';

  @override
  String get surah => '章节';

  @override
  String get pages => '页';

  @override
  String get note => '笔记：';

  @override
  String get linkedAyahs => '链接经节：';

  @override
  String get emptyNoteCollection => '此笔记集合为空。\n添加一些笔记以在此处查看。';

  @override
  String get emptyPinnedCollection => '尚未固定经节到此集合。\n固定经节以在此处查看。';

  @override
  String get noContentAvailable => '无可用内容。';

  @override
  String failedToLoadCollections(String error) {
    return '加载集合失败：$error';
  }

  @override
  String searchByCollectionName(String collectionType) {
    return '按 $collectionType 名称搜索...';
  }

  @override
  String get sortBy => '排序方式';

  @override
  String noCollectionAddedYet(String collectionType) {
    return '尚未添加 $collectionType';
  }

  @override
  String pinnedItemsCount(int count) {
    return '$count 个固定项';
  }

  @override
  String notesCount(int count) {
    return '$count 个笔记';
  }

  @override
  String get emptyNameNotAllowed => '不允许空名称';

  @override
  String updatedTo(String collectionName) {
    return '更新为 $collectionName';
  }

  @override
  String get changeName => '更改名称';

  @override
  String get changeColor => '更改颜色';

  @override
  String get colorUpdated => '颜色已更新';

  @override
  String collectionDeleted(String collectionName) {
    return '$collectionName 已删除';
  }

  @override
  String get delete => '删除';

  @override
  String get save => '保存';

  @override
  String get collectionNameCannotBeEmpty => '集合名称不能为空。';

  @override
  String get addedNewCollection => '添加新集合';

  @override
  String ayahCount(int count) {
    return '$count 经节';
  }

  @override
  String get byNameAtoZ => '名称 A-Z';

  @override
  String get byNameZtoA => '名称 Z-A';

  @override
  String get byElementNumberAscending => '元素编号升序';

  @override
  String get byElementNumberDescending => '元素编号降序';

  @override
  String get byUpdateDateAscending => '更新日期升序';

  @override
  String get byUpdateDateDescending => '更新日期降序';

  @override
  String get byCreateDateAscending => '创建日期升序';

  @override
  String get byCreateDateDescending => '创建日期降序';

  @override
  String get translationNotFound => '翻译未找到';

  @override
  String get translationTitle => '翻译：';

  @override
  String get footNoteTitle => '脚注：';

  @override
  String get wordByWordTranslation => '逐字翻译：';

  @override
  String get tafsirButton => '塔夫西尔';

  @override
  String get shareButton => '分享';

  @override
  String get addNoteButton => '添加笔记';

  @override
  String get pinToCollectionButton => '固定到集合';

  @override
  String get shareAsText => '作为文本分享';

  @override
  String get copiedWithTafsir => '已复制带塔夫西尔';

  @override
  String get shareAsImage => '作为图像分享';

  @override
  String get shareWithTafsir => '带塔夫西尔分享';

  @override
  String get notFound => '未找到';

  @override
  String get noteContentCannotBeEmpty => '笔记内容不能为空。';

  @override
  String get noteSavedSuccessfully => '笔记保存成功！';

  @override
  String get selectCollections => '选择集合';

  @override
  String get addNote => '添加笔记';

  @override
  String get writeCollectionName => '写入集合名称...';

  @override
  String get noCollectionsYetAddANewOne => '尚未有集合。添加一个新的！';

  @override
  String get pleaseWriteYourNoteFirst => '请先写您的笔记。';

  @override
  String get noCollectionSelected => '未选择集合';

  @override
  String get saveNote => '保存笔记';

  @override
  String get nextSelectCollections => '下一步：选择集合';

  @override
  String get addToPinned => '添加到固定';

  @override
  String get pinnedSavedSuccessfully => '固定保存成功！';

  @override
  String get savePinned => '保存固定';

  @override
  String get closeAudioController => '关闭音频控制器';

  @override
  String get previous => '上一个';

  @override
  String get rewind => '倒回';

  @override
  String get fastForward => '快进';

  @override
  String get playNextAyah => '播放下一个经节';

  @override
  String get repeat => '重复';

  @override
  String get playAsPlaylist => '作为播放列表播放';

  @override
  String style(String style) {
    return '风格：$style';
  }

  @override
  String get stopAndClose => '停止并关闭';

  @override
  String get play => '播放';

  @override
  String get pause => '暂停';

  @override
  String get selectReciter => '选择朗诵者';

  @override
  String source(String source) {
    return '来源：$source';
  }

  @override
  String get newText => '新';

  @override
  String get more => '更多：';

  @override
  String get cacheNotFound => '缓存未找到';

  @override
  String get cacheSize => '缓存大小';

  @override
  String error(String error) {
    return '错误：$error';
  }

  @override
  String get clean => '清理';

  @override
  String get lastModified => '最后修改';

  @override
  String get oneYearAgo => '1 年前';

  @override
  String monthsAgo(String number) {
    return '$number 个月前';
  }

  @override
  String weeksAgo(String number) {
    return '$number 周前';
  }

  @override
  String daysAgo(String number) {
    return '$number 天前';
  }

  @override
  String hoursAgo(int hour) {
    return '$hour 小时前';
  }

  @override
  String get aboutAlQuran => '关于古兰经';

  @override
  String get appFullName => '古兰经（塔夫西尔、礼拜、克尔白、音频）';

  @override
  String get appDescription =>
      '一款全面的伊斯兰应用，支持 Android、iOS、MacOS、Web、Linux 和 Windows，提供古兰经阅读带塔夫西尔和多种翻译（包括逐字）、全球礼拜时间带通知、克尔白罗盘，以及同步逐字音频朗诵。';

  @override
  String get dataSourcesNote =>
      '注意：古兰经文本、塔夫西尔、翻译和音频资源来源于 Quran.com、Everyayah.com 和其他验证的开源。';

  @override
  String get adFreePromise => '此应用是为寻求安拉喜悦而构建。因此，它现在和永远完全无广告。';

  @override
  String get coreFeatures => '核心功能';

  @override
  String get coreFeaturesDescription => '探索使古兰经 v3 成为您日常伊斯兰实践不可或缺工具的关键功能：';

  @override
  String get prayerTimesTitle => '礼拜时间与警报';

  @override
  String get prayerTimesDescription => '使用各种计算方法为全球任何位置提供准确的礼拜时间。设置带宣礼通知的提醒。';

  @override
  String get qiblaDirectionTitle => '克尔白方向';

  @override
  String get qiblaDirectionDescription => '使用清晰准确的罗盘视图轻松找到克尔白方向。';

  @override
  String get translationTafsirTitle => '古兰经翻译与塔夫西尔';

  @override
  String get translationTafsirDescription =>
      '访问 120+ 翻译书籍（包括逐字）支持 69 种语言，以及 30+ 塔夫西尔书籍。';

  @override
  String get wordByWordAudioTitle => '逐字音频与高亮';

  @override
  String get wordByWordAudioDescription => '跟随同步逐字音频朗诵和高亮，提供沉浸式学习体验。';

  @override
  String get ayahAudioRecitationTitle => '经节音频朗诵';

  @override
  String get ayahAudioRecitationDescription => '听取来自 40+ 著名朗诵者的完整经节朗诵。';

  @override
  String get notesCloudBackupTitle => '笔记带云备份';

  @override
  String get notesCloudBackupDescription => '保存个人笔记和反思，安全备份到云（功能开发中/即将推出）。';

  @override
  String get crossPlatformSupportTitle => '跨平台支持';

  @override
  String get crossPlatformSupportDescription =>
      '支持 Android、Web、Linux 和 Windows。';

  @override
  String get backgroundAudioPlaybackTitle => '后台音频播放';

  @override
  String get backgroundAudioPlaybackDescription => '即使应用在后台，也继续听取古兰经朗诵。';

  @override
  String get audioDataCachingTitle => '音频与数据缓存';

  @override
  String get audioDataCachingDescription => '通过强大的音频和古兰经数据缓存改善播放和离线能力。';

  @override
  String get minimalisticInterfaceTitle => '简约干净界面';

  @override
  String get minimalisticInterfaceDescription => '易于导航的界面，专注于用户体验和可读性。';

  @override
  String get optimizedPerformanceTitle => '优化性能与大小';

  @override
  String get optimizedPerformanceDescription => '一款功能丰富的应用，设计为轻量级和高性能。';

  @override
  String get languageSupport => '语言支持';

  @override
  String get languageSupportDescription => '此应用旨在为全球观众提供支持，以下语言（并持续添加更多）：';

  @override
  String get technologyAndResources => '技术和资源';

  @override
  String get technologyAndResourcesDescription => '此应用使用前沿技术和可靠资源构建：';

  @override
  String get flutterFrameworkTitle => 'Flutter 框架';

  @override
  String get flutterFrameworkDescription =>
      '使用 Flutter 构建，提供美丽、本地编译、多平台体验，从单一代码库。';

  @override
  String get advancedAudioEngineTitle => '高级音频引擎';

  @override
  String get advancedAudioEngineDescription =>
      '由 `just_audio` 和 `just_audio_background` Flutter 包提供支持，用于强大的音频播放和控制。';

  @override
  String get reliableQuranDataTitle => '可靠古兰经数据';

  @override
  String get reliableQuranDataDescription =>
      '古兰经文本、翻译、塔夫西尔和音频来源于验证的开放 API 和数据库，如 Quran.com 和 Everyayah.com。';

  @override
  String get prayerTimeEngineTitle => '礼拜时间引擎';

  @override
  String get prayerTimeEngineDescription =>
      '利用established计算方法提供准确礼拜时间。通知由 `flutter_local_notifications` 和后台任务处理。';

  @override
  String get crossPlatformSupport => '跨平台支持';

  @override
  String get crossPlatformSupportDescription2 => '在各种平台上享受无缝访问：';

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
  String get ourLifetimePromise => '我们的终身承诺';

  @override
  String get lifetimePromiseDescription =>
      '在有生之年，因沙安拉（In Sha Allah），我个人承诺将为本应用提供持续的支持与维护，以确保它长久地成为乌玛（穆斯林群体）有益的资源。';

  @override
  String get fajr => '晨礼';

  @override
  String get sunrise => '日出';

  @override
  String get noon => '中午';

  @override
  String get dhuhr => '晌礼';

  @override
  String get asr => '晡礼';

  @override
  String get sunset => '日落';

  @override
  String get maghrib => '昏礼';

  @override
  String get isha => '宵礼';

  @override
  String get midnight => '午夜';

  @override
  String get alarm => '闹铃';

  @override
  String get notification => '通知';

  @override
  String formattedAddress(
    String subAdministrativeArea,
    String administrativeArea,
    String country,
  ) {
    return '$subAdministrativeArea，$administrativeArea，$country';
  }

  @override
  String get quranScriptTajweed => '泰吉威德';

  @override
  String get quranScriptUthmani => '奥斯曼尼';

  @override
  String get quranScriptIndopak => '印巴';

  @override
  String get sajdaAyah => '叩头经节';

  @override
  String get required => '必需';

  @override
  String get optional => '可选';

  @override
  String get notificationScheduleWarning =>
      '注意：由于手机 OS 后台进程限制，预定通知或提醒可能被错过。例如：Vivo 的 Origin OS、Samsung 的 One UI、Oppo 的 ColorOS 等有时会杀死预定通知或提醒。请检查您的 OS 设置，使应用不受后台进程限制。';

  @override
  String get scrollWithRecitation => '随朗诵滚动';

  @override
  String get quickAccess => '快速访问';

  @override
  String get initiallyScrollAyah => '初始滚动到经节';

  @override
  String get tajweedGuide => '泰吉威德指南';

  @override
  String get scrollWithRecitationDesc => '启用时，古兰经经节将与音频朗诵同步自动滚动。';

  @override
  String get configuration => '配置';

  @override
  String get restoreFromBackup => '从备份恢复';

  @override
  String get history => '历史';

  @override
  String get search => '搜索';

  @override
  String get useAudioStream => '使用音频流';

  @override
  String get useAudioStreamDesc => '直接从互联网流式传输音频，而不是下载。';

  @override
  String get notUseAudioStreamDesc => '下载音频以离线使用并减少数据消耗。';

  @override
  String get audioSettings => '音频设置';

  @override
  String get playbackSpeed => '播放速度';

  @override
  String get playbackSpeedDesc => '调整古兰经朗诵的速度。';

  @override
  String get waitForCurrentDownloadToFinish => '请等待当前下载完成。';

  @override
  String get areYouSure => '您确定吗？';

  @override
  String get checkYourInternetConnection => '检查您的互联网连接。';

  @override
  String audioDownloadAlert(int requiredDownload, int totalVersesCount) {
    return '需要下载 $requiredDownload 个经节，共 $totalVersesCount 个。';
  }

  @override
  String get download => '下载';

  @override
  String get audioDownload => '音频下载';

  @override
  String get am => '上午';

  @override
  String get pm => '下午';

  @override
  String get optimizingQuranScript => '优化古兰经字体';

  @override
  String get supportOnGithub => '在 GitHub 上支持';

  @override
  String get forbiddenSalatTimes => '禁止祈祷的时间';

  @override
  String get prayerTimes => '祈祷时间';

  @override
  String get hanafi => '哈纳菲';

  @override
  String get shafie => '沙斐仪';

  @override
  String get suhurEnd => '封斋时间';

  @override
  String get iftarStart => '开斋时间';

  @override
  String get tahajjudStart => '夜间祷告开始';

  @override
  String get tahajjud => '夜间祷告';

  @override
  String get dhuha => '杜哈';

  @override
  String get indopakFont => '印巴字体';

  @override
  String get uthmaniFont => '奥斯曼字体';

  @override
  String get close => '关闭';

  @override
  String get goToSettings => '前往设置';

  @override
  String get scriptSettingsUpdated => '脚本设置已更新';

  @override
  String get scriptSettingsUpdatedDescription => '我们简化了脚本选项并添加了更多字体。';

  @override
  String get enterPageNumber => '输入 1 到 604 之间的页码';

  @override
  String get deleteMushafData => '删除 Mushaf 数据';

  @override
  String get deleteMushafDataDescription => '您确定要删除所有 Mushaf 数据吗？';

  @override
  String get invalidPage => '无效页码 (1-604)';

  @override
  String get goToPage => '前往页面';

  @override
  String get resources => '资源';

  @override
  String get mushaf => '麦斯哈夫';

  @override
  String get circleJojomInQuranScript => '古兰经手稿中的圆形静符';

  @override
  String get copy => '复制';

  @override
  String get share => '分享';

  @override
  String get warningMessageOnIndopakTajweedEnable =>
      '我们在某些字体的印巴变音符号颜色上发现了一些渲染问题。因此，您可能会看到脚本颜色渲染的不一致。您确定要在印巴文上应用变音符号吗？';

  @override
  String get apply => '应用';

  @override
  String get warning => '警告';

  @override
  String get hijri => '回历';

  @override
  String get gregorian => '公历';

  @override
  String get prayerTimesCalender => '祈祷时间日历';

  @override
  String get allowLocation => '允许位置';

  @override
  String get allowLocationDescription => '自动更新祈祷时间。';

  @override
  String get manualLocation => '手动位置';

  @override
  String get manualLocationDescription => '手动选择国家和城市。如果您更改城市，则需要更新位置。';

  @override
  String get selectLocation => '选择位置';

  @override
  String get selectCountry => '选择国家';

  @override
  String get selectCity => '选择城市';

  @override
  String get sunRising => '日出';

  @override
  String get sunSetting => '日落';

  @override
  String get sunTopOfTheHead => '太阳当头';

  @override
  String get salatTime => '礼拜时间';

  @override
  String get forbiddenSalatTime => '被禁止的礼拜时间';

  @override
  String get translationDatabase => '翻译数据库';

  @override
  String get translationDatabaseSubtitle => '正在下载所选的翻译文本';

  @override
  String get tafsirCommentary => '塔夫西尔解经';

  @override
  String get tafsirCommentarySubtitle => '正在准备塔夫西尔资源';

  @override
  String get wordByWordAnalysis => '逐字分析';

  @override
  String get wordByWordAnalysisSubtitle => '正在设置词汇拆解';

  @override
  String get audioRecitationSegments => '音频诵读片段';

  @override
  String get audioRecitationSegmentsSubtitle => '正在配置经文时间片段';

  @override
  String get locationQiblaMetadata => '位置与朝向元数据';

  @override
  String get locationQiblaMetadataSubtitle => '正在下载全球城市位置数据';

  @override
  String get preparingResources => '正在准备资源...';

  @override
  String get setupCompletedOpeningQuran => '设置完成！正在打开古兰经...';

  @override
  String get unexpectedErrorSetup => '设置过程中发生意外错误。';

  @override
  String get heading => '朝向';

  @override
  String get alignedWithKaaba => '已对准克尔白';

  @override
  String turnRight(Object degrees) {
    return '向右旋转 $degrees°';
  }

  @override
  String turnLeft(Object degrees) {
    return '向左旋转 $degrees°';
  }

  @override
  String get streamingAndNetwork => '流媒体与网络';

  @override
  String get next => '下一个';

  @override
  String get now => '现在';

  @override
  String get current => '当前';

  @override
  String get active => '活跃';

  @override
  String get activeNow => '当前活跃';

  @override
  String get hours => '小时';

  @override
  String get minutes => '分钟';

  @override
  String get seconds => '秒';

  @override
  String get fastingAndVoluntaryTimes => '斋戒与副功拜时间';

  @override
  String get imsak => '封斋/禁食时间';

  @override
  String get ishraqAndDuha => '日出拜与杜哈拜';

  @override
  String get lastThirdOfNight => '后半夜/最后三分之一夜';

  @override
  String get awqatAlNahy => '禁止礼拜时间';

  @override
  String get forbiddenSunriseDescription => '从日出至太阳升高一枪之高（约15分钟）';

  @override
  String get forbiddenNoonDescription => '太阳处于正中天顶直至偏西（约8分钟）';

  @override
  String get forbiddenSunsetDescription => '太阳泛黄直至完全落山（约15分钟）';

  @override
  String get forbiddenTimesHadith =>
      'According to authentic Hadith in Sahih Muslim (832), \'Uqbah ibn \'Amir al-Juhani said:\n\n\"There are three times at which the Messenger of Allah (peace and blessings be upon him) forbade us to pray or to bury our dead:\n1. When the sun begins to rise until it is fully risen (~15 mins after sunrise).\n2. When the sun is at its height at midday until it has passed the meridian (~8-10 mins before Dhuhr).\n3. When the sun begins to set until it has completely set (~15 mins before Maghrib).\"';

  @override
  String get readMoreOnIslamQA => '在IslamQA上阅读完整教法裁决';

  @override
  String get asrJurisprudence => '晡礼教法学派（麦兹海布）';

  @override
  String get shafieDescription => '通例（沙斐仪、马立克、罕百里）';

  @override
  String get hanafiDescription => '哈乃斐学派';

  @override
  String get shafieShadow => '通例（影子1倍）';

  @override
  String get hanafiShadow => '哈乃斐（影子2倍）';

  @override
  String get calculationAndJurisprudence => '计算方法与教法学派';

  @override
  String get notificationsAndAudio => '通知与音频';

  @override
  String get enablePrayerReminders => '开启礼拜提醒';

  @override
  String get enablePrayerRemindersDescription => '接收所有即将到来的礼拜时间通知提醒。';

  @override
  String get adjustReminderTimingDescription => '调整各番拜功的提醒时间（相对于实际时间的 +/- 分钟）。';

  @override
  String get exactTime => '准时';

  @override
  String actualTime(String time) {
    return '实际时间：$time';
  }

  @override
  String get jumpToToday => '跳转到今天';

  @override
  String get dateAndHijri => '公历 / 伊斯兰历';

  @override
  String get selectedLocation => '已选位置';

  @override
  String nextPrayerLabel(String prayerName) {
    return '下一番：$prayerName';
  }

  @override
  String currentPrayerLabel(String prayerName) {
    return '当前：$prayerName';
  }

  @override
  String startsAt(String prayerName, String time) {
    return '$prayerName 开始于 $time';
  }

  @override
  String get continueReading => '继续阅读';

  @override
  String get lastRead => '上次阅读';

  @override
  String get resume => '继续';

  @override
  String get startReading => '开始阅读';

  @override
  String get verses => '节';

  @override
  String get ayah => '节';

  @override
  String get edit => '编辑';

  @override
  String get searchAll => '全部';

  @override
  String get searchArabic => '阿拉伯语';

  @override
  String get searchQuranHint => 'Search Quran, Surah, 2:255, Translation...';

  @override
  String get searchFiltersAndOptions => '搜索过滤器与选项';

  @override
  String get exactPhrase => '精确短语';

  @override
  String surahsFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '找到 $countString 个苏拉',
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
      other: '找到 $countString 条经文',
    );
    return '$_temp0';
  }

  @override
  String noMatchingSurahs(String query) {
    return 'No Surahs matching \"$query\"';
  }

  @override
  String get noResultsFound => '未找到结果';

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
  String get noActiveShortcuts => '未找到活动快捷方式';

  @override
  String get customize => '自定义';

  @override
  String get bismillahPreview => '太斯米预览';

  @override
  String get tajweedRules => '古兰经诵读规则';

  @override
  String get makki => '麦加降示';

  @override
  String get madani => '麦地那降示';

  @override
  String get exactPhraseMatch => '精确短语匹配';

  @override
  String get matchExactWordsDesc => '按连续顺序匹配确切单词';

  @override
  String get filterBySurah => '按苏拉筛选';

  @override
  String get all114SurahsEntireQuran => '全部 114 个苏拉（整本古兰经）';

  @override
  String get revelationType => '降示地点';

  @override
  String get searchInTranslations => '在译文中搜索';

  @override
  String get searchInTafsirs => '在经注中搜索';

  @override
  String activeCount(int selected, int total) {
    return '$selected/$total 项启用';
  }

  @override
  String get recentSearches => '最近搜索';

  @override
  String get clearAll => '清除全部';

  @override
  String get searchGuideTitle => '搜索古兰经';

  @override
  String get searchGuideDescription => '通过苏拉名称、经文编号（例如 2:255）或译文及经注中的词语进行搜索。';

  @override
  String get madani15Line => '15行麦地那版';

  @override
  String get totalPagesCount => '604页';

  @override
  String get wordAudio => '逐词音频';

  @override
  String get offlineReady => '支持离线';

  @override
  String get vectorFonts => '矢量字体';

  @override
  String get madaniMushafLayout => '麦地那穆斯哈夫布局';

  @override
  String get kfgqpcDescription => '法赫德国王古兰经印刷厂 (V4)';

  @override
  String get downloadingMushafPackage => '正在下载穆斯哈夫数据包...';

  @override
  String get extractingAndInstallingData => '正在解压并安装数据...';

  @override
  String get settingUpOfflinePages => '正在设置离线页面...';

  @override
  String get fetchingLayoutArchive => '正在获取排版压缩包...';

  @override
  String get keepAppOpenDuringDownload => '下载完成前请保持应用处于打开状态。';

  @override
  String get downloadFailed => '下载失败';

  @override
  String get retryDownload => '重试下载';

  @override
  String get packageSize => '数据包大小';

  @override
  String get loadingMushafPage => '正在加载穆斯哈夫页面...';

  @override
  String get quickPageJump => '快速页面跳转';

  @override
  String get searchSurahHint => '按名称或编号搜索苏拉...';

  @override
  String get fullscreen => '全屏';

  @override
  String get back => '返回';

  @override
  String get script => '字体';

  @override
  String get muted => '静音';

  @override
  String get alerts => '提醒';

  @override
  String get off => '关闭';

  @override
  String get on => '开启';

  @override
  String get homeAndLockWidgets => '主屏幕和锁定屏幕小组件';

  @override
  String get glanceableWidgets => '一览小组件';

  @override
  String get glanceableWidgetsDesc => '在主屏幕和锁定屏幕上显示每日经文和礼拜时间。';

  @override
  String get ayahWidgetDisplayMode => '经文小组件显示模式';

  @override
  String get dailyInspiringAyah => '每日启迪经文（精选）';

  @override
  String get dailyInspiringAyahDesc => '每天午夜更新，精选365+篇深刻经文。';

  @override
  String get lastReadAyah => '上次阅读经文';

  @override
  String get lastReadAyahDesc => '与您最新的阅读位置同步，一键快速继续阅读。';

  @override
  String get pinnedCustomVerse => '固定自定义经文';

  @override
  String get randomDailyAyah => '随机每日经文';

  @override
  String get randomDailyAyahDesc => '每天随机选择一篇经文，带来崭新的感悟与思考。';

  @override
  String get updateAllWidgetsNow => '立即更新所有小组件';

  @override
  String get widgetsUpdatedSuccessfully => '小组件已成功更新！';

  @override
  String get ayahPinnedToWidgets => '经文已固定到主屏幕和锁定屏幕小组件！';

  @override
  String get pinToWidgets => '固定到小组件';

  @override
  String get selectPinnedAyah => '选择固定经文';

  @override
  String get saveAndApplyToWidget => '保存并应用到小组件';

  @override
  String get howToAddWidgets => '如何添加小组件';

  @override
  String get customizeWidgetAyahAndPrayers => '自定义小组件经文和礼拜';

  @override
  String get customizeWidgetAyahAndPrayersDesc => '在每日精选、上次阅读或自定义固定经文之间进行选择';

  @override
  String get accountAndSync => '账户与云端同步';

  @override
  String get signIn => '登录';

  @override
  String get signUp => '创建账户';

  @override
  String get signOut => '退出登录';

  @override
  String get deleteAccount => '删除账户和数据';

  @override
  String get deleteAccountTitle => '删除账户？';

  @override
  String get deleteAccountWarning => '这将永久删除您的账户以及云端同步的所有笔记、书签和阅读历史记录。此操作无法撤消。';

  @override
  String get deleteAccountConfirm => '是的，删除全部';

  @override
  String get syncNow => '立即同步';

  @override
  String get syncing => '正在同步...';

  @override
  String get syncSuccess => '数据同步成功！';

  @override
  String get syncFailed => '同步失败。请检查您的网络连接。';

  @override
  String get googleSignIn => '通过 Google 继续';

  @override
  String get email => '电子邮箱';

  @override
  String get password => '密码';

  @override
  String get fullName => '全名';

  @override
  String get forgotPassword => '忘记密码？';

  @override
  String get sendResetLink => '发送重置链接';

  @override
  String get resetPasswordEmailSent => '密码重置链接已发送到您的邮箱！';

  @override
  String get continueAsGuest => '以访客身份继续';

  @override
  String get alreadyHaveAccount => '已有账户？登录';

  @override
  String get dontHaveAccount => '还没有账户？注册';

  @override
  String get privacyPolicyNotice => '继续操作即表示您同意我们的服务条款和隐私政策。';

  @override
  String get guestUser => '访客用户';

  @override
  String get syncedCloudBackup => '云端同步';

  @override
  String get syncedCloudBackupDesc => '在所有设备上同步您的笔记、图钉和阅读历史记录。';

  @override
  String get alHadith => '圣训';

  @override
  String get hadithCompanion => '伴侣';

  @override
  String get hadithCompanionDesc => '布哈里圣训实录、穆斯林圣训实录及权威圣训集。';

  @override
  String get open => '打开';

  @override
  String get install => '安装';

  @override
  String get companionApps => '配套应用';

  @override
  String get hadithCollectionsBrief => '布哈里、穆斯林等';

  @override
  String get explore => '探索';

  @override
  String get ourIslamicCompanionApps => '我们的伊斯兰配套应用';

  @override
  String get ourIslamicCompanionAppsDesc =>
      '完全为了真主的喜悦（持久的施舍）而开发，为穆斯林群体提供100%免费且无广告的体验。';

  @override
  String get reminderRingtone => '提醒声音';

  @override
  String get chooseRingtone => '选择铃声';

  @override
  String get chooseRingtoneDescription => '从系统声音或设备音频中选择';

  @override
  String get defaultSound => '应用默认 (notification_sound.wav)';

  @override
  String get systemNotification => '系统默认通知';

  @override
  String get systemAlarm => '系统默认闹钟';

  @override
  String get systemRingtone => '系统电话铃声';

  @override
  String get previewSound => '试听声音';

  @override
  String get stopPreview => '停止试听';

  @override
  String get testNotification => '发送测试通知';

  @override
  String get testNotificationSent => '测试通知已发送！请查看您的通知。';

  @override
  String get quickPresets => '快速预设';

  @override
  String get reminderModeOff => '关闭';

  @override
  String get reminderModeNotification => '通知';

  @override
  String get reminderModeAlarm => '闹钟';

  @override
  String get testAlarm => '测试闹钟';

  @override
  String get testAlarmSent => '已发送全屏闹钟测试';

  @override
  String get stopAlarm => '停止闹钟';

  @override
  String get snooze => '稍后提醒';

  @override
  String get snoozed10Min => '已稍后提醒10分钟';

  @override
  String get fullScreenAlarmPermission => '全屏闹钟权限';

  @override
  String get fullScreenAlarmPermissionDesc => '允许闹钟在手机锁定时唤醒屏幕';

  @override
  String get grantPermission => '授予权限';

  @override
  String get adhanSound => '宣礼声';

  @override
  String get batteryOptimizationTitle => '电池优化豁免';

  @override
  String get batteryOptimizationDesc => '允许应用在后台运行，以确保礼拜闹钟准时触发';

  @override
  String get prayerGuidanceSetupTitle => '礼拜提醒指南与设置';

  @override
  String get prayerGuidanceSetupDesc => '配置唤醒闹钟、宣礼声和权限';

  @override
  String get neverMissAPrayer => '绝不错过任何礼拜';

  @override
  String get prayerGuidanceHeaderDesc => '在带宣礼声的全屏闹钟或温和通知之间进行选择';

  @override
  String get howRemindersWork => '提醒如何工作';

  @override
  String get fullScreenAlarmModeTitle => '全屏闹钟';

  @override
  String get fullScreenAlarmModeDesc => '在锁屏上以宣礼声、书法和停止/稍后提醒唤醒屏幕。非常适合晨礼。';

  @override
  String get gentleNotificationModeTitle => '温和通知';

  @override
  String get gentleNotificationModeDesc => '带声音的标准横幅通知。不具侵入性，适合工作时间。';

  @override
  String get presetBalanced => '平衡';

  @override
  String get presetBalancedSubtitle => '晨礼 闹钟 ⏰ + 其他 通知 🔔';

  @override
  String get presetAllAlarms => '全部闹钟';

  @override
  String get presetAllAlarmsSubtitle => '所有礼拜均使用全屏闹钟';

  @override
  String get presetAllNotifications => '全部通知';

  @override
  String get presetAllNotificationsSubtitle => '仅温和横幅通知';

  @override
  String get saveAndReturn => '保存并返回';

  @override
  String get saveAndGetStarted => '保存并开始';

  @override
  String get granted => '已授予';

  @override
  String get requiredPermissions => '所需权限';

  @override
  String get skip => '跳过';

  @override
  String get skipForNow => '暂且跳过';

  @override
  String get exactAlarmPermission => '精准闹钟';

  @override
  String get exactAlarmPermissionDesc => '在礼拜时间准时触发通知';

  @override
  String get appDefaultTone => '应用默认铃声';

  @override
  String get systemAlarmTone => '系统闹钟铃声';

  @override
  String get customCoordinatesOrAddress => '自定义坐标 / 地址';

  @override
  String get customCoordinatesOrAddressDesc => '搜索地址或输入经纬度';

  @override
  String get addressOrTownHint => '地址或城镇名称';

  @override
  String get latitudeRangeLabel => '纬度 (-90..90)';

  @override
  String get longitudeRangeLabel => '经度 (-180..180)';

  @override
  String get optionalCityLabelHint => '可选城市 / 标签';

  @override
  String get invalidLatitudeError => '纬度必须在 -90 到 90 之间';

  @override
  String get invalidLongitudeError => '经度必须在 -180 到 180 之间';

  @override
  String get lowCompassAccuracyCalibration => '指南针精度较低 — 请将手机按“8”字形晃动进行校准';

  @override
  String get distanceLabel => '距离';
}
