// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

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
    return '$ayahKey のタフスィールはありません';
  }

  @override
  String tafsirFoundAt(String anotherAyahLinkKey) {
    return 'タフスィールはこちらにあります：$anotherAyahLinkKey';
  }

  @override
  String tafsirJumpTo(String anotherAyahLinkKey) {
    return '$anotherAyahLinkKey に移動';
  }

  @override
  String get hizb => 'ヒズブ';

  @override
  String get juz => 'ジュズ';

  @override
  String get page => 'ページ';

  @override
  String get ruku => 'ルクー';

  @override
  String get languageSettings => '言語設定';

  @override
  String surahAyah(String surahName, String ayahKey) {
    return '$surahName $ayahKey';
  }

  @override
  String ayahsCount(String count) {
    return '$count 節';
  }

  @override
  String get saveAndDownload => '保存してダウンロード';

  @override
  String get appSetup => 'App Setup';

  @override
  String get appLanguage => 'アプリの言語';

  @override
  String get selectAppLanguage => 'アプリの言語を選択...';

  @override
  String get pleaseSelectOne => '一つ選択してください';

  @override
  String get quranTranslationLanguage => 'コーラン翻訳の言語';

  @override
  String get selectTranslationLanguage => '翻訳言語を選択...';

  @override
  String get quranTranslationBook => 'コーラン翻訳書';

  @override
  String get selectTranslationBook => '翻訳書を選択...';

  @override
  String get quranTafsirLanguage => 'コーラン・タフスィールの言語';

  @override
  String get selectTafsirLanguage => 'タフスィールの言語を選択...';

  @override
  String get quranTafsirBook => 'コーラン・タフスィール書';

  @override
  String get selectTafsirBook => 'タフスィール書を選択...';

  @override
  String get quranScriptAndStyle => 'コーランの書体とスタイル';

  @override
  String get justAMoment => 'しばらくお待ちください…';

  @override
  String processProgress(String processName, String percentage) {
    return '$processName $percentage';
  }

  @override
  String get success => '成功';

  @override
  String get retry => '再試行';

  @override
  String get unableToDownloadResources => 'リソースをダウンロードできませんでした…\n問題が発生しました';

  @override
  String get downloadingSegmentedQuranRecitation => '単語ごとのコーラン読誦をダウンロード中';

  @override
  String get processingSegmentedQuranRecitation => '単語ごとのコーラン読誦を処理中';

  @override
  String get footnote => '脚注';

  @override
  String get tafsir => 'タフスィール';

  @override
  String get wordByWord => '単語ごと';

  @override
  String get pleaseSelectRequiredOption => '必要なオプションを選択してください';

  @override
  String get rememberHomeTab => 'ホームタブを記憶';

  @override
  String get rememberHomeTabSubtitle => 'アプリはホーム画面で最後に開いたタブを記憶します。';

  @override
  String get wakeLock => '画面を常にオン';

  @override
  String get wakeLockSubtitle => '画面が自動的にオフになるのを防ぎます。';

  @override
  String get settings => '設定';

  @override
  String get appTheme => 'アプリのテーマ';

  @override
  String get quranStyle => 'コーランのスタイル';

  @override
  String get changeTheme => 'テーマを変更';

  @override
  String get verseCount => '節の数: ';

  @override
  String get translation => '翻訳';

  @override
  String get tafsirNotFound => '見つかりません';

  @override
  String get moreInfo => '詳細情報';

  @override
  String get playAudio => '音声を再生';

  @override
  String get preview => 'プレビュー';

  @override
  String get loading => '読み込み中…';

  @override
  String get errorFetchingAddress => '住所の取得中にエラーが発生しました';

  @override
  String get addressNotAvailable => '住所が利用できません';

  @override
  String get latitude => '緯度: ';

  @override
  String get longitude => '経度: ';

  @override
  String get name => '名前: ';

  @override
  String get location => '場所: ';

  @override
  String get parameters => 'パラメータ: ';

  @override
  String get selectCalculationMethod => '礼拝時間の計算方法を選択';

  @override
  String get shareSelectAyahs => '選択した節を共有';

  @override
  String get selectionEmpty => '節が選択されていません';

  @override
  String get generatingImagePleaseWait => '画像を生成中… お待ちください';

  @override
  String get asImage => '画像として';

  @override
  String get asText => 'テキストとして';

  @override
  String get playFromSelectedAyah => '選択した節から再生';

  @override
  String get toTafsir => 'タフスィールへ';

  @override
  String get selectAyah => '節を選択';

  @override
  String get toAyah => '節へ';

  @override
  String get searchForASurah => 'スーラを検索';

  @override
  String get bugReportTitle => 'バグ報告';

  @override
  String get audioCached => 'オーディオはキャッシュされました';

  @override
  String get others => 'その他';

  @override
  String get quranTranslationAyahOneMustEnabled =>
      'コーラン｜翻訳｜節のいずれか一つを有効にする必要があります';

  @override
  String get quranFontSize => 'コーランのフォントサイズ';

  @override
  String get quranLineHeight => 'コーランの行の高さ';

  @override
  String get translationAndTafsirFontSize => '翻訳とタフスィールのフォントサイズ';

  @override
  String get quranAyah => 'コーランの節';

  @override
  String get topToolbar => '上部ツールバー';

  @override
  String get keepOpenWordByWord => '単語ごとの表示を開いたままにする';

  @override
  String get wordByWordHighlight => '単語ごとのハイライト';

  @override
  String get quranScriptSettings => 'コーラン書体の設定';

  @override
  String surahName(String nameSimple) {
    return '$nameSimple';
  }

  @override
  String get pageNumber => 'ページ: ';

  @override
  String get quranResources => 'コーランのリソース';

  @override
  String alreadySelected(String name) {
    return '言語「$name」はすでに選択されています。';
  }

  @override
  String get unableToGetCompassData => 'コンパスのデータを取得できません';

  @override
  String get deviceDoesNotHaveSensors => 'このデバイスにはセンサーがありません！';

  @override
  String get north => '北';

  @override
  String get east => '東';

  @override
  String get south => '南';

  @override
  String get west => '西';

  @override
  String get address => '住所: ';

  @override
  String get change => '変更';

  @override
  String get calculationMethod => '計算方法: ';

  @override
  String get downloadPrayerTime => '礼拝時間をダウンロード';

  @override
  String get calculationMethodsListEmpty => '計算方法のリストは空です。';

  @override
  String get noCalculationMethodWithLocationData =>
      '位置情報データを持つ計算方法が見つかりませんでした。';

  @override
  String get prayerSettings => '礼拝設定';

  @override
  String get reminderSettings => 'リマインダー設定';

  @override
  String get adjustReminderTime => 'リマインダー時間を調整';

  @override
  String get enforceAlarmSound => 'アラーム音を強制';

  @override
  String get enforceAlarmSoundDescription =>
      '有効にすると、携帯電話の音量が低くても、ここで設定した音量でアラームが再生されます。これにより、携帯電話の音量が低いためにアラームを逃すことがなくなります。';

  @override
  String get volume => '音量';

  @override
  String get atPrayerTime => '礼拝の時間に';

  @override
  String minBefore(int minutes) {
    return '$minutes 分前';
  }

  @override
  String minAfter(int minutes) {
    return '$minutes 分後';
  }

  @override
  String prayerTimeIsAt(String prayerName, String prayerTime) {
    return '$prayerNameは $prayerTime です';
  }

  @override
  String itsTimeOf(String prayerName) {
    return '$prayerNameの時間です';
  }

  @override
  String get stopTheAdhan => 'アザーンを停止';

  @override
  String dateFoundEmpty(String date) {
    return '$date は見つかりませんでした';
  }

  @override
  String get today => '今日';

  @override
  String get left => '残り';

  @override
  String reminderAdded(String prayerName) {
    return '$prayerNameのリマインダーが追加されました';
  }

  @override
  String get allowNotificationPermission => 'この機能を使用するには、通知の許可をお願いします';

  @override
  String reminderRemoved(String prayerName) {
    return '$prayerNameのリマインダーが削除されました';
  }

  @override
  String get getPrayerTimesAndQibla => '礼拝時間とキブラを取得';

  @override
  String get getPrayerTimesAndQiblaDescription => '任意の場所の礼拝時間とキブラを計算します。';

  @override
  String get getFromGPS => 'GPSから取得';

  @override
  String get or => 'または';

  @override
  String get selectYourCity => '都市を選択';

  @override
  String get noteAboutGPS => '注：GPSを使用したくない、または安全でないと感じる場合は、都市を選択できます。';

  @override
  String get downloadingLocationResources => '位置情報リソースをダウンロード中…';

  @override
  String get somethingWentWrong => '問題が発生しました';

  @override
  String get selectYourCountry => '国を選択';

  @override
  String get searchForACountry => '国を検索';

  @override
  String get selectYourAdministrator => '行政区画を選択';

  @override
  String get searchForAnAdministrator => '行政区画を検索';

  @override
  String get searchForACity => '都市を検索';

  @override
  String get pleaseEnableLocationService => '位置情報サービスを有効にしてください';

  @override
  String get donateUs => '寄付する';

  @override
  String get underDevelopment => '開発中';

  @override
  String get versionLoading => '読み込み中…';

  @override
  String get alQuran => 'アル・コーラン';

  @override
  String get mainMenu => 'メインメニュー';

  @override
  String get notes => 'ノート';

  @override
  String get pinned => 'ピン留め済み';

  @override
  String get jumpToAyah => '節へ移動';

  @override
  String get shareMultipleAyah => '複数の節を共有';

  @override
  String get shareThisApp => 'このアプリを共有';

  @override
  String get giveRating => '評価する';

  @override
  String get bugReport => 'バグ報告';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get aboutTheApp => 'アプリについて';

  @override
  String get resetTheApp => 'アプリをリセット';

  @override
  String get resetAppWarningTitle => 'アプリデータをリセット';

  @override
  String get resetAppWarningMessage =>
      'アプリをリセットしてもよろしいですか？すべてのデータが失われ、最初からアプリをセットアップする必要があります。';

  @override
  String get cancel => 'キャンセル';

  @override
  String get reset => 'リセット';

  @override
  String get shareAppSubject => 'このアル・コーランアプリをチェック！';

  @override
  String shareAppBody(String appLink) {
    return 'アッサラーム・アライクム！日々の読誦と思索のために、このアル・コーランアプリをチェックしてみてください。アッラーの御言葉との繋がりを助けます。ダウンロードはこちら：$appLink';
  }

  @override
  String get openDrawerTooltip => 'メニューを開く';

  @override
  String get quran => 'コーラン';

  @override
  String get prayer => '礼拝';

  @override
  String get qibla => 'キブラ';

  @override
  String get audio => 'オーディオ';

  @override
  String get surah => 'スーラ';

  @override
  String get pages => 'ページ';

  @override
  String get note => '注：';

  @override
  String get linkedAyahs => '関連する節：';

  @override
  String get emptyNoteCollection => 'このノートコレクションは空です。\nノートを追加してここに表示しましょう。';

  @override
  String get emptyPinnedCollection =>
      'このコレクションにはまだピン留めされた節がありません。\n節をピン留めしてここに表示しましょう。';

  @override
  String get noContentAvailable => '利用可能なコンテンツがありません。';

  @override
  String failedToLoadCollections(String error) {
    return 'コレクションの読み込みに失敗しました：$error';
  }

  @override
  String searchByCollectionName(String collectionType) {
    return '$collectionType名で検索…';
  }

  @override
  String get sortBy => '並べ替え';

  @override
  String noCollectionAddedYet(String collectionType) {
    return 'まだ$collectionTypeが追加されていません';
  }

  @override
  String pinnedItemsCount(int count) {
    return '$count 件のピン留め済みアイテム';
  }

  @override
  String notesCount(int count) {
    return '$count 件のノート';
  }

  @override
  String get emptyNameNotAllowed => '名前を空にすることはできません';

  @override
  String updatedTo(String collectionName) {
    return '$collectionName に更新しました';
  }

  @override
  String get changeName => '名前を変更';

  @override
  String get changeColor => '色を変更';

  @override
  String get colorUpdated => '色を更新しました';

  @override
  String collectionDeleted(String collectionName) {
    return '$collectionName を削除しました';
  }

  @override
  String get delete => '削除';

  @override
  String get save => '保存';

  @override
  String get collectionNameCannotBeEmpty => 'コレクション名は空にできません。';

  @override
  String get addedNewCollection => '新しいコレクションを追加しました';

  @override
  String ayahCount(int count) {
    return '$count 節';
  }

  @override
  String get byNameAtoZ => '名前 昇順';

  @override
  String get byNameZtoA => '名前 降順';

  @override
  String get byElementNumberAscending => '要素数 昇順';

  @override
  String get byElementNumberDescending => '要素数 降順';

  @override
  String get byUpdateDateAscending => '更新日 昇順';

  @override
  String get byUpdateDateDescending => '更新日 降順';

  @override
  String get byCreateDateAscending => '作成日 昇順';

  @override
  String get byCreateDateDescending => '作成日 降順';

  @override
  String get translationNotFound => '翻訳が見つかりません';

  @override
  String get translationTitle => '翻訳：';

  @override
  String get footNoteTitle => '脚注：';

  @override
  String get wordByWordTranslation => '単語ごとの翻訳：';

  @override
  String get tafsirButton => 'タフスィール';

  @override
  String get shareButton => '共有';

  @override
  String get addNoteButton => 'ノートを追加';

  @override
  String get pinToCollectionButton => 'コレクションにピン留め';

  @override
  String get shareAsText => 'テキストとして共有';

  @override
  String get copiedWithTafsir => 'タフスィール付きでコピーしました';

  @override
  String get shareAsImage => '画像として共有';

  @override
  String get shareWithTafsir => 'タフスィール付きで共有';

  @override
  String get notFound => '見つかりません';

  @override
  String get noteContentCannotBeEmpty => 'ノートの内容は空にできません。';

  @override
  String get noteSavedSuccessfully => 'ノートが正常に保存されました！';

  @override
  String get selectCollections => 'コレクションを選択';

  @override
  String get addNote => 'ノートを追加';

  @override
  String get writeCollectionName => 'コレクション名を入力...';

  @override
  String get noCollectionsYetAddANewOne => 'まだコレクションがありません。新しく追加しましょう！';

  @override
  String get pleaseWriteYourNoteFirst => '最初にノートを書いてください。';

  @override
  String get noCollectionSelected => 'コレクションが選択されていません';

  @override
  String get saveNote => 'ノートを保存';

  @override
  String get nextSelectCollections => '次へ：コレクションを選択';

  @override
  String get addToPinned => 'ピン留めに追加';

  @override
  String get pinnedSavedSuccessfully => 'ピン留めが正常に保存されました！';

  @override
  String get savePinned => 'ピン留めを保存';

  @override
  String get closeAudioController => 'オーディオコントローラーを閉じる';

  @override
  String get previous => '前へ';

  @override
  String get rewind => '巻き戻し';

  @override
  String get fastForward => '早送り';

  @override
  String get playNextAyah => '次の節を再生';

  @override
  String get repeat => 'リピート';

  @override
  String get playAsPlaylist => 'プレイリストとして再生';

  @override
  String style(String style) {
    return 'スタイル: $style';
  }

  @override
  String get stopAndClose => '停止して閉じる';

  @override
  String get play => '再生';

  @override
  String get pause => '一時停止';

  @override
  String get selectReciter => '読誦者を選択';

  @override
  String source(String source) {
    return '出典: $source';
  }

  @override
  String get newText => '新規';

  @override
  String get more => '詳細: ';

  @override
  String get cacheNotFound => 'キャッシュが見つかりません';

  @override
  String get cacheSize => 'キャッシュサイズ';

  @override
  String error(String error) {
    return 'エラー: $error';
  }

  @override
  String get clean => 'クリーン';

  @override
  String get lastModified => '最終更新日時';

  @override
  String get oneYearAgo => '1年前';

  @override
  String monthsAgo(String number) {
    return '$numberヶ月前';
  }

  @override
  String weeksAgo(String number) {
    return '$number週間前';
  }

  @override
  String daysAgo(String number) {
    return '$number日前';
  }

  @override
  String hoursAgo(int hour) {
    return '$hour時間前';
  }

  @override
  String get aboutAlQuran => 'アル・コーランについて';

  @override
  String get appFullName => 'アル・コーラン（タフスィール、礼拝、キブラ、オーディオ）';

  @override
  String get appDescription =>
      'Android、iOS、MacOS、Web、Linux、Windows向けの総合的なイスラムアプリケーション。タフスィールと複数の翻訳（単語ごとの翻訳を含む）付きのコーラン読誦、通知機能付きの世界中の礼拝時間、キブラコンパス、そして同期された単語ごとのオーディオ読誦を提供します。';

  @override
  String get dataSourcesNote =>
      '注：コーランのテキスト、タフスィール、翻訳、オーディオリソースは、Quran.com、Everyayah.com、およびその他の検証済みのオープンソースから提供されています。';

  @override
  String get adFreePromise =>
      'このアプリはアッラーの御心に適うことを願って作成されました。そのため、現在も将来も完全に広告なしです。';

  @override
  String get coreFeatures => '主な機能';

  @override
  String get coreFeaturesDescription =>
      'アル・コーラン v3 を日々のイスラム実践に不可欠なツールにする主要な機能をご覧ください：';

  @override
  String get prayerTimesTitle => '礼拝時間とアラート';

  @override
  String get prayerTimesDescription =>
      '様々な計算方法を用いて、世界中のあらゆる場所の正確な礼拝時間を提供します。アザーン通知付きのリマインダーを設定できます。';

  @override
  String get qiblaDirectionTitle => 'キブラの方向';

  @override
  String get qiblaDirectionDescription => '明確で正確なコンパス表示で、キブラの方向を簡単に見つけられます。';

  @override
  String get translationTafsirTitle => 'コーランの翻訳とタフスィール';

  @override
  String get translationTafsirDescription =>
      '69言語にわたる120以上の翻訳書（単語ごとの翻訳を含む）と、30以上のタフスィール書にアクセスできます。';

  @override
  String get wordByWordAudioTitle => '単語ごとのオーディオとハイライト';

  @override
  String get wordByWordAudioDescription =>
      '同期された単語ごとのオーディオ読誦とハイライトに従って、没入感のある学習体験ができます。';

  @override
  String get ayahAudioRecitationTitle => '節ごとのオーディオ読誦';

  @override
  String get ayahAudioRecitationDescription =>
      '40人以上の著名な読誦者による完全な節の読誦を聴くことができます。';

  @override
  String get notesCloudBackupTitle => 'クラウドバックアップ付きノート';

  @override
  String get notesCloudBackupDescription =>
      '個人のノートや考察を保存し、クラウドに安全にバックアップします（機能は開発中/近日公開予定）。';

  @override
  String get crossPlatformSupportTitle => 'クロスプラットフォーム対応';

  @override
  String get crossPlatformSupportDescription =>
      'Android、Web、Linux、Windowsでサポートされています。';

  @override
  String get backgroundAudioPlaybackTitle => 'バックグラウンドでのオーディオ再生';

  @override
  String get backgroundAudioPlaybackDescription =>
      'アプリがバックグラウンドにあるときでも、コーランの読誦を聴き続けることができます。';

  @override
  String get audioDataCachingTitle => 'オーディオとデータのキャッシング';

  @override
  String get audioDataCachingDescription =>
      '堅牢なオーディオとコーランデータのキャッシングにより、再生機能とオフライン機能が向上しました。';

  @override
  String get minimalisticInterfaceTitle => 'ミニマルでクリーンなインターフェース';

  @override
  String get minimalisticInterfaceDescription =>
      'ユーザーエクスペリエンスと読みやすさに重点を置いた、ナビゲートしやすいインターフェース。';

  @override
  String get optimizedPerformanceTitle => '最適化されたパフォーマンスとサイズ';

  @override
  String get optimizedPerformanceDescription => '軽量で高性能に設計された、機能豊富なアプリケーション。';

  @override
  String get languageSupport => '言語サポート';

  @override
  String get languageSupportDescription =>
      'このアプリケーションは、以下の言語をサポートすることで、世界中のユーザーが利用できるように設計されています（さらに継続的に追加されています）：';

  @override
  String get technologyAndResources => '技術とリソース';

  @override
  String get technologyAndResourcesDescription =>
      'このアプリは、最先端の技術と信頼性の高いリソースを使用して構築されています：';

  @override
  String get flutterFrameworkTitle => 'Flutter フレームワーク';

  @override
  String get flutterFrameworkDescription =>
      '単一のコードベースから美しく、ネイティブにコンパイルされたマルチプラットフォーム体験を実現するためにFlutterで構築されています。';

  @override
  String get advancedAudioEngineTitle => '高度なオーディオエンジン';

  @override
  String get advancedAudioEngineDescription =>
      '堅牢なオーディオ再生と制御のために、Flutterパッケージ「just_audio」と「just_audio_background」を搭載しています。';

  @override
  String get reliableQuranDataTitle => '信頼性の高いコーランデータ';

  @override
  String get reliableQuranDataDescription =>
      'アル・コーランのテキスト、翻訳、タフスィール、オーディオは、Quran.comやEveryayah.comのような検証済みのオープンAPIやデータベースから提供されています。';

  @override
  String get prayerTimeEngineTitle => '礼拝時間エンジン';

  @override
  String get prayerTimeEngineDescription =>
      '確立された計算方法を利用して、正確な礼拝時間を算出します。通知は「flutter_local_notifications」とバックグラウンドタスクによって処理されます。';

  @override
  String get crossPlatformSupport => 'クロスプラットフォーム対応';

  @override
  String get crossPlatformSupportDescription2 =>
      'さまざまなプラットフォームでシームレスなアクセスをお楽しみください：';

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
  String get ourLifetimePromise => '私たちの生涯の約束';

  @override
  String get lifetimePromiseDescription =>
      '私個人として、生涯にわたり、イン・シャー・アッラー、このアプリケーションの継続的なサポートとメンテナンスを提供することをお約束します。私の目標は、このアプリが今後何年にもわたってウンマ（イスラム共同体）にとって有益なリソースであり続けることを保証することです。';

  @override
  String get fajr => 'ファジル';

  @override
  String get sunrise => '日の出';

  @override
  String get noon => '正午';

  @override
  String get dhuhr => 'ズフル';

  @override
  String get asr => 'アスル';

  @override
  String get sunset => '日没';

  @override
  String get maghrib => 'マグリブ';

  @override
  String get isha => 'イシャー';

  @override
  String get midnight => '真夜中';

  @override
  String get alarm => 'アラーム';

  @override
  String get notification => '通知';

  @override
  String formattedAddress(
    String subAdministrativeArea,
    String administrativeArea,
    String country,
  ) {
    return '$country、$administrativeArea、$subAdministrativeArea';
  }

  @override
  String get quranScriptTajweed => 'タジュウィード';

  @override
  String get quranScriptUthmani => 'ウスマーン体';

  @override
  String get quranScriptIndopak => 'インドパク体';

  @override
  String get sajdaAyah => 'サジダの節';

  @override
  String get required => '必須';

  @override
  String get optional => '任意';

  @override
  String get notificationScheduleWarning =>
      '注意：スマートフォンのOSのバックグラウンドプロセス制限により、スケジュールされた通知やリマインダーが見逃される可能性があります。例：VivoのOrigin OS、SamsungのOne UI、OppoのColorOSなどは、スケジュールされた通知やリマインダーを強制終了することがあります。アプリがバックグラウンドプロセスから制限されないように、OSの設定を確認してください。';

  @override
  String get scrollWithRecitation => '朗読でスクロール';

  @override
  String get quickAccess => 'クイックアクセス';

  @override
  String get initiallyScrollAyah => '最初にアヤにスクロールします';

  @override
  String get tajweedGuide => 'タジュウィードガイド';

  @override
  String get scrollWithRecitationDesc =>
      '有効にすると、コーランのアヤは音声の朗読と同期して自動的にスクロールします。';

  @override
  String get configuration => '構成';

  @override
  String get restoreFromBackup => 'バックアップから復元';

  @override
  String get history => '歴史';

  @override
  String get search => '検索';

  @override
  String get useAudioStream => 'オーディオストリームを使用する';

  @override
  String get useAudioStreamDesc => 'ダウンロードする代わりに、インターネットから直接オーディオをストリーミングします。';

  @override
  String get notUseAudioStreamDesc =>
      'オフラインで使用するためにオーディオをダウンロードし、データ消費量を削減します。';

  @override
  String get audioSettings => 'オーディオ設定';

  @override
  String get playbackSpeed => '再生速度';

  @override
  String get playbackSpeedDesc => 'コーランの朗読の速度を調整します。';

  @override
  String get waitForCurrentDownloadToFinish => '現在のダウンロードが完了するまでお待ちください。';

  @override
  String get areYouSure => '本気ですか？';

  @override
  String get checkYourInternetConnection => 'インターネット接続を確認してください。';

  @override
  String audioDownloadAlert(int requiredDownload, int totalVersesCount) {
    return '$totalVersesCountアーヤのうち$requiredDownloadをダウンロードする必要があります。';
  }

  @override
  String get download => 'ダウンロード';

  @override
  String get audioDownload => 'オーディオのダウンロード';

  @override
  String get am => '午前';

  @override
  String get pm => '午後';

  @override
  String get optimizingQuranScript => 'コーランのスクリプトを最適化しています';

  @override
  String get supportOnGithub => 'GitHubでサポート';

  @override
  String get forbiddenSalatTimes => '禁止された祈りの時間';

  @override
  String get prayerTimes => '祈りの時間';

  @override
  String get hanafi => 'ハナフィー';

  @override
  String get shafie => 'シャーフィイー';

  @override
  String get suhurEnd => 'スフールの終わり';

  @override
  String get iftarStart => 'イフタールの始まり';

  @override
  String get tahajjudStart => 'タハッジュドの始まり';

  @override
  String get tahajjud => 'タハッジュド';

  @override
  String get dhuha => 'ドゥハー';

  @override
  String get indopakFont => 'インドパック・フォント';

  @override
  String get uthmaniFont => 'ウスマニ・フォント';

  @override
  String get close => '閉じる';

  @override
  String get goToSettings => '設定へ移動';

  @override
  String get scriptSettingsUpdated => 'スクリプト設定が更新されました';

  @override
  String get scriptSettingsUpdatedDescription =>
      'スクリプトのオプションを簡素化し、さらにフォントを追加しました。';

  @override
  String get enterPageNumber => '1から604までのページ番号を入力してください';

  @override
  String get deleteMushafData => 'ムスハフのデータを削除する';

  @override
  String get deleteMushafDataDescription => 'ムスハフの全データを削除してもよろしいですか？';

  @override
  String get invalidPage => '無効なページ（1-604）';

  @override
  String get goToPage => 'ページへ移動';

  @override
  String get resources => 'リソース';

  @override
  String get mushaf => 'ムスハフ';

  @override
  String get circleJojomInQuranScript => 'コーラン文字の円形スクーン';

  @override
  String get copy => 'コピー';

  @override
  String get share => '共有';

  @override
  String get warningMessageOnIndopakTajweedEnable =>
      '一部のフォントでインドパクのタジュウィードの色に描画の問題が見つかりました。そのため、スクリプトの色の描画に不整合が見られる可能性があります。本当にインドパクにタジュウィードを適用しますか？';

  @override
  String get apply => '適用';

  @override
  String get warning => '警告';

  @override
  String get hijri => 'ヒジュラ暦';

  @override
  String get gregorian => 'グレゴリオ暦';

  @override
  String get prayerTimesCalender => '礼拝時間カレンダー';

  @override
  String get allowLocation => '位置情報を許可';

  @override
  String get allowLocationDescription => '礼拝時間を自動的に更新します。';

  @override
  String get manualLocation => '手動で位置情報を設定';

  @override
  String get manualLocationDescription =>
      '国と都市を手動で選択します。都市を変更した場合は、位置情報を更新する必要があります。';

  @override
  String get selectLocation => '位置情報を選択';

  @override
  String get selectCountry => '国を選択';

  @override
  String get selectCity => '都市を選択';

  @override
  String get sunRising => '日の出';

  @override
  String get sunSetting => '日の入り';

  @override
  String get sunTopOfTheHead => '太陽が真上';

  @override
  String get salatTime => '礼拝の時間';

  @override
  String get forbiddenSalatTime => '礼拝禁止時間';

  @override
  String get translationDatabase => '翻訳データベース';

  @override
  String get translationDatabaseSubtitle => '選択した翻訳テキストをダウンロード中';

  @override
  String get tafsirCommentary => 'タフスィール解説';

  @override
  String get tafsirCommentarySubtitle => 'タフスィールリソースを準備中';

  @override
  String get wordByWordAnalysis => '単語ごとの分析';

  @override
  String get wordByWordAnalysisSubtitle => '単語分解を設定中';

  @override
  String get audioRecitationSegments => '音声朗誦セグメント';

  @override
  String get audioRecitationSegmentsSubtitle => 'ヴァースのタイミングセグメントを設定中';

  @override
  String get locationQiblaMetadata => '位置とキブラのメタデータ';

  @override
  String get locationQiblaMetadataSubtitle => '世界の都市位置データをダウンロード中';

  @override
  String get preparingResources => 'リソースを準備中...';

  @override
  String get setupCompletedOpeningQuran => 'セットアップが完了しました！コーランを開いています...';

  @override
  String get unexpectedErrorSetup => 'セットアップ中に予期しないエラーが発生しました。';

  @override
  String get heading => '方位';

  @override
  String get alignedWithKaaba => 'カアバ神殿に合致';

  @override
  String turnRight(Object degrees) {
    return '右に $degrees° 回ってください';
  }

  @override
  String turnLeft(Object degrees) {
    return '左に $degrees° 回ってください';
  }

  @override
  String get streamingAndNetwork => 'ストリーミングとネットワーク';

  @override
  String get next => '次';

  @override
  String get now => '今';

  @override
  String get current => '現在';

  @override
  String get active => 'アクティブ';

  @override
  String get activeNow => '現在アクティブ';

  @override
  String get hours => '時間';

  @override
  String get minutes => '分';

  @override
  String get seconds => '秒';

  @override
  String get fastingAndVoluntaryTimes => '断食と任意の礼拝の時間';

  @override
  String get imsak => 'イムサーク';

  @override
  String get ishraqAndDuha => 'イシュラークとドゥハー';

  @override
  String get lastThirdOfNight => '夜の最後の3分の1';

  @override
  String get awqatAlNahy => '礼拝の禁止時間帯';

  @override
  String get forbiddenSunriseDescription => '日の出から太陽が槍の高さまで昇るまで（約15分）';

  @override
  String get forbiddenNoonDescription => '太陽が天頂にある時からズフルが始まるまで（約8分）';

  @override
  String get forbiddenSunsetDescription => '太陽が黄色くなってから完全に沈むまで（約15分）';

  @override
  String get forbiddenTimesHadith =>
      'According to authentic Hadith in Sahih Muslim (832), \'Uqbah ibn \'Amir al-Juhani said:\n\n\"There are three times at which the Messenger of Allah (peace and blessings be upon him) forbade us to pray or to bury our dead:\n1. When the sun begins to rise until it is fully risen (~15 mins after sunrise).\n2. When the sun is at its height at midday until it has passed the meridian (~8-10 mins before Dhuhr).\n3. When the sun begins to set until it has completely set (~15 mins before Maghrib).\"';

  @override
  String get readMoreOnIslamQA => 'IslamQAで完全なファトワーを読む';

  @override
  String get asrJurisprudence => 'アスルの法学派（マズハブ）';

  @override
  String get shafieDescription => '標準（シャーフィイー、マーリキー、ハンバリー）';

  @override
  String get hanafiDescription => 'ハナフィー学派';

  @override
  String get shafieShadow => '標準（影1倍）';

  @override
  String get hanafiShadow => 'ハナフィー（影2倍）';

  @override
  String get calculationAndJurisprudence => '計算方法と法学派';

  @override
  String get notificationsAndAudio => '通知と音声';

  @override
  String get enablePrayerReminders => '礼拝リマインダーを有効にする';

  @override
  String get enablePrayerRemindersDescription => 'すべての今後の礼拝時間の通知を受け取ります。';

  @override
  String get adjustReminderTimingDescription => '実際の礼拝時間からのリマインダー時間を調整（+/-分）。';

  @override
  String get exactTime => '正確な時間';

  @override
  String actualTime(String time) {
    return '実際: $time';
  }

  @override
  String get jumpToToday => '今日へ移動';

  @override
  String get dateAndHijri => '日付 / ヒジュラ暦';

  @override
  String get selectedLocation => '選択された場所';

  @override
  String nextPrayerLabel(String prayerName) {
    return '次: $prayerName';
  }

  @override
  String currentPrayerLabel(String prayerName) {
    return '現在: $prayerName';
  }

  @override
  String startsAt(String prayerName, String time) {
    return '$prayerNameの開始時刻 $time';
  }

  @override
  String get continueReading => '続きを読む';

  @override
  String get lastRead => '最後に読んだ';

  @override
  String get resume => '再開';

  @override
  String get startReading => '読み始める';

  @override
  String get verses => '節';

  @override
  String get ayah => '節';

  @override
  String get edit => '編集';

  @override
  String get searchAll => 'すべて';

  @override
  String get searchArabic => 'アラビア語';

  @override
  String get searchQuranHint => 'Search Quran, Surah, 2:255, Translation...';

  @override
  String get searchFiltersAndOptions => '検索フィルターとオプション';

  @override
  String get exactPhrase => '完全一致フレーズ';

  @override
  String surahsFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString 件の章が見つかりました',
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
      other: '$countString 件の節が見つかりました',
    );
    return '$_temp0';
  }

  @override
  String noMatchingSurahs(String query) {
    return 'No Surahs matching \"$query\"';
  }

  @override
  String get noResultsFound => '結果が見つかりませんでした';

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
  String get noActiveShortcuts => 'アクティブなショートカットが見つかりません';

  @override
  String get customize => 'カスタマイズ';

  @override
  String get bismillahPreview => 'ビスミッラーのプレビュー';

  @override
  String get tajweedRules => 'タジウィードの規則';

  @override
  String get makki => 'マッカ啓示';

  @override
  String get madani => 'マディーナ啓示';

  @override
  String get exactPhraseMatch => '完全一致検索';

  @override
  String get matchExactWordsDesc => '連続する順序で正確な単語を一致させます';

  @override
  String get filterBySurah => '章（スーラ）でフィルター';

  @override
  String get all114SurahsEntireQuran => '全114章（クルアーン全体）';

  @override
  String get revelationType => '啓示の場所';

  @override
  String get searchInTranslations => '翻訳内で検索';

  @override
  String get searchInTafsirs => 'タフスィール（解釈）内で検索';

  @override
  String activeCount(int selected, int total) {
    return '$selected/$total 件有効';
  }

  @override
  String get recentSearches => '最近の検索';

  @override
  String get clearAll => 'すべて消去';

  @override
  String get searchGuideTitle => 'クルアーンを検索';

  @override
  String get searchGuideDescription =>
      '章名、節番号（例：2:255）、または翻訳やタフスィール内の単語で検索できます。';

  @override
  String get madani15Line => '15行マディーナ版';

  @override
  String get totalPagesCount => '604ページ';

  @override
  String get wordAudio => '単語ごとの音声';

  @override
  String get offlineReady => 'オフライン対応';

  @override
  String get vectorFonts => 'ベクターフォント';

  @override
  String get madaniMushafLayout => 'マディーナ・ムスハフ・レイアウト';

  @override
  String get kfgqpcDescription => 'ファハド国王クルアーン印刷複合体 (V4)';

  @override
  String get downloadingMushafPackage => 'ムスハフパッケージをダウンロード中...';

  @override
  String get extractingAndInstallingData => 'データを抽出してインストール中...';

  @override
  String get settingUpOfflinePages => 'オフラインページを設定中...';

  @override
  String get fetchingLayoutArchive => 'レイアウトアーカイブを取得中...';

  @override
  String get keepAppOpenDuringDownload => 'ダウンロードが完了するまでアプリを開いたままにしてください。';

  @override
  String get downloadFailed => 'ダウンロードに失敗しました';

  @override
  String get retryDownload => '再ダウンロード';

  @override
  String get packageSize => 'パッケージサイズ';

  @override
  String get loadingMushafPage => 'ムスハフページを読み込み中...';

  @override
  String get quickPageJump => 'クイックページ移動';

  @override
  String get searchSurahHint => '名前または番号でスーラを検索...';

  @override
  String get fullscreen => '全画面表示';

  @override
  String get back => '戻る';

  @override
  String get script => '書体';

  @override
  String get muted => '消音';

  @override
  String get alerts => '通知';

  @override
  String get off => 'オフ';

  @override
  String get on => 'オン';

  @override
  String get homeAndLockWidgets => 'ホーム＆ロック画面ウィジェット';

  @override
  String get glanceableWidgets => 'ひと目でわかるウィジェット';

  @override
  String get glanceableWidgetsDesc => 'ホーム画面とロック画面に毎日の聖句と礼拝時間を表示します。';

  @override
  String get ayahWidgetDisplayMode => 'アーヤウィジェット表示モード';

  @override
  String get dailyInspiringAyah => '毎日の心に響くアーヤ（厳選）';

  @override
  String get dailyInspiringAyahDesc => '厳選された365以上の深遠な聖句で、毎日午前0時に更新されます。';

  @override
  String get lastReadAyah => '最後に読んだアーヤ';

  @override
  String get lastReadAyahDesc => '最後に読んだ場所と同期し、ワンタップで続きを読むことができます。';

  @override
  String get pinnedCustomVerse => '固定されたカスタムアーヤ';

  @override
  String get randomDailyAyah => 'ランダムな毎日のアーヤ';

  @override
  String get randomDailyAyahDesc => '毎日の新たな瞑想のために、ランダムに聖句を選択します。';

  @override
  String get updateAllWidgetsNow => 'すべてのウィジェットを今すぐ更新';

  @override
  String get widgetsUpdatedSuccessfully => 'ウィジェットが正常に更新されました！';

  @override
  String get ayahPinnedToWidgets => 'アーヤがホーム＆ロック画面ウィジェットに固定されました！';

  @override
  String get pinToWidgets => 'ウィジェットに固定';

  @override
  String get selectPinnedAyah => '固定するアーヤを選択';

  @override
  String get saveAndApplyToWidget => '保存してウィジェットに適用';

  @override
  String get howToAddWidgets => 'ウィジェットの追加方法';

  @override
  String get customizeWidgetAyahAndPrayers => 'ウィジェットのアーヤと礼拝をカスタマイズ';

  @override
  String get customizeWidgetAyahAndPrayersDesc =>
      '毎日の厳選、最後に読んだ、または固定されたアーヤから選択';

  @override
  String get accountAndSync => 'アカウントとクラウド同期';

  @override
  String get signIn => 'サインイン';

  @override
  String get signUp => 'アカウント作成';

  @override
  String get signOut => 'サインアウト';

  @override
  String get deleteAccount => 'アカウントとデータを削除';

  @override
  String get deleteAccountTitle => 'アカウントを削除しますか？';

  @override
  String get deleteAccountWarning =>
      'これにより、アカウントとクラウド上の同期されたすべてのメモ、ブックマーク、読書履歴が完全に削除されます。この操作は元に戻せません。';

  @override
  String get deleteAccountConfirm => 'はい、すべて削除します';

  @override
  String get syncNow => '今すぐ同期';

  @override
  String get syncing => '同期中...';

  @override
  String get syncSuccess => 'データが正常に同期されました！';

  @override
  String get syncFailed => '同期に失敗しました。インターネット接続を確認してください。';

  @override
  String get googleSignIn => 'Googleで続行';

  @override
  String get email => 'メールアドレス';

  @override
  String get password => 'パスワード';

  @override
  String get fullName => '氏名';

  @override
  String get forgotPassword => 'パスワードをお忘れですか？';

  @override
  String get sendResetLink => 'リセットリンクを送信';

  @override
  String get resetPasswordEmailSent => 'パスワード再設定リンクをメールに送信しました！';

  @override
  String get continueAsGuest => 'ゲストとして続行';

  @override
  String get alreadyHaveAccount => '既にアカウントをお持ちですか？サインイン';

  @override
  String get dontHaveAccount => 'アカウントをお持ちでないですか？登録';

  @override
  String get privacyPolicyNotice => '続行すると、利用規約とプライバシーポリシーに同意したことになります。';

  @override
  String get guestUser => 'ゲストユーザー';

  @override
  String get syncedCloudBackup => 'クラウド同期';

  @override
  String get syncedCloudBackupDesc => 'すべてのデバイス間でメモ、ピン、読書履歴を同期します。';

  @override
  String get alHadith => 'アル・ハディース';

  @override
  String get hadithCompanion => 'コンパニオン';

  @override
  String get hadithCompanionDesc => 'サヒーフ・アル＝ブハーリー、ムスリム、真正ハディース集。';

  @override
  String get open => '開く';

  @override
  String get install => 'インストール';

  @override
  String get companionApps => 'コンパニオンアプリ';

  @override
  String get hadithCollectionsBrief => 'ブハーリー、ムスリムなど';

  @override
  String get explore => '探索';

  @override
  String get ourIslamicCompanionApps => '私たちのイスラム・コンパニオンアプリ';

  @override
  String get ourIslamicCompanionAppsDesc =>
      'ムスリム・ウンマのために、アッラーのために（サダカ・ジャーリヤ）100％無料・広告なしで開発されました。';

  @override
  String get reminderRingtone => 'リマインダー音';

  @override
  String get chooseRingtone => '着信音を選択';

  @override
  String get chooseRingtoneDescription => 'システム音またはデバイスの音声から選択';

  @override
  String get defaultSound => 'アプリデフォルト (notification_sound.wav)';

  @override
  String get systemNotification => 'システム標準の通知音';

  @override
  String get systemAlarm => 'システム標準のアラーム音';

  @override
  String get systemRingtone => 'システムの着信音';

  @override
  String get previewSound => 'サウンドを試聴';

  @override
  String get stopPreview => '試聴を停止';

  @override
  String get testNotification => 'テスト通知を送信';

  @override
  String get testNotificationSent => 'テスト通知を送信しました！通知を確認してください。';

  @override
  String get quickPresets => 'クイックプリセット';

  @override
  String get reminderModeOff => 'オフ';

  @override
  String get reminderModeNotification => '通知';

  @override
  String get reminderModeAlarm => 'アラーム';

  @override
  String get testAlarm => 'アラームテスト';

  @override
  String get testAlarmSent => '全画面アラームテストを送信しました';

  @override
  String get stopAlarm => 'アラーム停止';

  @override
  String get snooze => 'スヌーズ';

  @override
  String get snoozed10Min => '10分間スヌーズしました';

  @override
  String get fullScreenAlarmPermission => '全画面アラーム権限';

  @override
  String get fullScreenAlarmPermissionDesc => '端末がロックされている時にアラームが画面を起動することを許可';

  @override
  String get grantPermission => '権限を許可';

  @override
  String get adhanSound => 'アザーン';

  @override
  String get batteryOptimizationTitle => 'バッテリー最適化の除外';

  @override
  String get batteryOptimizationDesc => '礼拝アラームが定刻に鳴るようバックグラウンド実行を許可';

  @override
  String get prayerGuidanceSetupTitle => '礼拝リマインダーガイド＆設定';

  @override
  String get prayerGuidanceSetupDesc => '起床アラーム、アザーン音、権限を設定';

  @override
  String get neverMissAPrayer => 'お祈りを見逃さない';

  @override
  String get prayerGuidanceHeaderDesc => 'アザーン付きの全画面アラームか穏やかな通知を選択';

  @override
  String get howRemindersWork => 'リマインダーの仕組み';

  @override
  String get fullScreenAlarmModeTitle => '全画面アラーム';

  @override
  String get fullScreenAlarmModeDesc =>
      'アザーン、書道、停止/スヌーズでロック画面越しに画面を起動。ファジュルに最適。';

  @override
  String get gentleNotificationModeTitle => '穏やかな通知';

  @override
  String get gentleNotificationModeDesc => '音声付きの標準バナー通知。仕事中に最適。';

  @override
  String get presetBalanced => 'バランス';

  @override
  String get presetBalancedSubtitle => 'ファジュル アラーム ⏰ + 他 通知 🔔';

  @override
  String get presetAllAlarms => 'すべてアラーム';

  @override
  String get presetAllAlarmsSubtitle => 'すべての礼拝で全画面アラーム';

  @override
  String get presetAllNotifications => 'すべて通知';

  @override
  String get presetAllNotificationsSubtitle => '穏やかなバナー通知のみ';

  @override
  String get saveAndReturn => '保存して戻る';

  @override
  String get saveAndGetStarted => '保存して開始';

  @override
  String get granted => '許可済み';

  @override
  String get requiredPermissions => '必要な権限';

  @override
  String get skip => 'スキップ';

  @override
  String get skipForNow => '今はスキップ';

  @override
  String get exactAlarmPermission => '正確なアラーム';

  @override
  String get exactAlarmPermissionDesc => '礼拝の時間に正確に通知を作動させます';

  @override
  String get appDefaultTone => 'アプリのデフォルト音';

  @override
  String get systemAlarmTone => 'システムアラーム音';

  @override
  String get customCoordinatesOrAddress => 'カスタム座標 / 住所';

  @override
  String get customCoordinatesOrAddressDesc => '住所を検索するか緯度・経度を入力してください';

  @override
  String get addressOrTownHint => '住所または都市名';

  @override
  String get latitudeRangeLabel => '緯度 (-90..90)';

  @override
  String get longitudeRangeLabel => '経度 (-180..180)';

  @override
  String get optionalCityLabelHint => '都市 / ラベル（任意）';

  @override
  String get invalidLatitudeError => '緯度は -90 から 90 の間で入力してください';

  @override
  String get invalidLongitudeError => '経度は -180 から 180 の間で入力してください';

  @override
  String get lowCompassAccuracyCalibration =>
      'コンパスの精度が低下しています — 8の字に振って調整してください';

  @override
  String get distanceLabel => '距離';
}
