import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:hive_ce/hive.dart";
import "package:permission_handler/permission_handler.dart";

/// Extra quick button displayed alongside Prev / Play-Pause / Next / Stop in
/// the media notification panel.
enum NotificationQuickControlMode {
  seek5s,
  loopToggle,
  speedCycle;

  String get storageKey => name;

  static NotificationQuickControlMode fromStorage(String? raw) {
    return NotificationQuickControlMode.values.firstWhere(
      (mode) => mode.name == raw,
      orElse: () => NotificationQuickControlMode.seek5s,
    );
  }
}

/// Snapshot of Android device OEM & power-saving status for background audio
/// troubleshooting (especially Vivo/iQOO FuntouchOS/OriginOS).
class DevicePowerInfo {
  final String manufacturer;
  final String brand;
  final String model;
  final bool ignoringBatteryOptimizations;

  const DevicePowerInfo({
    required this.manufacturer,
    required this.brand,
    required this.model,
    required this.ignoringBatteryOptimizations,
  });

  bool get isVivoFamily {
    final lowerMfg = manufacturer.toLowerCase();
    final lowerBrand = brand.toLowerCase();
    return lowerMfg.contains("vivo") ||
        lowerMfg.contains("iqoo") ||
        lowerBrand.contains("vivo") ||
        lowerBrand.contains("iqoo");
  }

  bool get isStrictOem {
    final lower = "${manufacturer.toLowerCase()} ${brand.toLowerCase()}";
    return isVivoFamily ||
        lower.contains("xiaomi") ||
        lower.contains("redmi") ||
        lower.contains("poco") ||
        lower.contains("oppo") ||
        lower.contains("realme") ||
        lower.contains("oneplus") ||
        lower.contains("huawei") ||
        lower.contains("honor");
  }

  String get displayBrand {
    if (manufacturer.trim().isNotEmpty) return manufacturer.trim();
    if (brand.trim().isNotEmpty) return brand.trim();
    return "Android";
  }
}

/// Manages OEM background playback troubleshooting, battery exemption,
/// notification permissions, and notification quick-control customization.
class BackgroundAudioHelper {
  static const MethodChannel _channel = MethodChannel(
    "com.ismail_hosen_james.al_quran_v3/ringtone",
  );
  static const String _quickControlHiveKey = "audio_notification_quick_control";

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get _isMobileNotificationsPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static NotificationQuickControlMode getQuickControlMode() {
    try {
      if (Hive.isBoxOpen("user")) {
        final raw = Hive.box("user").get(_quickControlHiveKey) as String?;
        return NotificationQuickControlMode.fromStorage(raw);
      }
    } catch (_) {}
    return NotificationQuickControlMode.seek5s;
  }

  static Future<void> setQuickControlMode(
    NotificationQuickControlMode mode,
  ) async {
    try {
      if (Hive.isBoxOpen("user")) {
        await Hive.box("user").put(_quickControlHiveKey, mode.storageKey);
      }
    } catch (_) {}
  }

  static Future<bool> hasNotificationPermission() async {
    if (!_isMobileNotificationsPlatform) return true;
    try {
      return await Permission.notification.isGranted;
    } catch (_) {
      return true;
    }
  }

  static Future<bool> ensureNotificationPermission() async {
    if (!_isMobileNotificationsPlatform) return true;
    try {
      final status = await Permission.notification.status;
      if (status.isGranted) return true;
      final res = await Permission.notification.request();
      return res.isGranted;
    } catch (_) {
      return true;
    }
  }

  static Future<DevicePowerInfo> getDevicePowerInfo() async {
    if (!isAndroid) {
      return const DevicePowerInfo(
        manufacturer: "",
        brand: "",
        model: "",
        ignoringBatteryOptimizations: true,
      );
    }
    try {
      final res = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        "getDevicePowerInfo",
      );
      if (res != null) {
        return DevicePowerInfo(
          manufacturer: res["manufacturer"] as String? ?? "",
          brand: res["brand"] as String? ?? "",
          model: res["model"] as String? ?? "",
          ignoringBatteryOptimizations:
              res["ignoringBatteryOptimizations"] as bool? ?? true,
        );
      }
    } catch (_) {}
    return const DevicePowerInfo(
      manufacturer: "",
      brand: "",
      model: "",
      ignoringBatteryOptimizations: true,
    );
  }

  static Future<bool> requestIgnoreBatteryOptimizations() async {
    if (!isAndroid) return true;
    try {
      return await _channel.invokeMethod<bool>(
            "requestIgnoreBatteryOptimizations",
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// Opens OEM background/autostart settings (Vivo iManager, MIUI Autostart, etc.)
  /// and falls back to Android App Details settings if unavailable.
  static Future<String> openOemBackgroundSettings() async {
    if (!isAndroid) return "unsupported";
    try {
      return await _channel.invokeMethod<String>(
            "openOemBackgroundSettings",
          ) ??
          "app_details";
    } catch (_) {
      return "failed";
    }
  }
}
