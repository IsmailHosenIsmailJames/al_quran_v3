import "package:hive_ce_flutter/hive_flutter.dart";

/// Supported physical Mushaf layouts in the reader.
enum MushafType { uthmani, indopak, hafizi, madinah }

/// Persists and resolves the user's preferred Mushaf layout type.
class MushafTypePreference {
  MushafTypePreference._();

  static const String selectedMushafTypeKey = "selected_mushaf_type";

  /// Returns the preferred [MushafType].
  ///
  /// Uses the explicit `selected_mushaf_type` Hive preference if present,
  /// otherwise falls back to the user's `selected_quran_script_type`.
  static MushafType getPreferredMushafType() {
    if (!Hive.isBoxOpen("user")) return MushafType.uthmani;
    final box = Hive.box("user");
    final explicit = box.get(selectedMushafTypeKey)?.toString();
    if (explicit == MushafType.indopak.name) return MushafType.indopak;
    if (explicit == MushafType.hafizi.name) return MushafType.hafizi;
    if (explicit == MushafType.madinah.name) return MushafType.madinah;
    if (explicit == MushafType.uthmani.name) return MushafType.uthmani;

    final scriptType = box.get("selected_quran_script_type")?.toString();
    if (scriptType == "indopak") return MushafType.indopak;
    return MushafType.uthmani;
  }

  /// Persists the preferred [MushafType] in the `user` Hive box.
  static void setPreferredMushafType(MushafType type) {
    if (!Hive.isBoxOpen("user")) return;
    Hive.box("user").put(selectedMushafTypeKey, type.name);
  }
}
