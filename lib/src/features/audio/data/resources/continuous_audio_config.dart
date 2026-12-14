enum AudioPlaybackMode {
  continuous,
  ayahByAyah;

  static AudioPlaybackMode fromStorage(Object? raw) {
    final value = raw?.toString();
    for (final mode in AudioPlaybackMode.values) {
      if (mode.name == value) return mode;
    }
    return AudioPlaybackMode.continuous;
  }
}

/// Configuration for Cloudflare R2-hosted continuous Surah audio (`.m4a`)
/// and surah-level word/ayah timestamps.
///
/// Override at build time with:
/// `--dart-define=CONTINUOUS_AUDIO_BASE_URL=https://audio.yourdomain.com/recitation`
class ContinuousAudioConfig {
  ContinuousAudioConfig._();

  static const String baseUrl = String.fromEnvironment(
    "CONTINUOUS_AUDIO_BASE_URL",
    defaultValue: "https://pub-c7e31c0be2124376a054e24302b00a4b.r2.dev/recitation",
  );

  /// The initial 6 reciters hosted on Cloudflare R2 for Continuous Mode.
  static const List<String> hostedReciterSlugs = [
    "mishari_rashid_alafasy_murattal",
    "abdur_rahman_as_sudais_murattal",
    "maher_al_muaiqly_murattal",
    "saad_al_ghamdi_murattal",
    "yasser_ad_dussary_murattal",
    "abdul_basit_abdus_samad_murattal",
  ];

  static String normalizedBaseUrl() =>
      baseUrl.replaceAll(RegExp(r'/+$'), '');

  static String reciterAudioBaseUrl(String slug) =>
      "${normalizedBaseUrl()}/audio/aac_48k/$slug";

  static String surahAudioUrl(String slug, int surahNumber) {
    final padded = surahNumber.toString().padLeft(3, "0");
    return "${reciterAudioBaseUrl(slug)}/$padded.m4a";
  }

  static String surahSegmentsUrl(String slug) =>
      "${normalizedBaseUrl()}/timestamps/$slug/surah_segments.json.txt";

  static String surahsMetaUrl(String slug) =>
      "${normalizedBaseUrl()}/timestamps/$slug/surahs_meta.json";
}
