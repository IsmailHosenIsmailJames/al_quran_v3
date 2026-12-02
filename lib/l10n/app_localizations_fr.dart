// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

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
    return 'Le tafsir n\'est pas disponible pour $ayahKey';
  }

  @override
  String tafsirFoundAt(String anotherAyahLinkKey) {
    return 'Le tafsir se trouve à : $anotherAyahLinkKey';
  }

  @override
  String tafsirJumpTo(String anotherAyahLinkKey) {
    return 'Aller à $anotherAyahLinkKey';
  }

  @override
  String get hizb => 'Hizb';

  @override
  String get juz => 'Juz';

  @override
  String get page => 'Page';

  @override
  String get ruku => 'Ruku';

  @override
  String get languageSettings => 'Paramètres de langue';

  @override
  String surahAyah(String surahName, String ayahKey) {
    return '$surahName $ayahKey';
  }

  @override
  String ayahsCount(String count) {
    return '$count versets';
  }

  @override
  String get saveAndDownload => 'Enregistrer et télécharger';

  @override
  String get appSetup => 'App Setup';

  @override
  String get appLanguage => 'Langue de l\'app';

  @override
  String get selectAppLanguage => 'Sélectionnez la langue de l\'app...';

  @override
  String get pleaseSelectOne => 'Veuillez en sélectionner une';

  @override
  String get quranTranslationLanguage => 'Langue de traduction du Coran';

  @override
  String get selectTranslationLanguage =>
      'Sélectionnez la langue de traduction...';

  @override
  String get quranTranslationBook => 'Livre de traduction du Coran';

  @override
  String get selectTranslationBook => 'Sélectionnez le livre de traduction...';

  @override
  String get quranTafsirLanguage => 'Langue du tafsir du Coran';

  @override
  String get selectTafsirLanguage => 'Sélectionnez la langue du tafsir...';

  @override
  String get quranTafsirBook => 'Livre de tafsir du Coran';

  @override
  String get selectTafsirBook => 'Sélectionnez le livre de tafsir...';

  @override
  String get quranScriptAndStyle => 'Écriture et style du Coran';

  @override
  String get justAMoment => 'Un instant...';

  @override
  String processProgress(String processName, String percentage) {
    return '$processName $percentage';
  }

  @override
  String get success => 'Succès';

  @override
  String get retry => 'Réessayer';

  @override
  String get unableToDownloadResources =>
      'Impossible de télécharger les ressources...\nQuelque chose s\'est mal passé';

  @override
  String get downloadingSegmentedQuranRecitation =>
      'Téléchargement de la récitation mot à mot du Coran';

  @override
  String get processingSegmentedQuranRecitation =>
      'Traitement de la récitation mot à mot du Coran';

  @override
  String get footnote => 'Note de bas de page';

  @override
  String get tafsir => 'Tafsir';

  @override
  String get wordByWord => 'Mot par mot';

  @override
  String get pleaseSelectRequiredOption =>
      'Veuillez sélectionner l\'option requise';

  @override
  String get rememberHomeTab => 'Se souvenir de l\'onglet d\'accueil';

  @override
  String get rememberHomeTabSubtitle =>
      'L\'app se souviendra du dernier onglet ouvert sur l\'écran d\'accueil.';

  @override
  String get wakeLock => 'Garder l\'écran allumé';

  @override
  String get wakeLockSubtitle =>
      'Empêche l\'écran de s\'éteindre automatiquement pendant la lecture.';

  @override
  String get settings => 'Paramètres';

  @override
  String get appTheme => 'Thème de l\'app';

  @override
  String get quranStyle => 'Style du Coran';

  @override
  String get changeTheme => 'Changer de thème';

  @override
  String get verseCount => 'Nombre de versets : ';

  @override
  String get translation => 'Traduction';

  @override
  String get tafsirNotFound => 'Non trouvé';

  @override
  String get moreInfo => 'plus d\'infos';

  @override
  String get playAudio => 'Lire l\'audio';

  @override
  String get preview => 'Aperçu';

  @override
  String get loading => 'Chargement...';

  @override
  String get errorFetchingAddress =>
      'Erreur lors de la récupération de l\'adresse';

  @override
  String get addressNotAvailable => 'Adresse non disponible';

  @override
  String get latitude => 'Latitude : ';

  @override
  String get longitude => 'Longitude : ';

  @override
  String get name => 'Nom : ';

  @override
  String get location => 'Emplacement : ';

  @override
  String get parameters => 'Paramètres : ';

  @override
  String get selectCalculationMethod =>
      'Sélectionnez la méthode de calcul des prières';

  @override
  String get shareSelectAyahs => 'Partager les versets sélectionnés';

  @override
  String get selectionEmpty => 'Aucun verset sélectionné';

  @override
  String get generatingImagePleaseWait =>
      'Génération de l\'image... Veuillez patienter';

  @override
  String get asImage => 'Sous forme d\'image';

  @override
  String get asText => 'Sous forme de texte';

  @override
  String get playFromSelectedAyah => 'Lire à partir du verset sélectionné';

  @override
  String get toTafsir => 'Au tafsir';

  @override
  String get selectAyah => 'Sélectionnez un verset';

  @override
  String get toAyah => 'Au verset';

  @override
  String get searchForASurah => 'Rechercher une sourate';

  @override
  String get bugReportTitle => 'Rapport de bug';

  @override
  String get audioCached => 'Audio mis en cache';

  @override
  String get others => 'Autres';

  @override
  String get quranTranslationAyahOneMustEnabled =>
      'Coran|Traduction|Verset, un doit être activé';

  @override
  String get quranFontSize => 'Taille de police du Coran';

  @override
  String get quranLineHeight => 'Hauteur de ligne du Coran';

  @override
  String get translationAndTafsirFontSize =>
      'Taille de police de la traduction et du tafsir';

  @override
  String get quranAyah => 'Verset du Coran';

  @override
  String get topToolbar => 'Barre d\'outils supérieure';

  @override
  String get keepOpenWordByWord => 'Garder ouvert mot par mot';

  @override
  String get wordByWordHighlight => 'Surlignage mot par mot';

  @override
  String get quranScriptSettings => 'Paramètres d\'écriture du Coran';

  @override
  String surahName(String nameSimple) {
    return '$nameSimple';
  }

  @override
  String get pageNumber => 'Page : ';

  @override
  String get quranResources => 'Ressources du Coran';

  @override
  String alreadySelected(String name) {
    return 'La langue \'$name\' est déjà sélectionnée.';
  }

  @override
  String get unableToGetCompassData =>
      'Impossible d\'obtenir les données de la boussole';

  @override
  String get deviceDoesNotHaveSensors => 'L\'appareil n\'a pas de capteurs !';

  @override
  String get north => 'N';

  @override
  String get east => 'E';

  @override
  String get south => 'S';

  @override
  String get west => 'O';

  @override
  String get address => 'Adresse : ';

  @override
  String get change => 'Changer';

  @override
  String get calculationMethod => 'Méthode de calcul : ';

  @override
  String get downloadPrayerTime => 'Télécharger les horaires de prière';

  @override
  String get calculationMethodsListEmpty =>
      'La liste des méthodes de calcul est vide.';

  @override
  String get noCalculationMethodWithLocationData =>
      'Aucune méthode de calcul avec données de localisation n\'a été trouvée.';

  @override
  String get prayerSettings => 'Paramètres de prière';

  @override
  String get reminderSettings => 'Paramètres de rappel';

  @override
  String get adjustReminderTime => 'Ajuster l\'heure de rappel';

  @override
  String get enforceAlarmSound => 'Forcer le son de l\'alarme';

  @override
  String get enforceAlarmSoundDescription =>
      'Si activé, cette fonction jouera l\'alarme au volume défini ici, même si le son de votre téléphone est bas. Cela assure que vous ne manquiez pas l\'alarme à cause d\'un volume faible.';

  @override
  String get volume => 'Volume';

  @override
  String get atPrayerTime => 'À l\'heure de la prière';

  @override
  String minBefore(int minutes) {
    return '$minutes min avant';
  }

  @override
  String minAfter(int minutes) {
    return '$minutes min après';
  }

  @override
  String prayerTimeIsAt(String prayerName, String prayerTime) {
    return '$prayerName est à $prayerTime';
  }

  @override
  String itsTimeOf(String prayerName) {
    return 'C\'est l\'heure de $prayerName';
  }

  @override
  String get stopTheAdhan => 'Arrêter l\'Adhan';

  @override
  String dateFoundEmpty(String date) {
    return '$date trouvé vide';
  }

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get left => 'Restant';

  @override
  String reminderAdded(String prayerName) {
    return 'Rappel pour $prayerName ajouté';
  }

  @override
  String get allowNotificationPermission =>
      'Veuillez autoriser la permission de notification pour utiliser cette fonction';

  @override
  String reminderRemoved(String prayerName) {
    return 'Rappel pour $prayerName supprimé';
  }

  @override
  String get getPrayerTimesAndQibla =>
      'Obtenir les horaires de prière et la Qibla';

  @override
  String get getPrayerTimesAndQiblaDescription =>
      'Calculez les horaires de prière et la Qibla pour n\'importe quel emplacement.';

  @override
  String get getFromGPS => 'Obtenir via GPS';

  @override
  String get or => 'Ou';

  @override
  String get selectYourCity => 'Sélectionnez votre ville';

  @override
  String get noteAboutGPS =>
      'Note : Si vous ne voulez pas utiliser le GPS ou ne vous sentez pas en sécurité, vous pouvez sélectionner votre ville.';

  @override
  String get downloadingLocationResources =>
      'Téléchargement des ressources de localisation...';

  @override
  String get somethingWentWrong => 'Quelque chose s\'est mal passé';

  @override
  String get selectYourCountry => 'Sélectionnez votre pays';

  @override
  String get searchForACountry => 'Rechercher un pays';

  @override
  String get selectYourAdministrator =>
      'Sélectionnez votre région administrative';

  @override
  String get searchForAnAdministrator => 'Rechercher une région administrative';

  @override
  String get searchForACity => 'Rechercher une ville';

  @override
  String get pleaseEnableLocationService =>
      'Veuillez activer le service de localisation';

  @override
  String get donateUs => 'Faites-nous un don';

  @override
  String get underDevelopment => 'En développement';

  @override
  String get versionLoading => 'Chargement...';

  @override
  String get alQuran => 'Al Coran';

  @override
  String get mainMenu => 'Menu principal';

  @override
  String get notes => 'Notes';

  @override
  String get pinned => 'Épinglé';

  @override
  String get jumpToAyah => 'Aller au verset';

  @override
  String get shareMultipleAyah => 'Partager plusieurs versets';

  @override
  String get shareThisApp => 'Partager cette app';

  @override
  String get giveRating => 'Donner une note';

  @override
  String get bugReport => 'Rapport de bug';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get aboutTheApp => 'À propos de l\'app';

  @override
  String get resetTheApp => 'Réinitialiser l\'app';

  @override
  String get resetAppWarningTitle => 'Réinitialiser les données de l\'app';

  @override
  String get resetAppWarningMessage =>
      'Êtes-vous sûr de vouloir réinitialiser l\'app ? Toutes vos données seront perdues, et vous devrez configurer l\'app depuis le début.';

  @override
  String get cancel => 'Annuler';

  @override
  String get reset => 'Réinitialiser';

  @override
  String get shareAppSubject => 'Découvrez cette app Al Coran !';

  @override
  String shareAppBody(String appLink) {
    return 'Assalamualaikum ! Découvrez cette app Al Coran pour une lecture et une réflexion quotidiennes. Elle aide à se connecter avec les paroles d\'Allah. Téléchargez ici : $appLink';
  }

  @override
  String get openDrawerTooltip => 'Ouvrir le tiroir';

  @override
  String get quran => 'Coran';

  @override
  String get prayer => 'Prière';

  @override
  String get qibla => 'Qibla';

  @override
  String get audio => 'Audio';

  @override
  String get surah => 'Sourate';

  @override
  String get pages => 'Pages';

  @override
  String get note => 'Note :';

  @override
  String get linkedAyahs => 'Versets liés :';

  @override
  String get emptyNoteCollection =>
      'Cette collection de notes est vide.\nAjoutez des notes pour les voir ici.';

  @override
  String get emptyPinnedCollection =>
      'Aucun verset épinglé dans cette collection pour l\'instant.\nÉpinglez des versets pour les voir ici.';

  @override
  String get noContentAvailable => 'Aucun contenu disponible.';

  @override
  String failedToLoadCollections(String error) {
    return 'Échec du chargement des collections : $error';
  }

  @override
  String searchByCollectionName(String collectionType) {
    return 'Rechercher par nom de $collectionType...';
  }

  @override
  String get sortBy => 'Trier par';

  @override
  String noCollectionAddedYet(String collectionType) {
    return 'Aucune $collectionType ajoutée pour l\'instant';
  }

  @override
  String pinnedItemsCount(int count) {
    return '$count éléments épinglés';
  }

  @override
  String notesCount(int count) {
    return '$count notes';
  }

  @override
  String get emptyNameNotAllowed => 'Nom vide non autorisé';

  @override
  String updatedTo(String collectionName) {
    return 'Mis à jour vers $collectionName';
  }

  @override
  String get changeName => 'Changer le nom';

  @override
  String get changeColor => 'Changer la couleur';

  @override
  String get colorUpdated => 'Couleur mise à jour';

  @override
  String collectionDeleted(String collectionName) {
    return '$collectionName supprimé';
  }

  @override
  String get delete => 'Supprimer';

  @override
  String get save => 'Enregistrer';

  @override
  String get collectionNameCannotBeEmpty =>
      'Le nom de la collection ne peut pas être vide.';

  @override
  String get addedNewCollection => 'Nouvelle collection ajoutée';

  @override
  String ayahCount(int count) {
    return '$count verset';
  }

  @override
  String get byNameAtoZ => 'Nom A-Z';

  @override
  String get byNameZtoA => 'Nom Z-A';

  @override
  String get byElementNumberAscending => 'Numéro d\'élément croissant';

  @override
  String get byElementNumberDescending => 'Numéro d\'élément décroissant';

  @override
  String get byUpdateDateAscending => 'Date de mise à jour croissante';

  @override
  String get byUpdateDateDescending => 'Date de mise à jour décroissante';

  @override
  String get byCreateDateAscending => 'Date de création croissante';

  @override
  String get byCreateDateDescending => 'Date de création décroissante';

  @override
  String get translationNotFound => 'Traduction non trouvée';

  @override
  String get translationTitle => 'Traduction :';

  @override
  String get footNoteTitle => 'Note de bas de page :';

  @override
  String get wordByWordTranslation => 'Traduction mot par mot :';

  @override
  String get tafsirButton => 'Tafsir';

  @override
  String get shareButton => 'Partager';

  @override
  String get addNoteButton => 'Ajouter une note';

  @override
  String get pinToCollectionButton => 'Épingler à la collection';

  @override
  String get shareAsText => 'Partager sous forme de texte';

  @override
  String get copiedWithTafsir => 'Copié avec tafsir';

  @override
  String get shareAsImage => 'Partager sous forme d\'image';

  @override
  String get shareWithTafsir => 'Partager avec tafsir';

  @override
  String get notFound => 'Non trouvé';

  @override
  String get noteContentCannotBeEmpty =>
      'Le contenu de la note ne peut pas être vide.';

  @override
  String get noteSavedSuccessfully => 'Note enregistrée avec succès !';

  @override
  String get selectCollections => 'Sélectionnez les collections';

  @override
  String get addNote => 'Ajouter une note';

  @override
  String get writeCollectionName => 'Écrivez le nom de la collection...';

  @override
  String get noCollectionsYetAddANewOne =>
      'Aucune collection pour l\'instant. Ajoutez-en une nouvelle !';

  @override
  String get pleaseWriteYourNoteFirst => 'Veuillez d\'abord écrire votre note.';

  @override
  String get noCollectionSelected => 'Aucune collection sélectionnée';

  @override
  String get saveNote => 'Enregistrer la note';

  @override
  String get nextSelectCollections => 'Suivant : Sélectionnez les collections';

  @override
  String get addToPinned => 'Ajouter aux épinglés';

  @override
  String get pinnedSavedSuccessfully => 'Épinglé enregistré avec succès !';

  @override
  String get savePinned => 'Enregistrer l\'épinglé';

  @override
  String get closeAudioController => 'Fermer le contrôleur audio';

  @override
  String get previous => 'Précédent';

  @override
  String get rewind => 'Rembobiner';

  @override
  String get fastForward => 'Avancer rapidement';

  @override
  String get playNextAyah => 'Lire le verset suivant';

  @override
  String get repeat => 'Répéter';

  @override
  String get playAsPlaylist => 'Lire comme playlist';

  @override
  String style(String style) {
    return 'Style : $style';
  }

  @override
  String get stopAndClose => 'Arrêter et fermer';

  @override
  String get play => 'Lire';

  @override
  String get pause => 'Pause';

  @override
  String get selectReciter => 'Sélectionnez le récitateur';

  @override
  String source(String source) {
    return 'Source : $source';
  }

  @override
  String get newText => 'Nouveau';

  @override
  String get more => 'Plus : ';

  @override
  String get cacheNotFound => 'Cache non trouvé';

  @override
  String get cacheSize => 'Taille du cache';

  @override
  String error(String error) {
    return 'Erreur : $error';
  }

  @override
  String get clean => 'Nettoyer';

  @override
  String get lastModified => 'Dernière modification';

  @override
  String get oneYearAgo => 'Il y a 1 an';

  @override
  String monthsAgo(String number) {
    return 'Il y a $number mois';
  }

  @override
  String weeksAgo(String number) {
    return 'Il y a $number semaines';
  }

  @override
  String daysAgo(String number) {
    return 'Il y a $number jours';
  }

  @override
  String hoursAgo(int hour) {
    return 'Il y a $hour heures';
  }

  @override
  String get aboutAlQuran => 'À propos d\'Al Coran';

  @override
  String get appFullName => 'Al Coran (Tafsir, Prière, Qibla, Audio)';

  @override
  String get appDescription =>
      'Une application islamique complète pour Android, iOS, MacOS, Web, Linux et Windows, offrant la lecture du Coran avec tafsir et plusieurs traductions (y compris mot par mot), les horaires de prière mondiaux avec notifications, une boussole Qibla, et une récitation audio mot par mot synchronisée.';

  @override
  String get dataSourcesNote =>
      'Note : Les textes du Coran, tafsir, traductions et ressources audio proviennent de Quran.com, Everyayah.com et d\'autres sources ouvertes vérifiées.';

  @override
  String get adFreePromise =>
      'Cette app a été créée pour chercher le plaisir d\'Allah. Elle est et restera toujours sans publicité.';

  @override
  String get coreFeatures => 'Fonctionnalités principales';

  @override
  String get coreFeaturesDescription =>
      'Découvrez les fonctionnalités clés qui font d\'Al Coran v3 un outil indispensable pour vos pratiques islamiques quotidiennes :';

  @override
  String get prayerTimesTitle => 'Horaires de prière et alertes';

  @override
  String get prayerTimesDescription =>
      'Horaires de prière précis pour n\'importe quel emplacement mondial en utilisant diverses méthodes de calcul. Définissez des rappels avec notifications d\'Adhan.';

  @override
  String get qiblaDirectionTitle => 'Direction de la Qibla';

  @override
  String get qiblaDirectionDescription =>
      'Trouvez facilement la direction de la Qibla avec une vue claire et précise de la boussole.';

  @override
  String get translationTafsirTitle => 'Traduction et tafsir du Coran';

  @override
  String get translationTafsirDescription =>
      'Accédez à plus de 120 livres de traduction (y compris mot par mot) en 69 langues, et plus de 30 livres de tafsir.';

  @override
  String get wordByWordAudioTitle => 'Audio et surlignage mot par mot';

  @override
  String get wordByWordAudioDescription =>
      'Suivez avec une récitation audio mot par mot synchronisée et un surlignage pour une expérience d\'apprentissage immersive.';

  @override
  String get ayahAudioRecitationTitle => 'Récitation audio des versets';

  @override
  String get ayahAudioRecitationDescription =>
      'Écoutez des récitations complètes de versets par plus de 40 récitateurs renommés.';

  @override
  String get notesCloudBackupTitle => 'Notes avec sauvegarde cloud';

  @override
  String get notesCloudBackupDescription =>
      'Enregistrez des notes et réflexions personnelles, sécurisées avec sauvegarde cloud (fonction en développement/bientôt disponible).';

  @override
  String get crossPlatformSupportTitle => 'Support multiplateforme';

  @override
  String get crossPlatformSupportDescription =>
      'Supporté sur Android, Web, Linux et Windows.';

  @override
  String get backgroundAudioPlaybackTitle => 'Lecture audio en arrière-plan';

  @override
  String get backgroundAudioPlaybackDescription =>
      'Continuez à écouter la récitation du Coran même quand l\'app est en arrière-plan.';

  @override
  String get audioDataCachingTitle => 'Mise en cache audio et données';

  @override
  String get audioDataCachingDescription =>
      'Amélioration de la lecture et des capacités hors ligne avec une mise en cache robuste des données audio et du Coran.';

  @override
  String get minimalisticInterfaceTitle => 'Interface minimaliste et propre';

  @override
  String get minimalisticInterfaceDescription =>
      'Interface facile à naviguer avec un focus sur l\'expérience utilisateur et la lisibilité.';

  @override
  String get optimizedPerformanceTitle => 'Performance et taille optimisées';

  @override
  String get optimizedPerformanceDescription =>
      'Une application riche en fonctionnalités conçue pour être légère et performante.';

  @override
  String get languageSupport => 'Support linguistique';

  @override
  String get languageSupportDescription =>
      'Cette application est conçue pour être accessible à un public mondial avec support pour les langues suivantes (et d\'autres sont ajoutées en continu) :';

  @override
  String get technologyAndResources => 'Technologie et ressources';

  @override
  String get technologyAndResourcesDescription =>
      'Cette app est construite avec des technologies de pointe et des ressources fiables :';

  @override
  String get flutterFrameworkTitle => 'Framework Flutter';

  @override
  String get flutterFrameworkDescription =>
      'Construite avec Flutter pour une expérience belle, compilée nativement, multiplateforme à partir d\'une base de code unique.';

  @override
  String get advancedAudioEngineTitle => 'Moteur audio avancé';

  @override
  String get advancedAudioEngineDescription =>
      'Alimenté par les packages Flutter `just_audio` et `just_audio_background` pour une lecture et un contrôle audio robustes.';

  @override
  String get reliableQuranDataTitle => 'Données du Coran fiables';

  @override
  String get reliableQuranDataDescription =>
      'Les textes, traductions, tafsirs et audio du Coran proviennent d\'APIs ouvertes vérifiées et de bases de données comme Quran.com & Everyayah.com.';

  @override
  String get prayerTimeEngineTitle => 'Moteur d\'horaires de prière';

  @override
  String get prayerTimeEngineDescription =>
      'Utilise des méthodes de calcul établies pour des horaires de prière précis. Notifications gérées par `flutter_local_notifications` et tâches en arrière-plan.';

  @override
  String get crossPlatformSupport => 'Support multiplateforme';

  @override
  String get crossPlatformSupportDescription2 =>
      'Profitez d\'un accès fluide sur diverses plateformes :';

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
  String get ourLifetimePromise => 'Notre engagement perpétuel';

  @override
  String get lifetimePromiseDescription =>
      'Je promets personnellement, In Cha Allah, de maintenir et d\'améliorer continuellement cette application tout au long de ma vie, afin qu\'elle demeure une ressource bénéfique pour la communauté.';

  @override
  String get fajr => 'Fajr';

  @override
  String get sunrise => 'Lever du soleil';

  @override
  String get noon => 'Midi';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get asr => 'Asr';

  @override
  String get sunset => 'Coucher du soleil';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String get midnight => 'Minuit';

  @override
  String get alarm => 'Alarme';

  @override
  String get notification => 'Notification';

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
  String get sajdaAyah => 'Verset de Sajda';

  @override
  String get required => 'Requis';

  @override
  String get optional => 'Optionnel';

  @override
  String get notificationScheduleWarning =>
      'Note : Les notifications ou rappels programmés peuvent être manqués en raison des restrictions de processus en arrière-plan de votre OS téléphone. Par exemple : Origin OS de Vivo, One UI de Samsung, ColorOS d\'Oppo etc. tuent parfois les notifications ou rappels programmés. Vérifiez les paramètres de votre OS pour que l\'app ne soit pas restreinte des processus en arrière-plan.';

  @override
  String get scrollWithRecitation => 'Défiler avec la récitation';

  @override
  String get quickAccess => 'Accès rapide';

  @override
  String get initiallyScrollAyah => 'Défiler initialement au verset';

  @override
  String get tajweedGuide => 'Guide Tajweed';

  @override
  String get scrollWithRecitationDesc =>
      'Quand activé, le verset du Coran défilera automatiquement en sync avec la récitation audio.';

  @override
  String get configuration => 'Configuration';

  @override
  String get restoreFromBackup => 'Restaurer depuis la sauvegarde';

  @override
  String get history => 'Historique';

  @override
  String get search => 'Rechercher';

  @override
  String get useAudioStream => 'Utiliser le flux audio';

  @override
  String get useAudioStreamDesc =>
      'Diffuser l\'audio directement depuis internet au lieu de télécharger.';

  @override
  String get notUseAudioStreamDesc =>
      'Télécharger l\'audio pour une utilisation hors ligne et réduire la consommation de données.';

  @override
  String get audioSettings => 'Paramètres audio';

  @override
  String get playbackSpeed => 'Vitesse de lecture';

  @override
  String get playbackSpeedDesc =>
      'Ajustez la vitesse de la récitation du Coran.';

  @override
  String get waitForCurrentDownloadToFinish =>
      'Veuillez attendre la fin du téléchargement en cours.';

  @override
  String get areYouSure => 'Êtes-vous sûr ?';

  @override
  String get checkYourInternetConnection =>
      'Vérifiez votre connexion internet.';

  @override
  String audioDownloadAlert(int requiredDownload, int totalVersesCount) {
    return 'Besoin de télécharger $requiredDownload sur $totalVersesCount versets.';
  }

  @override
  String get download => 'Télécharger';

  @override
  String get audioDownload => 'Téléchargement audio';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get optimizingQuranScript => 'Optimisation de l\'écriture du Coran';

  @override
  String get supportOnGithub => 'Soutenir sur GitHub';

  @override
  String get forbiddenSalatTimes => 'Heures de prière interdites';

  @override
  String get prayerTimes => 'Horaires des prières';

  @override
  String get hanafi => 'Hanafi';

  @override
  String get shafie => 'Shafi\'i';

  @override
  String get suhurEnd => 'Fin du Suhur';

  @override
  String get iftarStart => 'Début de l\'Iftar';

  @override
  String get tahajjudStart => 'Début du Tahajjud';

  @override
  String get tahajjud => 'Tahajjud';

  @override
  String get dhuha => 'Dhuha';

  @override
  String get indopakFont => 'Police Indopak';

  @override
  String get uthmaniFont => 'Police Uthmani';

  @override
  String get close => 'Fermer';

  @override
  String get goToSettings => 'Aller aux paramètres';

  @override
  String get scriptSettingsUpdated => 'Paramètres du script mis à jour';

  @override
  String get scriptSettingsUpdatedDescription =>
      'Nous avons simplifié nos options de script et ajouté plus de polices.';

  @override
  String get enterPageNumber => 'Entrez un numéro de page entre 1 et 604';

  @override
  String get deleteMushafData => 'Supprimer les données du Mushaf';

  @override
  String get deleteMushafDataDescription =>
      'Êtes-vous sûr de vouloir supprimer toutes les données du Mushaf ?';

  @override
  String get invalidPage => 'Page invalide (1-604)';

  @override
  String get goToPage => 'Aller à la page';

  @override
  String get resources => 'Ressources';

  @override
  String get mushaf => 'Mushaf';

  @override
  String get circleJojomInQuranScript =>
      'Cercle Jojom/Sukun dans l\'écriture du Coran';

  @override
  String get copy => 'Copier';

  @override
  String get share => 'Partager';

  @override
  String get warningMessageOnIndopakTajweedEnable =>
      'Nous avons trouvé des problèmes de rendu sur la couleur du tajweed Indopak sur certaines polices. Vous pourriez donc voir des incohérences sur le rendu des couleurs du script. Êtes-vous sûr de vouloir appliquer le tajweed sur l\'Indopak ?';

  @override
  String get apply => 'Appliquer';

  @override
  String get warning => 'Avertissement';

  @override
  String get hijri => 'Hégirien';

  @override
  String get gregorian => 'Grégorien';

  @override
  String get prayerTimesCalender => 'Calendrier des heures de prière';

  @override
  String get allowLocation => 'Autoriser l\'emplacement';

  @override
  String get allowLocationDescription =>
      'Met à jour automatiquement les heures de prière.';

  @override
  String get manualLocation => 'Emplacement manuel';

  @override
  String get manualLocationDescription =>
      'Sélectionnez manuellement le pays et la ville. Vous devez mettre à jour l\'emplacement si vous changez de ville.';

  @override
  String get selectLocation => 'Sélectionner l\'emplacement';

  @override
  String get selectCountry => 'Sélectionner le pays';

  @override
  String get selectCity => 'Sélectionner la ville';

  @override
  String get sunRising => 'Lever du soleil';

  @override
  String get sunSetting => 'Coucher du soleil';

  @override
  String get sunTopOfTheHead => 'Soleil au zénith';

  @override
  String get salatTime => 'Heure de la prière';

  @override
  String get forbiddenSalatTime => 'Heure de prière interdite';

  @override
  String get translationDatabase => 'Base de données de traduction';

  @override
  String get translationDatabaseSubtitle =>
      'Téléchargement du texte de traduction sélectionné';

  @override
  String get tafsirCommentary => 'Commentaire de Tafsir';

  @override
  String get tafsirCommentarySubtitle => 'Préparation des ressources de tafsir';

  @override
  String get wordByWordAnalysis => 'Analyse mot à mot';

  @override
  String get wordByWordAnalysisSubtitle =>
      'Configuration de la ventilation du vocabulaire';

  @override
  String get audioRecitationSegments => 'Segments de récitation audio';

  @override
  String get audioRecitationSegmentsSubtitle =>
      'Configuration des segments temporels des versets';

  @override
  String get locationQiblaMetadata => 'Métadonnées de localisation et Qibla';

  @override
  String get locationQiblaMetadataSubtitle =>
      'Téléchargement des données de localisation des villes mondial';

  @override
  String get preparingResources => 'Préparation des ressources...';

  @override
  String get setupCompletedOpeningQuran =>
      'Configuration terminée ! Ouverture du Coran...';

  @override
  String get unexpectedErrorSetup =>
      'Une erreur inattendue est survenue lors de la configuration.';

  @override
  String get heading => 'Cap';

  @override
  String get alignedWithKaaba => 'Aligné avec la Kaaba';

  @override
  String turnRight(Object degrees) {
    return 'Tournez de $degrees° à droite';
  }

  @override
  String turnLeft(Object degrees) {
    return 'Tournez de $degrees° à gauche';
  }

  @override
  String get streamingAndNetwork => 'Streaming et réseau';

  @override
  String get next => 'Suivant';

  @override
  String get now => 'Maintenant';

  @override
  String get current => 'Actuel';

  @override
  String get active => 'Actif';

  @override
  String get activeNow => 'Actif maintenant';

  @override
  String get hours => 'Heures';

  @override
  String get minutes => 'Minutes';

  @override
  String get seconds => 'Secondes';

  @override
  String get fastingAndVoluntaryTimes =>
      'Horaires de jeûne et prières surérogatoires';

  @override
  String get imsak => 'Imsak';

  @override
  String get ishraqAndDuha => 'Ichraq & Douha';

  @override
  String get lastThirdOfNight => 'Dernier tiers de la nuit';

  @override
  String get awqatAlNahy => 'Temps d\'interdiction de prière (Awqat al-Nahy)';

  @override
  String get forbiddenSunriseDescription =>
      'Du lever du soleil jusqu\'à ce qu\'il s\'élève de la hauteur d\'une lance (~15 min)';

  @override
  String get forbiddenNoonDescription =>
      'Lorsque le soleil est au zénith jusqu\'au début de Dhuhr (~8 min)';

  @override
  String get forbiddenSunsetDescription =>
      'Quand le soleil jaunit jusqu\'au coucher complet (~15 min)';

  @override
  String get forbiddenTimesHadith =>
      'D\'après Sahih Muslim (832), \'Uqbah ibn \'Amir a dit :\n\n« Il y a trois moments où le Messager d\'Allah (paix et bénédictions sur lui) nous interdisait de prier ou d\'enterrer nos morts :\n1. Lorsque le soleil commence à se lever jusqu\'à ce qu\'il s\'élève.\n2. Au zénith jusqu\'à ce qu\'il décline.\n3. Lorsque le soleil commence à se coucher jusqu\'à ce qu\'il se couche complètement. »';

  @override
  String get readMoreOnIslamQA => 'Lire la fatwa complète sur IslamQA';

  @override
  String get asrJurisprudence => 'Jurisprudence d\'Asr (Madhhab)';

  @override
  String get shafieDescription => 'Standard (Chafi\'i, Maliki, Hanbali)';

  @override
  String get hanafiDescription => 'École Hanafite';

  @override
  String get shafieShadow => 'Standard (Ombre 1x)';

  @override
  String get hanafiShadow => 'Hanafi (Ombre 2x)';

  @override
  String get calculationAndJurisprudence => 'Calcul et Jurisprudence';

  @override
  String get notificationsAndAudio => 'Notifications et Audio';

  @override
  String get enablePrayerReminders => 'Activer les rappels de prière';

  @override
  String get enablePrayerRemindersDescription =>
      'Recevez des alertes pour toutes les prières à venir.';

  @override
  String get adjustReminderTimingDescription =>
      'Ajuster l\'heure du rappel (+/- minutes par rapport à l\'heure réelle).';

  @override
  String get exactTime => 'Heure exacte';

  @override
  String actualTime(String time) {
    return 'Heure réelle : $time';
  }

  @override
  String get jumpToToday => 'Aller à aujourd\'hui';

  @override
  String get dateAndHijri => 'Date / Hégirien';

  @override
  String get selectedLocation => 'Emplacement sélectionné';

  @override
  String nextPrayerLabel(String prayerName) {
    return 'Suivant : $prayerName';
  }

  @override
  String currentPrayerLabel(String prayerName) {
    return 'En ce moment : $prayerName';
  }

  @override
  String startsAt(String prayerName, String time) {
    return '$prayerName commence à $time';
  }

  @override
  String get continueReading => 'Continuer la lecture';

  @override
  String get lastRead => 'Dernière lecture';

  @override
  String get resume => 'Reprendre';

  @override
  String get startReading => 'Commencer la lecture';

  @override
  String get verses => 'Versets';

  @override
  String get ayah => 'Verset';

  @override
  String get edit => 'Modifier';

  @override
  String get searchAll => 'Tout';

  @override
  String get searchArabic => 'Arabe';

  @override
  String get searchQuranHint =>
      'Rechercher Coran, Sourate, 2:255, Traduction...';

  @override
  String get searchFiltersAndOptions => 'Filtres et options de recherche';

  @override
  String get exactPhrase => 'Phrase exacte';

  @override
  String surahsFound(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString sourates trouvées',
      one: '1 sourate trouvée',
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
      other: '$countString versets trouvés',
      one: '1 verset trouvé',
    );
    return '$_temp0';
  }

  @override
  String noMatchingSurahs(String query) {
    return 'Aucune sourate ne correspond à \"$query\"';
  }

  @override
  String get noResultsFound => 'Aucun résultat trouvé';

  @override
  String get trySearchingFor =>
      'Essayez de rechercher un nom de sourate, un numéro de verset (ex. 2:255) ou des sujets';

  @override
  String allSurahsCount(int count) {
    return 'Toutes les sourates ($count)';
  }

  @override
  String activeShortcutsCount(int count) {
    return 'Raccourcis actifs ($count)';
  }

  @override
  String get noActiveShortcuts => 'Aucun raccourci actif trouvé';

  @override
  String get customize => 'Personnaliser';

  @override
  String get bismillahPreview => 'Aperçu de la Bismillah';

  @override
  String get tajweedRules => 'Règles du Tajwid';

  @override
  String get makki => 'Mecquoise';

  @override
  String get madani => 'Médinoise';

  @override
  String get exactPhraseMatch => 'Correspondance exacte de l\'expression';

  @override
  String get matchExactWordsDesc =>
      'Faire correspondre les mots exacts dans l\'ordre continu';

  @override
  String get filterBySurah => 'Filtrer par sourate';

  @override
  String get all114SurahsEntireQuran =>
      'Toutes les 114 sourates (Coran entier)';

  @override
  String get revelationType => 'Lieu de révélation';

  @override
  String get searchInTranslations => 'Rechercher dans les traductions';

  @override
  String get searchInTafsirs => 'Rechercher dans les exégèses (tafsirs)';

  @override
  String activeCount(int selected, int total) {
    return '$selected/$total actif(s)';
  }

  @override
  String get recentSearches => 'Recherches récentes';

  @override
  String get clearAll => 'Tout effacer';

  @override
  String get searchGuideTitle => 'Rechercher dans le Saint Coran';

  @override
  String get searchGuideDescription =>
      'Recherchez par nom de sourate, référence de verset (ex. 2:255) ou mots dans les traductions et tafsirs.';

  @override
  String get madani15Line => '15 Lignes Madani';

  @override
  String get totalPagesCount => '604 Pages';

  @override
  String get wordAudio => 'Audio mot à mot';

  @override
  String get offlineReady => 'Prêt hors ligne';

  @override
  String get vectorFonts => 'Polices vectorielles';

  @override
  String get madaniMushafLayout => 'Disposition du Mushaf Madani';

  @override
  String get kfgqpcDescription =>
      'Complexe du Roi Fahd pour l\'impression du Coran (V4)';

  @override
  String get downloadingMushafPackage => 'Téléchargement du pack Mushaf...';

  @override
  String get extractingAndInstallingData =>
      'Extraction et installation des données...';

  @override
  String get settingUpOfflinePages => 'Configuration des pages hors ligne...';

  @override
  String get fetchingLayoutArchive =>
      'Récupération de l\'archive de disposition...';

  @override
  String get keepAppOpenDuringDownload =>
      'Veuillez garder l\'application ouverte jusqu\'à la fin du téléchargement.';

  @override
  String get downloadFailed => 'Échec du téléchargement';

  @override
  String get retryDownload => 'Réessayer le téléchargement';

  @override
  String get packageSize => 'Taille du pack';

  @override
  String get loadingMushafPage => 'Chargement de la page du Mushaf...';

  @override
  String get quickPageJump => 'Accès rapide à la page';

  @override
  String get searchSurahHint => 'Rechercher une sourate par nom ou numéro...';

  @override
  String get fullscreen => 'Plein écran';

  @override
  String get back => 'Retour';

  @override
  String get script => 'Écriture';

  @override
  String get muted => 'Muet';

  @override
  String get alerts => 'Alertes';

  @override
  String get off => 'Désactivé';

  @override
  String get on => 'Activé';

  @override
  String get homeAndLockWidgets => 'Widgets Écran d\'accueil et Verrouillage';

  @override
  String get glanceableWidgets => 'Widgets Aperçu Rapide';

  @override
  String get glanceableWidgetsDesc =>
      'Affichez les versets quotidiens et les heures de prière sur votre écran d\'accueil et de verrouillage.';

  @override
  String get ayahWidgetDisplayMode => 'Mode d\'affichage du Widget Verset';

  @override
  String get dailyInspiringAyah => 'Verset Inspirant Quotidien (Sélectionné)';

  @override
  String get dailyInspiringAyahDesc =>
      'Change chaque jour à minuit avec plus de 365 versets profonds sélectionnés.';

  @override
  String get lastReadAyah => 'Dernier Verset Lu';

  @override
  String get lastReadAyahDesc =>
      'Se synchronise avec votre dernière position de lecture pour reprendre en un clic.';

  @override
  String get pinnedCustomVerse => 'Verset Personnalisé Épinglé';

  @override
  String get randomDailyAyah => 'Verset Quotidien Aléatoire';

  @override
  String get randomDailyAyahDesc =>
      'Choisit un verset aléatoire chaque jour pour une nouvelle réflexion.';

  @override
  String get updateAllWidgetsNow => 'Mettre à jour tous les widgets';

  @override
  String get widgetsUpdatedSuccessfully => 'Widgets mis à jour avec succès !';

  @override
  String get ayahPinnedToWidgets =>
      'Verset épinglé sur les widgets d\'accueil et de verrouillage !';

  @override
  String get pinToWidgets => 'Épingler aux widgets';

  @override
  String get selectPinnedAyah => 'Sélectionner le verset à épingler';

  @override
  String get saveAndApplyToWidget => 'Enregistrer et appliquer au widget';

  @override
  String get howToAddWidgets => 'Comment ajouter des widgets';

  @override
  String get customizeWidgetAyahAndPrayers =>
      'Personnaliser les versets et prières du widget';

  @override
  String get customizeWidgetAyahAndPrayersDesc =>
      'Choisissez entre des versets quotidiens sélectionnés, le dernier lu ou un verset épinglé';

  @override
  String get accountAndSync => 'Compte et Synchronisation Cloud';

  @override
  String get signIn => 'Se connecter';

  @override
  String get signUp => 'Créer un compte';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get deleteAccount => 'Supprimer le compte et les données';

  @override
  String get deleteAccountTitle => 'Supprimer le compte ?';

  @override
  String get deleteAccountWarning =>
      'Cela supprimera définitivement votre compte et toutes vos notes, favoris et historiques de lecture synchronisés dans le cloud. Cette action est irréversible.';

  @override
  String get deleteAccountConfirm => 'Oui, tout supprimer';

  @override
  String get syncNow => 'Synchroniser maintenant';

  @override
  String get syncing => 'Synchronisation...';

  @override
  String get syncSuccess => 'Données synchronisées avec succès !';

  @override
  String get syncFailed =>
      'Échec de la synchronisation. Veuillez vérifier votre connexion Internet.';

  @override
  String get googleSignIn => 'Continuer avec Google';

  @override
  String get email => 'Adresse e-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get fullName => 'Nom complet';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get sendResetLink => 'Envoyer le lien de réinitialisation';

  @override
  String get resetPasswordEmailSent =>
      'Lien de réinitialisation envoyé à votre e-mail !';

  @override
  String get continueAsGuest => 'Continuer en tant qu\'invité';

  @override
  String get alreadyHaveAccount => 'Vous avez déjà un compte ? Se connecter';

  @override
  String get dontHaveAccount => 'Vous n\'avez pas de compte ? S\'inscrire';

  @override
  String get privacyPolicyNotice =>
      'En continuant, vous acceptez nos Conditions d\'utilisation et notre Politique de confidentialité.';

  @override
  String get guestUser => 'Utilisateur invité';

  @override
  String get syncedCloudBackup => 'Synchronisation Cloud';

  @override
  String get syncedCloudBackupDesc =>
      'Gardez vos notes, favoris et historique de lecture synchronisés sur tous vos appareils.';

  @override
  String get alHadith => 'Al Hadith';

  @override
  String get hadithCompanion => 'Compagnon';

  @override
  String get hadithCompanionDesc =>
      'Sahih al-Bukhari, Muslim et collections de hadiths authentiques.';

  @override
  String get open => 'Ouvrir';

  @override
  String get install => 'Installer';

  @override
  String get companionApps => 'Applications Compagnes';

  @override
  String get hadithCollectionsBrief => 'Bukhari, Muslim et plus';

  @override
  String get explore => 'Explorer';

  @override
  String get ourIslamicCompanionApps => 'Nos Applications Islamiques Compagnes';

  @override
  String get ourIslamicCompanionAppsDesc =>
      'Développé uniquement pour l\'amour d\'Allah (Sadaqah Jariyah) avec une expérience 100% gratuite et sans publicité pour la Oummah musulmane.';

  @override
  String get reminderRingtone => 'Son de rappel';

  @override
  String get chooseRingtone => 'Choisir la sonnerie';

  @override
  String get chooseRingtoneDescription =>
      'Choisissez parmi les sons du système ou l\'audio de l\'appareil';

  @override
  String get defaultSound =>
      'Par défaut de l\'application (notification_sound.wav)';

  @override
  String get systemNotification => 'Notification par défaut du système';

  @override
  String get systemAlarm => 'Alarme par défaut du système';

  @override
  String get systemRingtone => 'Sonnerie de téléphone du système';

  @override
  String get previewSound => 'Écouter le son';

  @override
  String get stopPreview => 'Arrêter l\'écoute';

  @override
  String get testNotification => 'Envoyer une notification de test';

  @override
  String get testNotificationSent =>
      'Notification de test envoyée ! Vérifiez vos notifications.';

  @override
  String get quickPresets => 'Sélection rapide';

  @override
  String get reminderModeOff => 'Désactivé';

  @override
  String get reminderModeNotification => 'Notification';

  @override
  String get reminderModeAlarm => 'Alarme';

  @override
  String get testAlarm => 'Tester l\'alarme';

  @override
  String get testAlarmSent => 'Test d\'alarme plein écran envoyé';

  @override
  String get stopAlarm => 'Arrêter l\'alarme';

  @override
  String get snooze => 'Répéter';

  @override
  String get snoozed10Min => 'Répété pour 10 minutes';

  @override
  String get fullScreenAlarmPermission => 'Autorisation d\'alarme plein écran';

  @override
  String get fullScreenAlarmPermissionDesc =>
      'Autoriser les alarmes à réveiller l\'écran lorsque le téléphone est verrouillé';

  @override
  String get grantPermission => 'Accorder l\'autorisation';

  @override
  String get adhanSound => 'Adhan authentique';

  @override
  String get batteryOptimizationTitle =>
      'Exemption d\'optimisation de batterie';

  @override
  String get batteryOptimizationDesc =>
      'Autoriser l\'application en arrière-plan pour garantir les alarmes de prière à l\'heure';

  @override
  String get prayerGuidanceSetupTitle =>
      'Guide et configuration des rappels de prière';

  @override
  String get prayerGuidanceSetupDesc =>
      'Configurer les alarmes de réveil, le son de l\'Adhan et les autorisations';

  @override
  String get neverMissAPrayer => 'Ne manquez jamais une prière';

  @override
  String get prayerGuidanceHeaderDesc =>
      'Choisissez entre des alarmes plein écran avec l\'Adhan ou des notifications discrètes';

  @override
  String get howRemindersWork => 'Fonctionnement des rappels';

  @override
  String get fullScreenAlarmModeTitle => 'Alarme plein écran';

  @override
  String get fullScreenAlarmModeDesc =>
      'Réveille l\'écran sur le verrouillage avec l\'Adhan, calligraphie et Arrêt/Répéter. Idéal pour Fajr.';

  @override
  String get gentleNotificationModeTitle => 'Notification discrète';

  @override
  String get gentleNotificationModeDesc =>
      'Bannière standard avec son. Discrète et idéale pendant le travail.';

  @override
  String get presetBalanced => 'Équilibré';

  @override
  String get presetBalancedSubtitle => 'Fajr Alarme ⏰ + Autres Notification 🔔';

  @override
  String get presetAllAlarms => 'Toutes les alarmes';

  @override
  String get presetAllAlarmsSubtitle =>
      'Alarme plein écran pour toutes les prières';

  @override
  String get presetAllNotifications => 'Toutes les notifications';

  @override
  String get presetAllNotificationsSubtitle =>
      'Notifications discrètes uniquement';

  @override
  String get saveAndReturn => 'Enregistrer et revenir';

  @override
  String get saveAndGetStarted => 'Enregistrer et commencer';

  @override
  String get granted => 'Accordé';

  @override
  String get requiredPermissions => 'Autorisations requises';

  @override
  String get skip => 'Passer';

  @override
  String get skipForNow => 'Passer pour l\'instant';

  @override
  String get exactAlarmPermission => 'Alarmes exactes';

  @override
  String get exactAlarmPermissionDesc =>
      'Déclenche les notifications précisément aux heures de prière';

  @override
  String get appDefaultTone => 'Son par défaut de l\'application';

  @override
  String get systemAlarmTone => 'Sonnerie d\'alarme système';

  @override
  String get customCoordinatesOrAddress =>
      'Coordonnées personnalisées / Adresse';

  @override
  String get customCoordinatesOrAddressDesc =>
      'Rechercher une adresse ou saisir la latitude et la longitude';

  @override
  String get addressOrTownHint => 'Adresse ou nom de ville';

  @override
  String get latitudeRangeLabel => 'Lat (-90..90)';

  @override
  String get longitudeRangeLabel => 'Lon (-180..180)';

  @override
  String get optionalCityLabelHint => 'Ville / libellé facultatif';

  @override
  String get invalidLatitudeError =>
      'La latitude doit être comprise entre -90 et 90';

  @override
  String get invalidLongitudeError =>
      'La longitude doit être comprise entre -180 et 180';

  @override
  String get lowCompassAccuracyCalibration =>
      'Précision faible — effectuez un mouvement en 8 avec le téléphone pour calibrer';

  @override
  String get distanceLabel => 'Distance';
}
