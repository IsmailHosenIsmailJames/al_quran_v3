import "dart:async";
import "dart:developer";

import "package:al_quran_v3/firebase_options.dart";
import "package:al_quran_v3/l10n/app_localizations.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_sleep_timer_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_ui_cubit.dart";
import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/core/services/background_download_service.dart";
import "package:al_quran_v3/src/features/audio/presentation/screens/audio_download_screen.dart";
import "package:al_quran_v3/src/features/auth/presentation/cubit/auth_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/hafizi_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/indopak_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/madinah_mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/mushaf_cubit.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/hafizi_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/indopak_mushaf_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/kfgqpc_v4_layout_screen.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/screens/madinah_mushaf_screen.dart";
import "package:al_quran_v3/src/features/setup/data/datasources/setup_local_datasource.dart";
import "package:al_quran_v3/src/features/setup/presentation/bloc/download_cubit.dart";
import "package:al_quran_v3/src/features/sync/data/services/cloud_sync_service.dart";
import "package:al_quran_v3/src/features/sync/presentation/cubit/sync_cubit.dart";
import "package:al_quran_v3/src/features/daily_plan/presentation/cubit/streak_cubit.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_core/firebase_core.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/ayah_key_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/player_position_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/player_state_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/reciter_cubit.dart";
import "package:al_quran_v3/src/core/services/platform_services.dart"
    as platform_services;
import "package:al_quran_v3/src/core/localization/languages.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_download_cubit.dart";
import "package:al_quran_v3/src/features/audio/presentation/cubit/audio_loop_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/auto_scroll_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_to_highlight.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/quran_script_function.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/quran_translation_function.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/segmented_resources_manager.dart";
import "package:al_quran_v3/src/features/quran_resources/data/utils/word_by_word_function.dart";
import "package:al_quran_v3/src/core/localization/language_cubit.dart";
import "package:al_quran_v3/src/features/location/presentation/cubit/location_data_qibla_data_cubit.dart";
import "package:adhan_dart/adhan_dart.dart";
import "package:al_quran_v3/src/features/prayer_time/data/services/background_notification_scheduler.dart";
import "package:al_quran_v3/src/features/prayer_time/presentation/screens/prayer_alarm_screen.dart";
import "package:awesome_notifications/awesome_notifications.dart";
import "package:al_quran_v3/src/features/prayer_time/data/services/prayer_background_worker.dart";
import "package:al_quran_v3/src/features/prayer_time/presentation/cubit/prayer_reminder_cubit.dart";
import "package:al_quran_v3/src/features/setup/presentation/screens/setup_screen.dart";
import "package:al_quran_v3/src/features/collections/presentation/screens/collection_page.dart";
import "package:al_quran_v3/src/features/collections/data/datasources/collections_local_datasource.dart";
import "package:al_quran_v3/src/features/home/presentation/screens/home_page.dart";
import "package:al_quran_v3/src/features/home/presentation/cubit/quick_access_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/ayah_by_ayah_in_scroll_info_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/landscape_scroll_effect.dart";
import "package:al_quran_v3/src/features/settings/presentation/cubit/others_settings_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/quran_view_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_cubit.dart";
import "package:al_quran_v3/src/core/theme/controller/theme_state.dart";
import "package:al_quran_v3/src/core/theme/functions/theme_functions.dart";
import "package:al_quran_v3/src/features/home/presentation/cubit/quran_history_cubit.dart";
import "package:al_quran_v3/src/features/quran_script_view/domain/models/script_info.dart";
import "package:al_quran_v3/src/features/quran_script_view/presentation/cubit/word_playing_state_cubit.dart";
import "package:dartx/dartx_io.dart";
import "package:cupertino_ui/cupertino_ui.dart";
import "package:flutter/foundation.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_localizations/flutter_localizations.dart"
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import "package:al_quran_v3/src/core/audio/quran_audio_handler.dart";
import "package:flutter_native_splash/flutter_native_splash.dart";
import "package:google_fonts/google_fonts.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:just_audio_media_kit/just_audio_media_kit.dart";

import "package:al_quran_v3/src/core/utils/navigator_key.dart";
export "package:al_quran_v3/src/core/utils/navigator_key.dart";

import "package:al_quran_v3/src/features/location/presentation/models/location_data_qibla_data_state.dart";

String? applicationDataPath;
platform_services.PlatformOwn platformOwn = platform_services.getPlatform();

Future<void> main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    log(
      "FlutterError: ${details.exception}",
      stackTrace: details.stack,
      name: "CrashHandler",
    );
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    log(
      "Uncaught Platform Error: $error",
      stackTrace: stack,
      name: "CrashHandler",
    );
    return true;
  };

  if (kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS ||
      defaultTargetPlatform == TargetPlatform.windows) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e) {
      debugPrint("Firebase initialization skipped: $e");
    }
  }

  platform_services.initializePlatform();

  if (platformOwn != platform_services.PlatformOwn.isLinux &&
      platformOwn != platform_services.PlatformOwn.isWindows &&
      !kIsWeb) {
    await platform_services.initAwesomeNotification();

    try {
      await QuranAudioHandler.init();
    } catch (e) {
      log("Unable To Config QuranAudioHandler with error: $e");
    }
  } else {
    // by default, windows and linux are enabled
    try {
      JustAudioMediaKit.ensureInitialized();
      JustAudioMediaKit.bufferSize = 8 * 1024 * 1024; // 8 MB
      JustAudioMediaKit.title = "Al Quran Audio";
    } catch (e) {
      log("Unable To Config JustAudioMediaKit with error: $e");
    }
  }
  applicationDataPath = await platform_services.getApplicationDataPath();
  platform_services.applicationDataPath = applicationDataPath;

  if ((platformOwn == platform_services.PlatformOwn.isWindows ||
          platformOwn == platform_services.PlatformOwn.isLinux) &&
      applicationDataPath != null) {
    Hive.init("$applicationDataPath/db");
  } else {
    await Hive.initFlutter();
  }

  await Hive.openBox("user");
  await configureDependencies();

  MyAppLocalization initialLocale = await LanguageCubit.getInitialLocale();

  await QuranTranslationFunction.init(locale: initialLocale.locale);
  await WordByWordFunction.init();
  await Hive.openBox(CollectionType.notes.name);
  await Hive.openBox(CollectionType.pinned.name);
  await SegmentedResourcesManager.init();
  await getIt<ReciterCubit>().reload();

  final scriptOnDb = Hive.box("user").get(
    "selected_quran_script_type",
    defaultValue: QuranScriptType.values.first.name,
  );

  final userScript =
      QuranScriptType.values.firstOrNullWhere(
        (element) => scriptOnDb == element.name,
      ) ??
      QuranScriptType.uthmani;

  await QuranScriptFunction.initAllScripts(initialScript: userScript);

  await ThemeFunctions.initThemeFunction();

  LocationQiblaPrayerDataState locationQiblaPrayerDataState =
      await LocationQiblaPrayerDataCubit.getSavedState();

  try {
    await ReminderScheduler.init();
  } catch (e) {
    log("ReminderScheduler initialization skipped: $e");
  }

  if (platformOwn != platform_services.PlatformOwn.isLinux &&
      platformOwn != platform_services.PlatformOwn.isWindows &&
      !kIsWeb) {
    try {
      PrayerBackgroundWorker.registerWorker();
    } catch (e) {
      log("Background worker initialization skipped: $e");
    }
  }

  runApp(
    MyApp(
      initialLocale: initialLocale,
      locationQiblaPrayerDataState: locationQiblaPrayerDataState,
    ),
  );
  platform_services.hideLoadingIndicator();
}

TextTheme _applyGoogleFont(TextTheme base, TextStyle Function() fontGetter) {
  final fontStyle = fontGetter();
  return base.apply(
    fontFamily: fontStyle.fontFamily,
    fontFamilyFallback: fontStyle.fontFamilyFallback,
  );
}

TextTheme getTextTheme(Locale locale, bool isDarkMode) {
  final textTheme = isDarkMode
      ? ThemeData.dark().textTheme
      : ThemeData.light().textTheme;

  switch (locale.languageCode) {
    case "ar":
    case "fa":
    case "ps": // Pashto
    case "ug": // Uighur
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansArabic);
    case "ur":
      return _applyGoogleFont(textTheme, GoogleFonts.notoNastaliqUrdu);
    case "bn":
    case "as": // Assamese
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansBengali);
    case "pa": // Punjabi
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansGurmukhi);
    case "ru": // Russian
    case "kk": // Kazakh
      return _applyGoogleFont(textTheme, GoogleFonts.notoSans);
    case "hi":
    case "mr": // Marathi
    case "ne": // Nepali
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansDevanagari);
    case "ja":
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansJp);
    case "ko":
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansKr);
    case "zh":
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansSc);
    case "ta": // Tamil
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansTamil);
    case "te": // Telugu
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansTelugu);
    case "kn": // Kannada
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansKannada);
    case "ml": // Malayalam
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansMalayalam);
    case "gu": // Gujarati
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansGujarati);
    case "si": // Sinhala
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansSinhala);
    case "th": // Thai
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansThai);
    case "km": // Khmer
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansKhmer);
    case "he": // Hebrew
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansHebrew);
    case "am": // Amharic
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansEthiopic);
    case "dv": // Divehi
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansThaana);
    case "zgh": // Amazigh
      return _applyGoogleFont(textTheme, GoogleFonts.notoSansTifinagh);
    default:
      return _applyGoogleFont(textTheme, GoogleFonts.notoSans);
  }
}

class MyApp extends StatefulWidget {
  final MyAppLocalization initialLocale;
  final LocationQiblaPrayerDataState locationQiblaPrayerDataState;

  const MyApp({
    super.key,
    required this.initialLocale,
    required this.locationQiblaPrayerDataState,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  StreamSubscription? _syncSubscription;
  StreamSubscription<String>? _downloadNavSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Auto-sync on startup if already authenticated
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        getIt<SyncCubit>().sync(user.uid);
      }
    } catch (_) {}

    // Listen to sync completion events to dynamically reload active UI cubits
    try {
      _syncSubscription = getIt<CloudSyncService>().onSyncCompleted.listen((_) {
        try {
          getIt<QuranHistoryCubit>().reload();
          getIt<QuickAccessCubit>().reload();
          getIt<ReciterCubit>().reload();
        } catch (_) {}
      });
    } catch (_) {}

    // Hydrate active background downloads & notification tap navigation
    try {
      if (getIt.isRegistered<BackgroundDownloadService>()) {
        final bgService = getIt<BackgroundDownloadService>();
        bgService.ensureListening();
        _downloadNavSubscription = bgService.navigationEvents.listen(
          _handleDownloadNotificationNavigation,
        );
        bgService.consumePendingNavigationTarget().then((target) {
          if (target != null && target.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _handleDownloadNotificationNavigation(target);
            });
          }
        });
      }
      if (getIt.isRegistered<MushafCubit>()) {
        getIt<MushafCubit>().syncFromBackground();
      }
      if (getIt.isRegistered<IndoPakMushafCubit>()) {
        getIt<IndoPakMushafCubit>().syncFromBackground();
      }
      if (getIt.isRegistered<HafiziMushafCubit>()) {
        getIt<HafiziMushafCubit>().syncFromBackground();
      }
      if (getIt.isRegistered<MadinahMushafCubit>()) {
        getIt<MadinahMushafCubit>().syncFromBackground();
      }
      if (getIt.isRegistered<AudioDownloadCubit>()) {
        getIt<AudioDownloadCubit>().syncFromBackground();
      }
      if (!isSetupComplete() && getIt.isRegistered<DownloadCubit>()) {
        getIt<DownloadCubit>().checkAndResumePendingSetup();
      }
    } catch (_) {}

    // Check if launched directly from full-screen alarm notification
    try {
      AwesomeNotifications()
          .getInitialNotificationAction(removeFromActionEvents: true)
          .then((initialAction) {
            if (initialAction != null &&
                initialAction.payload?["type"] == "alarm") {
              final prayerName = initialAction.payload?["prayer"];
              final timeStr = initialAction.payload?["time"];
              if (prayerName != null) {
                final prayer = Prayer.values.cast<Prayer?>().firstWhere(
                  (p) => p?.name.toLowerCase() == prayerName.toLowerCase(),
                  orElse: () => null,
                );
                if (prayer != null) {
                  final time = timeStr != null
                      ? DateTime.tryParse(timeStr)
                      : null;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    navigateToPrayerAlarmScreen(
                      prayer,
                      time ?? DateTime.now(),
                      initialAction.id ?? 0,
                    );
                  });
                }
              }
            }
          });
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      try {
        if (getIt.isRegistered<MushafCubit>()) {
          getIt<MushafCubit>().syncFromBackground();
        }
        if (getIt.isRegistered<IndoPakMushafCubit>()) {
          getIt<IndoPakMushafCubit>().syncFromBackground();
        }
        if (getIt.isRegistered<HafiziMushafCubit>()) {
          getIt<HafiziMushafCubit>().syncFromBackground();
        }
        if (getIt.isRegistered<MadinahMushafCubit>()) {
          getIt<MadinahMushafCubit>().syncFromBackground();
        }
        if (getIt.isRegistered<AudioDownloadCubit>()) {
          getIt<AudioDownloadCubit>().syncFromBackground();
        }
        if (!isSetupComplete() && getIt.isRegistered<DownloadCubit>()) {
          getIt<DownloadCubit>().checkAndResumePendingSetup();
        }
        if (getIt.isRegistered<BackgroundDownloadService>()) {
          getIt<BackgroundDownloadService>()
              .consumePendingNavigationTarget()
              .then((target) {
            if (target != null && target.isNotEmpty) {
              _handleDownloadNotificationNavigation(target);
            }
          });
        }
      } catch (_) {}
    }
  }

  void _handleDownloadNotificationNavigation(String target) {
    final navState = navigatorKey.currentState;
    if (navState == null) return;
    if (target == "mushaf") {
      if (!isSetupComplete()) return;
      navState.push(
        MaterialPageRoute(builder: (_) => const KfgqpcV4LayoutScreen()),
      );
    } else if (target == "mushaf:indopak") {
      if (!isSetupComplete()) return;
      navState.push(
        MaterialPageRoute(builder: (_) => const IndopakMushafScreen()),
      );
    } else if (target == "mushaf:hafizi") {
      if (!isSetupComplete()) return;
      navState.push(
        MaterialPageRoute(builder: (_) => const HafiziMushafScreen()),
      );
    } else if (target == "mushaf:madinah") {
      if (!isSetupComplete()) return;
      navState.push(
        MaterialPageRoute(builder: (_) => const MadinahMushafScreen()),
      );
    } else if (target == "audio") {
      if (!isSetupComplete()) return;
      navState.push(
        MaterialPageRoute(builder: (_) => const AudioDownloadScreen()),
      );
    } else if (target == "setup") {
      if (!isSetupComplete() && getIt.isRegistered<DownloadCubit>()) {
        getIt<DownloadCubit>().checkAndResumePendingSetup();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _downloadNavSubscription?.cancel();
    _syncSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    FlutterNativeSplash.remove();
    final PageTransitionsTheme pageTransitionsTheme =
        const PageTransitionsTheme(
          builders: <TargetPlatform, PageTransitionsBuilder>{
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
            TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          },
        );
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => getIt<ThemeCubit>()),
        BlocProvider(create: (context) => getIt<AudioUiCubit>()),
        BlocProvider(create: (context) => getIt<PlayerPositionCubit>()),
        BlocProvider(create: (context) => getIt<AyahKeyCubit>()),
        BlocProvider(create: (context) => getIt<AyahByAyahInScrollInfoCubit>()),
        BlocProvider(
          create: (context) => getIt<LocationQiblaPrayerDataCubit>(
            param1: widget.locationQiblaPrayerDataState,
          ),
        ),
        BlocProvider(create: (context) => getIt<ReciterCubit>()),
        BlocProvider(create: (context) => getIt<PlayerStateCubit>()),
        BlocProvider(create: (context) => getIt<WordPlayingStateCubit>()),
        BlocProvider(create: (context) => getIt<AudioSleepTimerCubit>()),
        BlocProvider(create: (context) => getIt<QuranViewCubit>()),
        BlocProvider(create: (context) => getIt<PrayerReminderCubit>()),
        BlocProvider(create: (context) => getIt<OthersSettingsCubit>()),
        BlocProvider(
          create: (context) =>
              getIt<LanguageCubit>(param1: widget.initialLocale),
        ),
        BlocProvider(create: (context) => getIt<LandscapeScrollEffect>()),
        BlocProvider(create: (context) => getIt<QuickAccessCubit>()),
        BlocProvider(create: (context) => getIt<QuranHistoryCubit>()),
        BlocProvider(create: (context) => getIt<AudioDownloadCubit>()),
        BlocProvider(create: (context) => getIt<MushafCubit>()),
        BlocProvider(create: (context) => getIt<IndoPakMushafCubit>()),
        BlocProvider(create: (context) => getIt<HafiziMushafCubit>()),
        BlocProvider(create: (context) => getIt<MadinahMushafCubit>()),
        BlocProvider(create: (context) => getIt<DownloadCubit>()),
        BlocProvider(create: (context) => getIt<AudioLoopCubit>()),
        BlocProvider(create: (context) => getIt<AyahToHighlight>()),
        BlocProvider(create: (context) => getIt<AutoScrollCubit>()),
        BlocProvider(create: (context) => getIt<AuthCubit>()),
        BlocProvider(create: (context) => getIt<SyncCubit>()),
        BlocProvider(create: (context) => getIt<StreakCubit>()..loadStreak()),
      ],

      child: BlocBuilder<LanguageCubit, MyAppLocalization>(
        builder: (context, languageState) {
          return BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              return MaterialApp(
                navigatorKey: navigatorKey,
                debugShowCheckedModeBanner: false,
                color: themeState.primary,
                locale: languageState.locale,
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: AppLocalizations.supportedLocales,
                onGenerateTitle: (context) =>
                    AppLocalizations.of(context).appFullName,
                theme: ThemeData(brightness: Brightness.light).copyWith(
                  scaffoldBackgroundColor: const Color(0xFFF9FAFB),
                  cardColor: Colors.white,
                  dividerColor: Colors.grey.shade200,
                  pageTransitionsTheme: pageTransitionsTheme,
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: themeState.primary,
                    brightness: Brightness.light,
                  ).copyWith(surface: Colors.white),
                  dialogTheme: const DialogThemeData(
                    backgroundColor: Colors.white,
                    surfaceTintColor: Colors.transparent,
                  ),
                  elevatedButtonTheme: ElevatedButtonThemeData(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeState.primary,
                      foregroundColor: Colors.white,
                      iconColor: Colors.white,
                      elevation: 0,
                    ),
                  ),
                  bottomSheetTheme: const BottomSheetThemeData(
                    backgroundColor: Colors.white,
                    surfaceTintColor: Colors.transparent,
                  ),
                  textTheme: getTextTheme(languageState.locale, false),
                  appBarTheme: AppBarTheme(
                    backgroundColor: Colors.white,
                    surfaceTintColor: Colors.transparent,
                    scrolledUnderElevation: 0,
                    elevation: 0,
                    titleSpacing: 0,
                    iconTheme: IconThemeData(color: Colors.grey.shade800),
                  ),
                  chipTheme: ChipThemeData(
                    checkmarkColor: Colors.white,
                    selectedColor: themeState.primary,
                    backgroundColor: Colors.white,
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade800,
                    ),
                    secondaryLabelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  bottomNavigationBarTheme: BottomNavigationBarThemeData(
                    backgroundColor: Colors.white,
                    elevation: 0,
                    selectedItemColor: themeState.primary,
                    unselectedItemColor: Colors.grey.shade600,
                    type: BottomNavigationBarType.fixed,
                  ),
                ),
                darkTheme: ThemeData(brightness: Brightness.dark).copyWith(
                  scaffoldBackgroundColor: const Color(0xFF121212),
                  cardColor: const Color(0xFF181818),
                  dividerColor: Colors.white.withValues(alpha: 0.08),
                  pageTransitionsTheme: pageTransitionsTheme,
                  colorScheme: ColorScheme.fromSeed(
                    seedColor: themeState.primary,
                    brightness: Brightness.dark,
                  ).copyWith(surface: const Color(0xFF181818)),
                  dialogTheme: const DialogThemeData(
                    backgroundColor: Color(0xFF181818),
                    surfaceTintColor: Colors.transparent,
                  ),
                  chipTheme: ChipThemeData(
                    checkmarkColor: Colors.white,
                    selectedColor: themeState.primary,
                    backgroundColor: const Color(0xFF1E1E1E),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade300,
                    ),
                    secondaryLabelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  elevatedButtonTheme: ElevatedButtonThemeData(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeState.primary,
                      foregroundColor: Colors.white,
                      iconColor: Colors.white,
                      elevation: 0,
                    ),
                  ),
                  bottomSheetTheme: const BottomSheetThemeData(
                    backgroundColor: Color(0xFF181818),
                    surfaceTintColor: Colors.transparent,
                  ),
                  textTheme: getTextTheme(languageState.locale, true),
                  appBarTheme: const AppBarTheme(
                    backgroundColor: Color(0xFF121212),
                    surfaceTintColor: Colors.transparent,
                    scrolledUnderElevation: 0,
                    elevation: 0,
                    titleSpacing: 0,
                    iconTheme: IconThemeData(color: Colors.white),
                  ),
                  bottomNavigationBarTheme: BottomNavigationBarThemeData(
                    backgroundColor: const Color(0xFF121212),
                    elevation: 0,
                    selectedItemColor: themeState.primary,
                    unselectedItemColor: Colors.grey.shade400,
                    type: BottomNavigationBarType.fixed,
                  ),
                ),
                themeMode: themeState.themeMode,
                home: isSetupComplete()
                    ? const HomePage()
                    : const SetupScreen(),
              );
            },
          );
        },
      ),
    );
  }

  bool isSetupComplete() {
    final userBox = Hive.box("user");
    if (userBox.get(
          SetupLocalDataSource.keySetupInProgress,
          defaultValue: false,
        ) ==
        true) {
      return false;
    }
    if (userBox.get("is_setup_complete", defaultValue: false) == true) {
      return true;
    }
    // Backward compatibility: If the user previously configured language/translation
    if (userBox.get("app_language") != null ||
        userBox.get("selected_quran_translation_book") != null ||
        userBox.get("selected_quran_tafsir_book") != null ||
        userBox.get("last_ayah_current") != null) {
      userBox.put("is_setup_complete", true);
      return true;
    }
    return false;
  }
}
