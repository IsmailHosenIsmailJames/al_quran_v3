// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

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
    return 'Тафсир недоступен для $ayahKey';
  }

  @override
  String tafsirFoundAt(String anotherAyahLinkKey) {
    return 'Тафсир можно найти в: $anotherAyahLinkKey';
  }

  @override
  String tafsirJumpTo(String anotherAyahLinkKey) {
    return 'Перейти к $anotherAyahLinkKey';
  }

  @override
  String get hizb => 'Хизб';

  @override
  String get juz => 'Джуз';

  @override
  String get page => 'Страница';

  @override
  String get ruku => 'Руку';

  @override
  String get languageSettings => 'Настройки языка';

  @override
  String surahAyah(String surahName, String ayahKey) {
    return '$surahName $ayahKey';
  }

  @override
  String ayahsCount(String count) {
    return '$count аятов';
  }

  @override
  String get saveAndDownload => 'Сохранить и скачать';

  @override
  String get appSetup => 'App Setup';

  @override
  String get appLanguage => 'Язык приложения';

  @override
  String get selectAppLanguage => 'Выберите язык приложения...';

  @override
  String get pleaseSelectOne => 'Пожалуйста, выберите один';

  @override
  String get quranTranslationLanguage => 'Язык перевода Корана';

  @override
  String get selectTranslationLanguage => 'Выберите язык перевода...';

  @override
  String get quranTranslationBook => 'Книга перевода Корана';

  @override
  String get selectTranslationBook => 'Выберите книгу перевода...';

  @override
  String get quranTafsirLanguage => 'Язык тафсира Корана';

  @override
  String get selectTafsirLanguage => 'Выберите язык тафсира...';

  @override
  String get quranTafsirBook => 'Книга тафсира Корана';

  @override
  String get selectTafsirBook => 'Выберите книгу тафсира...';

  @override
  String get quranScriptAndStyle => 'Стиль и шрифт Корана';

  @override
  String get justAMoment => 'Подождите немного...';

  @override
  String processProgress(String processName, String percentage) {
    return '$processName $percentage';
  }

  @override
  String get success => 'Успех';

  @override
  String get retry => 'Повторить';

  @override
  String get unableToDownloadResources =>
      'Не удалось скачать ресурсы...\nЧто-то пошло не так';

  @override
  String get downloadingSegmentedQuranRecitation =>
      'Скачивание пословного чтения Корана';

  @override
  String get processingSegmentedQuranRecitation =>
      'Обработка пословного чтения Корана';

  @override
  String get footnote => 'Сноска';

  @override
  String get tafsir => 'Тафсир';

  @override
  String get wordByWord => 'Слово за словом';

  @override
  String get pleaseSelectRequiredOption =>
      'Пожалуйста, выберите необходимый вариант';

  @override
  String get rememberHomeTab => 'Запоминать вкладку на главном экране';

  @override
  String get rememberHomeTabSubtitle =>
      'Приложение запомнит последнюю открытую вкладку на главном экране.';

  @override
  String get wakeLock => 'Не выключать экран';

  @override
  String get wakeLockSubtitle =>
      'Предотвращает автоматическое выключение экрана во время чтения.';

  @override
  String get settings => 'Настройки';

  @override
  String get appTheme => 'Тема приложения';

  @override
  String get quranStyle => 'Стиль Корана';

  @override
  String get changeTheme => 'Изменить тему';

  @override
  String get verseCount => 'Количество аятов: ';

  @override
  String get translation => 'Перевод';

  @override
  String get tafsirNotFound => 'Не найдено';

  @override
  String get moreInfo => 'больше информации';

  @override
  String get playAudio => 'Воспроизвести аудио';

  @override
  String get preview => 'Предпросмотр';

  @override
  String get loading => 'Загрузка...';

  @override
  String get errorFetchingAddress => 'Ошибка получения адреса';

  @override
  String get addressNotAvailable => 'Адрес недоступен';

  @override
  String get latitude => 'Широта: ';

  @override
  String get longitude => 'Долгота: ';

  @override
  String get name => 'Имя: ';

  @override
  String get location => 'Местоположение: ';

  @override
  String get parameters => 'Параметры: ';

  @override
  String get selectCalculationMethod => 'Выберите метод расчета времени намаза';

  @override
  String get shareSelectAyahs => 'Поделиться выбранными аятами';

  @override
  String get selectionEmpty => 'Аяты не выбраны';

  @override
  String get generatingImagePleaseWait => 'Генерация изображения... Подождите';

  @override
  String get asImage => 'Как изображение';

  @override
  String get asText => 'Как текст';

  @override
  String get playFromSelectedAyah => 'Воспроизвести с выбранного аята';

  @override
  String get toTafsir => 'К тафсиру';

  @override
  String get selectAyah => 'Выберите аят';

  @override
  String get toAyah => 'К аяту';

  @override
  String get searchForASurah => 'Поиск суры';

  @override
  String get bugReportTitle => 'Отчет об ошибке';

  @override
  String get audioCached => 'Аудио в кэше';

  @override
  String get others => 'Другие';

  @override
  String get quranTranslationAyahOneMustEnabled =>
      'Коран|Перевод|Аят, один должен быть включен';

  @override
  String get quranFontSize => 'Размер шрифта Корана';

  @override
  String get quranLineHeight => 'Высота строки Корана';

  @override
  String get translationAndTafsirFontSize => 'Размер шрифта перевода и тафсира';

  @override
  String get quranAyah => 'Аят Корана';

  @override
  String get topToolbar => 'Верхняя панель инструментов';

  @override
  String get keepOpenWordByWord => 'Оставить открытым слово за словом';

  @override
  String get wordByWordHighlight => 'Подсветка слово за словом';

  @override
  String get quranScriptSettings => 'Настройки шрифта Корана';

  @override
  String surahName(String nameSimple) {
    return '$nameSimple';
  }

  @override
  String get pageNumber => 'Страница: ';

  @override
  String get quranResources => 'Ресурсы Корана';

  @override
  String alreadySelected(String name) {
    return 'Язык \'$name\' уже выбран.';
  }

  @override
  String get unableToGetCompassData => 'Не удалось получить данные компаса';

  @override
  String get deviceDoesNotHaveSensors => 'Устройство не имеет датчиков!';

  @override
  String get north => 'С';

  @override
  String get east => 'В';

  @override
  String get south => 'Ю';

  @override
  String get west => 'З';

  @override
  String get address => 'Адрес: ';

  @override
  String get change => 'Изменить';

  @override
  String get calculationMethod => 'Метод расчета: ';

  @override
  String get downloadPrayerTime => 'Скачать время намаза';

  @override
  String get calculationMethodsListEmpty => 'Список методов расчета пуст.';

  @override
  String get noCalculationMethodWithLocationData =>
      'Не удалось найти метод расчета с данными о местоположении.';

  @override
  String get prayerSettings => 'Настройки намаза';

  @override
  String get reminderSettings => 'Настройки напоминаний';

  @override
  String get adjustReminderTime => 'Настроить время напоминания';

  @override
  String get enforceAlarmSound => 'Принудительный звук будильника';

  @override
  String get enforceAlarmSoundDescription =>
      'Если включено, эта функция воспроизведет будильник на установленной здесь громкости, даже если звук телефона низкий. Это гарантирует, что вы не пропустите будильник из-за низкой громкости.';

  @override
  String get volume => 'Громкость';

  @override
  String get atPrayerTime => 'В время намаза';

  @override
  String minBefore(int minutes) {
    return '$minutes мин до';
  }

  @override
  String minAfter(int minutes) {
    return '$minutes мин после';
  }

  @override
  String prayerTimeIsAt(String prayerName, String prayerTime) {
    return '$prayerName в $prayerTime';
  }

  @override
  String itsTimeOf(String prayerName) {
    return 'Время $prayerName';
  }

  @override
  String get stopTheAdhan => 'Остановить азан';

  @override
  String dateFoundEmpty(String date) {
    return '$date Пусто';
  }

  @override
  String get today => 'Сегодня';

  @override
  String get left => 'Осталось';

  @override
  String reminderAdded(String prayerName) {
    return 'Напоминание для $prayerName добавлено';
  }

  @override
  String get allowNotificationPermission =>
      'Пожалуйста, разрешите уведомления для использования этой функции';

  @override
  String reminderRemoved(String prayerName) {
    return 'Напоминание для $prayerName удалено';
  }

  @override
  String get getPrayerTimesAndQibla => 'Получить время намаза и киблу';

  @override
  String get getPrayerTimesAndQiblaDescription =>
      'Рассчитать время намаза и киблу для любого местоположения.';

  @override
  String get getFromGPS => 'Получить из GPS';

  @override
  String get or => 'Или';

  @override
  String get selectYourCity => 'Выберите свой город';

  @override
  String get noteAboutGPS =>
      'Примечание: Если вы не хотите использовать GPS или не чувствуете себя в безопасности, вы можете выбрать свой город.';

  @override
  String get downloadingLocationResources =>
      'Скачивание ресурсов местоположения...';

  @override
  String get somethingWentWrong => 'Что-то пошло не так';

  @override
  String get selectYourCountry => 'Выберите свою страну';

  @override
  String get searchForACountry => 'Поиск страны';

  @override
  String get selectYourAdministrator => 'Выберите административный регион';

  @override
  String get searchForAnAdministrator => 'Поиск административного региона';

  @override
  String get searchForACity => 'Поиск города';

  @override
  String get pleaseEnableLocationService =>
      'Пожалуйста, включите службу геолокации';

  @override
  String get donateUs => 'Пожертвуйте нам';

  @override
  String get underDevelopment => 'В разработке';

  @override
  String get versionLoading => 'Загрузка...';

  @override
  String get alQuran => 'Аль-Коран';

  @override
  String get mainMenu => 'Главное меню';

  @override
  String get notes => 'Заметки';

  @override
  String get pinned => 'Закрепленные';

  @override
  String get jumpToAyah => 'Перейти к аяту';

  @override
  String get shareMultipleAyah => 'Поделиться несколькими аятами';

  @override
  String get shareThisApp => 'Поделиться приложением';

  @override
  String get giveRating => 'Оценить';

  @override
  String get bugReport => 'Отчет об ошибке';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get aboutTheApp => 'О приложении';

  @override
  String get resetTheApp => 'Сбросить приложение';

  @override
  String get resetAppWarningTitle => 'Сброс данных приложения';

  @override
  String get resetAppWarningMessage =>
      'Вы уверены, что хотите сбросить приложение? Все ваши данные будут потеряны, и вам придется настроить приложение заново.';

  @override
  String get cancel => 'Отмена';

  @override
  String get reset => 'Сброс';

  @override
  String get shareAppSubject => 'Посмотрите это приложение Аль-Коран!';

  @override
  String shareAppBody(String appLink) {
    return 'Ассаламу алейкум! Посмотрите это приложение Аль-Коран для ежедневного чтения и размышлений. Оно помогает связаться со словами Аллаха. Скачайте здесь: $appLink';
  }

  @override
  String get openDrawerTooltip => 'Открыть меню';

  @override
  String get quran => 'Коран';

  @override
  String get prayer => 'Намаз';

  @override
  String get qibla => 'Кибла';

  @override
  String get audio => 'Аудио';

  @override
  String get surah => 'Сура';

  @override
  String get pages => 'Страницы';

  @override
  String get note => 'Заметка:';

  @override
  String get linkedAyahs => 'Связанные аяты:';

  @override
  String get emptyNoteCollection =>
      'Эта коллекция заметок пуста.\nДобавьте заметки, чтобы увидеть их здесь.';

  @override
  String get emptyPinnedCollection =>
      'Нет закрепленных аятов в этой коллекции.\nЗакрепите аяты, чтобы увидеть их здесь.';

  @override
  String get noContentAvailable => 'Нет доступного содержимого.';

  @override
  String failedToLoadCollections(String error) {
    return 'Не удалось загрузить коллекции: $error';
  }

  @override
  String searchByCollectionName(String collectionType) {
    return 'Поиск по имени $collectionType...';
  }

  @override
  String get sortBy => 'Сортировать по';

  @override
  String noCollectionAddedYet(String collectionType) {
    return 'Нет добавленных $collectionType пока';
  }

  @override
  String pinnedItemsCount(int count) {
    return '$count закрепленных элементов';
  }

  @override
  String notesCount(int count) {
    return '$count заметок';
  }

  @override
  String get emptyNameNotAllowed => 'Пустое имя не разрешено';

  @override
  String updatedTo(String collectionName) {
    return 'Обновлено до $collectionName';
  }

  @override
  String get changeName => 'Изменить имя';

  @override
  String get changeColor => 'Изменить цвет';

  @override
  String get colorUpdated => 'Цвет обновлен';

  @override
  String collectionDeleted(String collectionName) {
    return '$collectionName Удалено';
  }

  @override
  String get delete => 'Удалить';

  @override
  String get save => 'Сохранить';

  @override
  String get collectionNameCannotBeEmpty =>
      'Имя коллекции не может быть пустым.';

  @override
  String get addedNewCollection => 'Добавлена новая коллекция';

  @override
  String ayahCount(int count) {
    return '$count аят';
  }

  @override
  String get byNameAtoZ => 'Имя A-Я';

  @override
  String get byNameZtoA => 'Имя Я-A';

  @override
  String get byElementNumberAscending => 'Номер элемента по возрастанию';

  @override
  String get byElementNumberDescending => 'Номер элемента по убыванию';

  @override
  String get byUpdateDateAscending => 'Дата обновления по возрастанию';

  @override
  String get byUpdateDateDescending => 'Дата обновления по убыванию';

  @override
  String get byCreateDateAscending => 'Дата создания по возрастанию';

  @override
  String get byCreateDateDescending => 'Дата создания по убыванию';

  @override
  String get translationNotFound => 'Перевод не найден';

  @override
  String get translationTitle => 'Перевод:';

  @override
  String get footNoteTitle => 'Сноска:';

  @override
  String get wordByWordTranslation => 'Перевод слово за словом:';

  @override
  String get tafsirButton => 'Тафсир';

  @override
  String get shareButton => 'Поделиться';

  @override
  String get addNoteButton => 'Добавить заметку';

  @override
  String get pinToCollectionButton => 'Закрепить в коллекции';

  @override
  String get shareAsText => 'Поделиться как текст';

  @override
  String get copiedWithTafsir => 'Скопировано с тафсиром';

  @override
  String get shareAsImage => 'Поделиться как изображение';

  @override
  String get shareWithTafsir => 'Поделиться с тафсиром';

  @override
  String get notFound => 'Не найдено';

  @override
  String get noteContentCannotBeEmpty =>
      'Содержимое заметки не может быть пустым.';

  @override
  String get noteSavedSuccessfully => 'Заметка сохранена успешно!';

  @override
  String get selectCollections => 'Выберите коллекции';

  @override
  String get addNote => 'Добавить заметку';

  @override
  String get writeCollectionName => 'Напишите имя коллекции...';

  @override
  String get noCollectionsYetAddANewOne =>
      'Нет коллекций пока. Добавьте новую!';

  @override
  String get pleaseWriteYourNoteFirst =>
      'Пожалуйста, сначала напишите заметку.';

  @override
  String get noCollectionSelected => 'Коллекция не выбрана';

  @override
  String get saveNote => 'Сохранить заметку';

  @override
  String get nextSelectCollections => 'Далее: Выберите коллекции';

  @override
  String get addToPinned => 'Добавить в закрепленные';

  @override
  String get pinnedSavedSuccessfully => 'Закрепленное сохранено успешно!';

  @override
  String get savePinned => 'Сохранить закрепленное';

  @override
  String get closeAudioController => 'Закрыть контроллер аудио';

  @override
  String get previous => 'Предыдущий';

  @override
  String get rewind => 'Перемотать назад';

  @override
  String get fastForward => 'Перемотать вперед';

  @override
  String get playNextAyah => 'Воспроизвести следующий аят';

  @override
  String get repeat => 'Повтор';

  @override
  String get playAsPlaylist => 'Воспроизвести как плейлист';

  @override
  String style(String style) {
    return 'Стиль: $style';
  }

  @override
  String get stopAndClose => 'Остановить и закрыть';

  @override
  String get play => 'Воспроизвести';

  @override
  String get pause => 'Пауза';

  @override
  String get selectReciter => 'Выберите чтеца';

  @override
  String source(String source) {
    return 'Источник: $source';
  }

  @override
  String get newText => 'Новое';

  @override
  String get more => 'Больше: ';

  @override
  String get cacheNotFound => 'Кэш не найден';

  @override
  String get cacheSize => 'Размер кэша';

  @override
  String error(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get clean => 'Очистить';

  @override
  String get lastModified => 'Последнее изменение';

  @override
  String get oneYearAgo => '1 год назад';

  @override
  String monthsAgo(String number) {
    return '$number месяцев назад';
  }

  @override
  String weeksAgo(String number) {
    return '$number недель назад';
  }

  @override
  String daysAgo(String number) {
    return '$number дней назад';
  }

  @override
  String hoursAgo(int hour) {
    return '$hour часов назад';
  }

  @override
  String get aboutAlQuran => 'О Аль-Коране';

  @override
  String get appFullName => 'Аль-Коран (Тафсир, Намаз, Кибла, Аудио)';

  @override
  String get appDescription =>
      'Комплексное исламское приложение для Android, iOS, MacOS, Web, Linux и Windows, предлагающее чтение Корана с тафсиром и несколькими переводами (включая слово за словом), время намаза по всему миру с уведомлениями, компас киблы и синхронизированное чтение слово за словом.';

  @override
  String get dataSourcesNote =>
      'Примечание: Тексты Корана, тафсир, переводы и аудиоресурсы взяты из Quran.com, Everyayah.com и других проверенных открытых источников.';

  @override
  String get adFreePromise =>
      'Это приложение создано для поиска довольства Аллаха. Поэтому оно всегда будет полностью без рекламы.';

  @override
  String get coreFeatures => 'Основные функции';

  @override
  String get coreFeaturesDescription =>
      'Изучите ключевые функции, которые делают Аль-Коран v3 незаменимым инструментом для ваших ежедневных исламских практик:';

  @override
  String get prayerTimesTitle => 'Время намаза и оповещения';

  @override
  String get prayerTimesDescription =>
      'Точные времена намаза для любого местоположения по всему миру с использованием различных методов расчета. Установите напоминания с уведомлениями азана.';

  @override
  String get qiblaDirectionTitle => 'Направление киблы';

  @override
  String get qiblaDirectionDescription =>
      'Легко найдите направление киблы с четким и точным видом компаса.';

  @override
  String get translationTafsirTitle => 'Перевод и тафсир Корана';

  @override
  String get translationTafsirDescription =>
      'Доступ к более 120 книгам переводов (включая слово за словом) на 69 языках и более 30 книгам тафсира.';

  @override
  String get wordByWordAudioTitle => 'Аудио слово за словом и подсветка';

  @override
  String get wordByWordAudioDescription =>
      'Следите за синхронизированным аудио чтением слово за словом и подсветкой для immersive опыта обучения.';

  @override
  String get ayahAudioRecitationTitle => 'Аудио чтение аятов';

  @override
  String get ayahAudioRecitationDescription =>
      'Слушайте полные чтения аятов от более 40 известных чтецов.';

  @override
  String get notesCloudBackupTitle =>
      'Заметки с облачным резервным копированием';

  @override
  String get notesCloudBackupDescription =>
      'Сохраняйте личные заметки и размышления, безопасно сохраненные в облаке (функция в разработке/скоро).';

  @override
  String get crossPlatformSupportTitle => 'Поддержка нескольких платформ';

  @override
  String get crossPlatformSupportDescription =>
      'Поддерживается на Android, Web, Linux и Windows.';

  @override
  String get backgroundAudioPlaybackTitle => 'Воспроизведение аудио в фоне';

  @override
  String get backgroundAudioPlaybackDescription =>
      'Продолжайте слушать чтение Корана даже когда приложение в фоне.';

  @override
  String get audioDataCachingTitle => 'Кэширование аудио и данных';

  @override
  String get audioDataCachingDescription =>
      'Улучшенное воспроизведение и оффлайн возможности с надежным кэшированием аудио и данных Корана.';

  @override
  String get minimalisticInterfaceTitle => 'Минималистичный и чистый интерфейс';

  @override
  String get minimalisticInterfaceDescription =>
      'Легкий в навигации интерфейс с фокусом на пользовательский опыт и читаемость.';

  @override
  String get optimizedPerformanceTitle =>
      'Оптимизированная производительность и размер';

  @override
  String get optimizedPerformanceDescription =>
      'Функциональное приложение, разработанное чтобы быть легким и производительным.';

  @override
  String get languageSupport => 'Поддержка языков';

  @override
  String get languageSupportDescription =>
      'Это приложение предназначено для глобальной аудитории с поддержкой следующих языков (и добавляются еще):';

  @override
  String get technologyAndResources => 'Технологии и ресурсы';

  @override
  String get technologyAndResourcesDescription =>
      'Это приложение построено с использованием передовых технологий и надежных ресурсов:';

  @override
  String get flutterFrameworkTitle => 'Фреймворк Flutter';

  @override
  String get flutterFrameworkDescription =>
      'Построено на Flutter для красивого, нативно компилируемого, мультиплатформенного опыта из единой кодовой базы.';

  @override
  String get advancedAudioEngineTitle => 'Продвинутый аудио движок';

  @override
  String get advancedAudioEngineDescription =>
      'Работает на пакетах Flutter `just_audio` и `just_audio_background` для надежного воспроизведения и контроля аудио.';

  @override
  String get reliableQuranDataTitle => 'Надежные данные Корана';

  @override
  String get reliableQuranDataDescription =>
      'Тексты Аль-Корана, переводы, тафсиры и аудио взяты из проверенных открытых API и баз данных вроде Quran.com & Everyayah.com.';

  @override
  String get prayerTimeEngineTitle => 'Движок времени намаза';

  @override
  String get prayerTimeEngineDescription =>
      'Использует установленные методы расчета для точного времени намаза. Уведомления обрабатываются `flutter_local_notifications` и фоновыми задачами.';

  @override
  String get crossPlatformSupport => 'Поддержка нескольких платформ';

  @override
  String get crossPlatformSupportDescription2 =>
      'Наслаждайтесь seamless доступом на различных платформах:';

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
  String get ourLifetimePromise => 'Наше бессрочное обязательство';

  @override
  String get lifetimePromiseDescription =>
      'ИншаАллах, я лично обещаю обеспечивать непрерывную поддержку и развитие этого приложения на протяжении всей своей жизни, чтобы оно оставалось полезным ресурсом для Уммы.';

  @override
  String get fajr => 'Фаджр';

  @override
  String get sunrise => 'Восход';

  @override
  String get noon => 'Полдень';

  @override
  String get dhuhr => 'Зухр';

  @override
  String get asr => 'Аср';

  @override
  String get sunset => 'Закат';

  @override
  String get maghrib => 'Магриб';

  @override
  String get isha => 'Иша';

  @override
  String get midnight => 'Полночь';

  @override
  String get alarm => 'Будильник';

  @override
  String get notification => 'Уведомление';

  @override
  String formattedAddress(
    String subAdministrativeArea,
    String administrativeArea,
    String country,
  ) {
    return '$subAdministrativeArea, $administrativeArea, $country';
  }

  @override
  String get quranScriptTajweed => 'Таджвид';

  @override
  String get quranScriptUthmani => 'Усмани';

  @override
  String get quranScriptIndopak => 'Индопак';

  @override
  String get sajdaAyah => 'Аят саджда';

  @override
  String get required => 'Обязательно';

  @override
  String get optional => 'Опционально';

  @override
  String get notificationScheduleWarning =>
      'Примечание: Запланированные уведомления или напоминания могут быть пропущены из-за ограничений фоновых процессов ОС вашего телефона. Например: Origin OS от Vivo, One UI от Samsung, ColorOS от Oppo иногда убивают запланированные уведомления или напоминания. Пожалуйста, проверьте настройки ОС, чтобы приложение не было ограничено в фоновых процессах.';

  @override
  String get scrollWithRecitation => 'Прокрутка с чтением';

  @override
  String get quickAccess => 'Быстрый доступ';

  @override
  String get initiallyScrollAyah => 'Изначально прокрутить к аяту';

  @override
  String get tajweedGuide => 'Руководство по таджвиду';

  @override
  String get scrollWithRecitationDesc =>
      'Когда включено, аяты Корана будут автоматически прокручиваться в синхронизации с аудио чтением.';

  @override
  String get configuration => 'Конфигурация';

  @override
  String get restoreFromBackup => 'Восстановить из резервной копии';

  @override
  String get history => 'История';

  @override
  String get search => 'Поиск';

  @override
  String get useAudioStream => 'Использовать потоковое аудио';

  @override
  String get useAudioStreamDesc =>
      'Потоковое аудио напрямую из интернета вместо скачивания.';

  @override
  String get notUseAudioStreamDesc =>
      'Скачивайте аудио для оффлайн использования и снижения потребления данных.';

  @override
  String get audioSettings => 'Настройки аудио';

  @override
  String get playbackSpeed => 'Скорость воспроизведения';

  @override
  String get playbackSpeedDesc => 'Настройте скорость чтения Корана.';

  @override
  String get waitForCurrentDownloadToFinish =>
      'Пожалуйста, подождите завершения текущей загрузки.';

  @override
  String get areYouSure => 'Вы уверены?';

  @override
  String get checkYourInternetConnection =>
      'Проверьте подключение к интернету.';

  @override
  String audioDownloadAlert(int requiredDownload, int totalVersesCount) {
    return 'Нужно скачать $requiredDownload из $totalVersesCount аятов.';
  }

  @override
  String get download => 'Скачать';

  @override
  String get audioDownload => 'Скачивание аудио';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get optimizingQuranScript => 'Оптимизация шрифта Корана';

  @override
  String get supportOnGithub => 'Поддержать на GitHub';

  @override
  String get forbiddenSalatTimes => 'Запрещенные времена намаза';

  @override
  String get prayerTimes => 'Времена намаза';

  @override
  String get hanafi => 'Ханифитский';

  @override
  String get shafie => 'Шафиитский';

  @override
  String get suhurEnd => 'Конец Сухура';

  @override
  String get iftarStart => 'Начало Ифтара';

  @override
  String get tahajjudStart => 'Начало Тахаджуда';

  @override
  String get tahajjud => 'Тахаджуд';

  @override
  String get dhuha => 'Духа';

  @override
  String get indopakFont => 'Шрифт Индопак';

  @override
  String get uthmaniFont => 'Шрифт Усмани';

  @override
  String get close => 'Закрыть';

  @override
  String get goToSettings => 'Перейти в настройки';

  @override
  String get scriptSettingsUpdated => 'Настройки скрипта обновлены';

  @override
  String get scriptSettingsUpdatedDescription =>
      'Мы упростили параметры скрипта и добавили новые шрифты.';

  @override
  String get enterPageNumber => 'Введите номер страницы от 1 до 604';

  @override
  String get deleteMushafData => 'Удалить данные Мусхафа';

  @override
  String get deleteMushafDataDescription =>
      'Вы уверены, что хотите удалить все данные Мусхафа?';

  @override
  String get invalidPage => 'Неверная страница (1-604)';

  @override
  String get goToPage => 'Перейти на страницу';

  @override
  String get resources => 'Ресурсы';

  @override
  String get mushaf => 'Мусхаф';

  @override
  String get circleJojomInQuranScript =>
      'Круглый джазм/сукун в кораническом письме';

  @override
  String get copy => 'Копировать';

  @override
  String get share => 'Поделиться';

  @override
  String get warningMessageOnIndopakTajweedEnable =>
      'Мы обнаружили некоторые проблемы с отображением цвета таджвида индопак на некоторых шрифтах. Поэтому вы можете увидеть несоответствия в отображении цвета скрипта. Вы уверены, что хотите применить таджвид к индопак?';

  @override
  String get apply => 'Применить';

  @override
  String get warning => 'Предупреждение';

  @override
  String get hijri => 'Хиджра';

  @override
  String get gregorian => 'Григорианский';

  @override
  String get prayerTimesCalender => 'Календарь времени молитв';

  @override
  String get allowLocation => 'Разрешить местоположение';

  @override
  String get allowLocationDescription =>
      'Автоматически обновляет время молитв.';

  @override
  String get manualLocation => 'Ручное местоположение';

  @override
  String get manualLocationDescription =>
      'Выберите страну и город вручную. Вам нужно будет обновить местоположение, если вы смените город.';

  @override
  String get selectLocation => 'Выберите местоположение';

  @override
  String get selectCountry => 'Выберите страну';

  @override
  String get selectCity => 'Выберите город';

  @override
  String get sunRising => 'Восход солнца';

  @override
  String get sunSetting => 'Закат солнца';

  @override
  String get sunTopOfTheHead => 'Солнце в зените';

  @override
  String get salatTime => 'Время молитвы';

  @override
  String get forbiddenSalatTime => 'Запрещенное время молитвы';

  @override
  String get translationDatabase => 'База данных переводов';

  @override
  String get translationDatabaseSubtitle =>
      'Загрузка текста выбранного перевода';

  @override
  String get tafsirCommentary => 'Толкование (Тафсир)';

  @override
  String get tafsirCommentarySubtitle => 'Подготовка ресурсов тафсира';

  @override
  String get wordByWordAnalysis => 'Пословный анализ';

  @override
  String get wordByWordAnalysisSubtitle => 'Настройка пословного разбора';

  @override
  String get audioRecitationSegments => 'Аудиосегменты чтецов';

  @override
  String get audioRecitationSegmentsSubtitle =>
      'Настройка временных сегментов аятов';

  @override
  String get locationQiblaMetadata => 'Данные локации и Киблы';

  @override
  String get locationQiblaMetadataSubtitle =>
      'Загрузка данных о геолокации городов';

  @override
  String get preparingResources => 'Подготовка ресурсов...';

  @override
  String get setupCompletedOpeningQuran =>
      'Настройка завершена! Открытие Корана...';

  @override
  String get unexpectedErrorSetup =>
      'Произошла непредвиденная ошибка при настройке.';

  @override
  String get heading => 'Направление';

  @override
  String get alignedWithKaaba => 'Направлено на Каабу';

  @override
  String turnRight(Object degrees) {
    return 'Поверните на $degrees° вправо';
  }

  @override
  String turnLeft(Object degrees) {
    return 'Поверните на $degrees° влево';
  }

  @override
  String get streamingAndNetwork => 'Стриминг и сеть';

  @override
  String get next => 'Следующий';

  @override
  String get now => 'Сейчас';

  @override
  String get current => 'Текущий';

  @override
  String get active => 'Активный';

  @override
  String get activeNow => 'Активен сейчас';

  @override
  String get hours => 'Часы';

  @override
  String get minutes => 'Минуты';

  @override
  String get seconds => 'Секунды';

  @override
  String get fastingAndVoluntaryTimes => 'Время поста и добровольных молитв';

  @override
  String get imsak => 'Имсак';

  @override
  String get ishraqAndDuha => 'Ишрак и Духа';

  @override
  String get lastThirdOfNight => 'Последняя треть ночи';

  @override
  String get awqatAlNahy => 'Запретные времена для молитвы';

  @override
  String get forbiddenSunriseDescription =>
      'От восхода солнца до его подъема на высоту копья (~15 мин)';

  @override
  String get forbiddenNoonDescription =>
      'Когда солнце в зените до наступления полудня (~8 мин)';

  @override
  String get forbiddenSunsetDescription =>
      'Когда солнце желтеет до полного захода (~15 мин)';

  @override
  String get forbiddenTimesHadith =>
      'According to authentic Hadith in Sahih Muslim (832), \'Uqbah ibn \'Amir al-Juhani said:\n\n\"There are three times at which the Messenger of Allah (peace and blessings be upon him) forbade us to pray or to bury our dead:\n1. When the sun begins to rise until it is fully risen (~15 mins after sunrise).\n2. When the sun is at its height at midday until it has passed the meridian (~8-10 mins before Dhuhr).\n3. When the sun begins to set until it has completely set (~15 mins before Maghrib).\"';

  @override
  String get readMoreOnIslamQA => 'Читать полную фетву на IslamQA';

  @override
  String get asrJurisprudence => 'Мазхаб времени Аср';

  @override
  String get shafieDescription => 'Стандарт (Шафии, Малики, Ханбали)';

  @override
  String get hanafiDescription => 'Ханафитский мазхаб';

  @override
  String get shafieShadow => 'Стандарт (Тень 1x)';

  @override
  String get hanafiShadow => 'Ханафи (Тень 2x)';

  @override
  String get calculationAndJurisprudence => 'Расчет и мазхаб';

  @override
  String get notificationsAndAudio => 'Уведомления и звук';

  @override
  String get enablePrayerReminders => 'Включить напоминания о молитве';

  @override
  String get enablePrayerRemindersDescription =>
      'Получайте уведомления для всех предстоящих молитв.';

  @override
  String get adjustReminderTimingDescription =>
      'Настройте время напоминания (+/- минут от времени молитвы).';

  @override
  String get exactTime => 'Точное время';

  @override
  String actualTime(String time) {
    return 'Фактическое: $time';
  }

  @override
  String get jumpToToday => 'Перейти к сегодня';

  @override
  String get dateAndHijri => 'Дата / Хиджра';

  @override
  String get selectedLocation => 'Выбранное местоположение';

  @override
  String nextPrayerLabel(String prayerName) {
    return 'Следующая: $prayerName';
  }

  @override
  String currentPrayerLabel(String prayerName) {
    return 'Сейчас: $prayerName';
  }

  @override
  String startsAt(String prayerName, String time) {
    return '$prayerName начинается в $time';
  }

  @override
  String get continueReading => 'Продолжить чтение';

  @override
  String get lastRead => 'Последнее прочитанное';

  @override
  String get resume => 'Возобновить';

  @override
  String get startReading => 'Начать чтение';

  @override
  String get verses => 'Аяты';

  @override
  String get ayah => 'Аят';

  @override
  String get edit => 'Редактировать';

  @override
  String get searchAll => 'Все';

  @override
  String get searchArabic => 'Арабский';

  @override
  String get searchQuranHint => 'Поиск в Коране, суре, 2:255, переводе...';

  @override
  String get searchFiltersAndOptions => 'Фильтры и параметры поиска';

  @override
  String get exactPhrase => 'Точная фраза';

  @override
  String surahsFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString сур найдено',
      few: '$countString суры найдены',
      one: '$countString сура найдена',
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
      other: '$countString аятов найдено',
      few: '$countString аята найдено',
      one: '$countString аят найден',
    );
    return '$_temp0';
  }

  @override
  String noMatchingSurahs(String query) {
    return 'Нет сур, соответствующих «$query»';
  }

  @override
  String get noResultsFound => 'Ничего не найдено';

  @override
  String get trySearchingFor =>
      'Попробуйте поискать название суры, номер аята (например, 2:255) или темы';

  @override
  String allSurahsCount(int count) {
    return 'Все суры ($count)';
  }

  @override
  String activeShortcutsCount(int count) {
    return 'Активные ярлыки ($count)';
  }

  @override
  String get noActiveShortcuts => 'Активные ярлыки не найдены';

  @override
  String get customize => 'Настроить';

  @override
  String get bismillahPreview => 'Предпросмотр Бисмилля';

  @override
  String get tajweedRules => 'Правила таджвида';

  @override
  String get makki => 'Мекканская';

  @override
  String get madani => 'Мединская';

  @override
  String get exactPhraseMatch => 'Точное совпадение фразы';

  @override
  String get matchExactWordsDesc =>
      'Сопоставлять точные слова в непрерывной последовательности';

  @override
  String get filterBySurah => 'Фильтр по суре';

  @override
  String get all114SurahsEntireQuran => 'Все 114 сур (весь Коран)';

  @override
  String get revelationType => 'Место ниспослания';

  @override
  String get searchInTranslations => 'Поиск в переводах';

  @override
  String get searchInTafsirs => 'Поиск в тафсирах';

  @override
  String activeCount(int selected, int total) {
    return '$selected/$total активно';
  }

  @override
  String get recentSearches => 'Недавние поиски';

  @override
  String get clearAll => 'Очистить всё';

  @override
  String get searchGuideTitle => 'Поиск в Священном Коране';

  @override
  String get searchGuideDescription =>
      'Ищите по названию суры, номеру аята (например, 2:255) или словам в переводах и тафсирах.';

  @override
  String get madani15Line => '15-строчный Мединский';

  @override
  String get totalPagesCount => '604 страницы';

  @override
  String get wordAudio => 'Аудио по словам';

  @override
  String get offlineReady => 'Доступно офлайн';

  @override
  String get vectorFonts => 'Векторные шрифты';

  @override
  String get madaniMushafLayout => 'Макет Мединского Мусхафа';

  @override
  String get kfgqpcDescription => 'Комплекс имени Короля Фахда (V4)';

  @override
  String get downloadingMushafPackage => 'Загрузка пакета Мусхафа...';

  @override
  String get extractingAndInstallingData => 'Извлечение и установка данных...';

  @override
  String get settingUpOfflinePages => 'Настройка офлайн-страниц...';

  @override
  String get fetchingLayoutArchive => 'Получение архива макета...';

  @override
  String get keepAppOpenDuringDownload =>
      'Пожалуйста, не закрывайте приложение до завершения загрузки.';

  @override
  String get downloadFailed => 'Ошибка загрузки';

  @override
  String get retryDownload => 'Повторить загрузку';

  @override
  String get packageSize => 'Размер пакета';

  @override
  String get loadingMushafPage => 'Загрузка страницы Мусхафа...';

  @override
  String get quickPageJump => 'Быстрый переход к странице';

  @override
  String get searchSurahHint => 'Поиск суры по названию или номеру...';

  @override
  String get fullscreen => 'Полноэкранный режим';

  @override
  String get back => 'Назад';

  @override
  String get script => 'Шрифт';

  @override
  String get muted => 'Без звука';

  @override
  String get alerts => 'Оповещения';

  @override
  String get off => 'Выкл';

  @override
  String get on => 'Вкл';

  @override
  String get homeAndLockWidgets => 'Виджеты экрана и блокировки';

  @override
  String get glanceableWidgets => 'Удобные виджеты';

  @override
  String get glanceableWidgetsDesc =>
      'Отображайте ежедневные аяты и время молитв на главном экране и экране блокировки.';

  @override
  String get ayahWidgetDisplayMode => 'Режим отображения виджета аятов';

  @override
  String get dailyInspiringAyah => 'Ежедневный вдохновляющий аят (Избранное)';

  @override
  String get dailyInspiringAyahDesc =>
      'Обновляется каждый день в полночь из коллекции более 365 избранных аятов.';

  @override
  String get lastReadAyah => 'Последний прочитанный аят';

  @override
  String get lastReadAyahDesc =>
      'Синхронизируется с последним прочитанным местом для мгновенного продолжения.';

  @override
  String get pinnedCustomVerse => 'Закрепленный аят';

  @override
  String get randomDailyAyah => 'Случайный ежедневный аят';

  @override
  String get randomDailyAyahDesc =>
      'Выбирает случайный аят каждый день для нового размышления.';

  @override
  String get updateAllWidgetsNow => 'Обновить все виджеты сейчас';

  @override
  String get widgetsUpdatedSuccessfully => 'Виджеты успешно обновлены!';

  @override
  String get ayahPinnedToWidgets =>
      'Аят закреплен на виджетах экрана и блокировки!';

  @override
  String get pinToWidgets => 'Закрепить на виджетах';

  @override
  String get selectPinnedAyah => 'Выберите аят для закрепления';

  @override
  String get saveAndApplyToWidget => 'Сохранить и применить к виджету';

  @override
  String get howToAddWidgets => 'Как добавить виджеты';

  @override
  String get customizeWidgetAyahAndPrayers =>
      'Настроить аят и молитвы в виджете';

  @override
  String get customizeWidgetAyahAndPrayersDesc =>
      'Выберите между ежедневными избранными, последними прочитанными или закрепленными аятами';

  @override
  String get accountAndSync => 'Аккаунт и облачная синхронизация';

  @override
  String get signIn => 'Войти';

  @override
  String get signUp => 'Создать аккаунт';

  @override
  String get signOut => 'Выйти';

  @override
  String get deleteAccount => 'Удалить аккаунт и данные';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountWarning =>
      'Это навсегда удалит ваш аккаунт и все синхронизированные заметки, закладки и историю чтения из облака. Это действие нельзя отменить.';

  @override
  String get deleteAccountConfirm => 'Да, удалить всё';

  @override
  String get syncNow => 'Синхронизировать сейчас';

  @override
  String get syncing => 'Синхронизация...';

  @override
  String get syncSuccess => 'Данные успешно синхронизированы!';

  @override
  String get syncFailed =>
      'Ошибка синхронизации. Проверьте интернет-соединение.';

  @override
  String get googleSignIn => 'Продолжить с Google';

  @override
  String get email => 'Электронная почта';

  @override
  String get password => 'Пароль';

  @override
  String get fullName => 'Полное имя';

  @override
  String get forgotPassword => 'Забыли пароль?';

  @override
  String get sendResetLink => 'Отправить ссылку для сброса';

  @override
  String get resetPasswordEmailSent =>
      'Ссылка для сброса пароля отправлена на вашу почту!';

  @override
  String get continueAsGuest => 'Продолжить как гость';

  @override
  String get alreadyHaveAccount => 'Уже есть аккаунт? Войти';

  @override
  String get dontHaveAccount => 'Нет аккаунта? Зарегистрироваться';

  @override
  String get privacyPolicyNotice =>
      'Продолжая, вы соглашаетесь с нашими Условиями обслуживания и Политикой конфиденциальности.';

  @override
  String get guestUser => 'Гостевой пользователь';

  @override
  String get syncedCloudBackup => 'Облачная синхронизация';

  @override
  String get syncedCloudBackupDesc =>
      'Синхронизируйте заметки, закладки и историю чтения на всех ваших устройствах.';

  @override
  String get alHadith => 'Аль-Хадис';

  @override
  String get hadithCompanion => 'Спутник';

  @override
  String get hadithCompanionDesc =>
      'Сахих аль-Бухари, Муслим и достоверные сборники хадисов.';

  @override
  String get open => 'Открыть';

  @override
  String get install => 'Установить';

  @override
  String get companionApps => 'Сопутствующие приложения';

  @override
  String get hadithCollectionsBrief => 'Бухари, Муслим и др.';

  @override
  String get explore => 'Обзор';

  @override
  String get ourIslamicCompanionApps => 'Наши исламские приложения-спутники';

  @override
  String get ourIslamicCompanionAppsDesc =>
      'Разработано исключительно ради Аллаха (Садака Джария) — 100% бесплатно и без рекламы для мусульманской уммы.';

  @override
  String get reminderRingtone => 'Звук напоминания';

  @override
  String get chooseRingtone => 'Выбрать мелодию';

  @override
  String get chooseRingtoneDescription =>
      'Выберите из системных звуков или аудио устройства';

  @override
  String get defaultSound => 'По умолчанию приложения (notification_sound.wav)';

  @override
  String get systemNotification => 'Системное уведомление по умолчанию';

  @override
  String get systemAlarm => 'Системный будильник по умолчанию';

  @override
  String get systemRingtone => 'Системный звонок телефона';

  @override
  String get previewSound => 'Прослушать звук';

  @override
  String get stopPreview => 'Остановить';

  @override
  String get testNotification => 'Отправить тестовое уведомление';

  @override
  String get testNotificationSent =>
      'Тестовое уведомление отправлено! Проверьте панель уведомлений.';

  @override
  String get quickPresets => 'Быстрый выбор';

  @override
  String get reminderModeOff => 'Выкл';

  @override
  String get reminderModeNotification => 'Уведомление';

  @override
  String get reminderModeAlarm => 'Будильник';

  @override
  String get testAlarm => 'Тест будильника';

  @override
  String get testAlarmSent => 'Тест полноэкранного будильника отправлен';

  @override
  String get stopAlarm => 'Остановить будильник';

  @override
  String get snooze => 'Отложить';

  @override
  String get snoozed10Min => 'Отложено на 10 минут';

  @override
  String get fullScreenAlarmPermission =>
      'Разрешение на полноэкранный будильник';

  @override
  String get fullScreenAlarmPermissionDesc =>
      'Разрешить будильникам включать экран при заблокированном телефоне';

  @override
  String get grantPermission => 'Предоставить разрешение';

  @override
  String get adhanSound => 'Азан';

  @override
  String get batteryOptimizationTitle => 'Исключение из оптимизации батареи';

  @override
  String get batteryOptimizationDesc =>
      'Разрешите работу в фоновом режиме для точного срабатывания будильников намаза';

  @override
  String get prayerGuidanceSetupTitle =>
      'Руководство и настройка напоминаний намаза';

  @override
  String get prayerGuidanceSetupDesc =>
      'Настройте будильники, звук азана и разрешения';

  @override
  String get neverMissAPrayer => 'Не пропускайте намаз';

  @override
  String get prayerGuidanceHeaderDesc =>
      'Выберите между полноэкранным будильником с азаном или мягкими уведомлениями';

  @override
  String get howRemindersWork => 'Как работают напоминания';

  @override
  String get fullScreenAlarmModeTitle => 'Полноэкранный будильник';

  @override
  String get fullScreenAlarmModeDesc =>
      'Включает экран поверх блокировки с азаном, каллиграфией и кнопками. Идеально для Фаджра.';

  @override
  String get gentleNotificationModeTitle => 'Мягкое уведомление';

  @override
  String get gentleNotificationModeDesc =>
      'Обычный баннер со звуком. Ненавязчив и удобен в рабочее время.';

  @override
  String get presetBalanced => 'Сбалансированный';

  @override
  String get presetBalancedSubtitle =>
      'Фаджр будильник ⏰ + Остальные уведомления 🔔';

  @override
  String get presetAllAlarms => 'Все будильники';

  @override
  String get presetAllAlarmsSubtitle =>
      'Полноэкранный будильник для всех намазов';

  @override
  String get presetAllNotifications => 'Все уведомления';

  @override
  String get presetAllNotificationsSubtitle => 'Только мягкие уведомления';

  @override
  String get saveAndReturn => 'Сохранить и вернуться';

  @override
  String get saveAndGetStarted => 'Сохранить и начать';

  @override
  String get granted => 'Предоставлено';

  @override
  String get requiredPermissions => 'Необходимые разрешения';

  @override
  String get skip => 'Пропустить';

  @override
  String get skipForNow => 'Пропустить сейчас';

  @override
  String get exactAlarmPermission => 'Точные будильники';

  @override
  String get exactAlarmPermissionDesc =>
      'Запускает уведомления точно во время молитвы';

  @override
  String get appDefaultTone => 'Стандартный звук приложения';

  @override
  String get systemAlarmTone => 'Системный сигнал будильника';

  @override
  String get customCoordinatesOrAddress => 'Свои координаты / Адрес';

  @override
  String get customCoordinatesOrAddressDesc =>
      'Найдите адрес или введите широту и долготу';

  @override
  String get addressOrTownHint => 'Адрес или название города';

  @override
  String get latitudeRangeLabel => 'Широта (-90..90)';

  @override
  String get longitudeRangeLabel => 'Долгота (-180..180)';

  @override
  String get optionalCityLabelHint => 'Город / название (необязательно)';

  @override
  String get invalidLatitudeError => 'Широта должна быть от -90 до 90';

  @override
  String get invalidLongitudeError => 'Долгота должна быть от -180 до 180';

  @override
  String get lowCompassAccuracyCalibration =>
      'Низкая точность компаса — опишите телефоном восьмерку для калибровки';

  @override
  String get distanceLabel => 'Расстояние';
}
