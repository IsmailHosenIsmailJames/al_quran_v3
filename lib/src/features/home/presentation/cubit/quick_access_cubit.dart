import "package:al_quran_v3/src/core/di/injection.dart";
import "package:al_quran_v3/src/features/sync/presentation/cubit/sync_cubit.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:freezed_annotation/freezed_annotation.dart";
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:injectable/injectable.dart";

part 'quick_access_cubit.freezed.dart';
part 'quick_access_cubit.g.dart';

@freezed
abstract class QuickAccessModel with _$QuickAccessModel {
  const QuickAccessModel._();

  @JsonSerializable(explicitToJson: true)
  const factory QuickAccessModel({
    required int surahNumber,
    int? scrollIndex,
    required DateTime createdAt,
  }) = _QuickAccessModel;

  factory QuickAccessModel.fromJson(Map<String, dynamic> json) =>
      _$QuickAccessModelFromJson(json);

  factory QuickAccessModel.fromMap(Map<String, dynamic> map) =>
      QuickAccessModel.fromJson(map);

  Map<String, dynamic> toMap() => toJson();
}

@lazySingleton
class QuickAccessCubit extends Cubit<List<QuickAccessModel>> {
  static const String quickAccessHiveKey = "quick_access";
  static const String quickAccessUpdatedAtHiveKey = "quick_access_updated_at";

  QuickAccessCubit() : super(_loadInitialState());

  static List<QuickAccessModel> _defaultShortcuts() {
    final now = DateTime.now();
    return [
      QuickAccessModel(surahNumber: 112, scrollIndex: 1, createdAt: now),
      QuickAccessModel(surahNumber: 113, scrollIndex: 1, createdAt: now),
      QuickAccessModel(surahNumber: 114, scrollIndex: 1, createdAt: now),
      QuickAccessModel(surahNumber: 2, scrollIndex: 255, createdAt: now),
      QuickAccessModel(surahNumber: 36, scrollIndex: 1, createdAt: now),
      QuickAccessModel(surahNumber: 18, scrollIndex: 1, createdAt: now),
      QuickAccessModel(surahNumber: 67, scrollIndex: 1, createdAt: now),
      QuickAccessModel(surahNumber: 55, scrollIndex: 1, createdAt: now),
      QuickAccessModel(surahNumber: 56, scrollIndex: 1, createdAt: now),
      QuickAccessModel(surahNumber: 109, scrollIndex: 1, createdAt: now),
    ];
  }

  static List<QuickAccessModel> _parseRawList(List<dynamic> raw) {
    final items = <QuickAccessModel>[];
    for (final entry in raw) {
      if (entry is Map) {
        items.add(
          QuickAccessModel.fromJson(Map<String, dynamic>.from(entry)),
        );
      }
    }
    return items;
  }

  static List<QuickAccessModel> _loadInitialState() {
    if (!Hive.isBoxOpen("user")) {
      return _defaultShortcuts();
    }
    final raw = Hive.box("user").get(quickAccessHiveKey, defaultValue: null);
    if (raw is List) {
      return _parseRawList(raw);
    }
    return _defaultShortcuts();
  }

  void _persistAndSync(List<QuickAccessModel> items) {
    if (Hive.isBoxOpen("user")) {
      final box = Hive.box("user");
      box.put(quickAccessHiveKey, items.map((e) => e.toJson()).toList());
      box.put(
        quickAccessUpdatedAtHiveKey,
        DateTime.now().millisecondsSinceEpoch,
      );
    }
    try {
      if (getIt.isRegistered<SyncCubit>()) {
        getIt<SyncCubit>().triggerAutoSync();
      }
    } catch (_) {}
  }

  void addQuickAccess(QuickAccessModel quickAccessModel) {
    if (state.any((e) => e.surahNumber == quickAccessModel.surahNumber)) {
      return;
    }
    final nextState = [...state, quickAccessModel];
    emit(nextState);
    _persistAndSync(nextState);
  }

  void removeQuickAccess(QuickAccessModel quickAccessModel) {
    final nextState = [...state]
      ..removeWhere(
        (element) => element.surahNumber == quickAccessModel.surahNumber,
      );
    emit(nextState);
    _persistAndSync(nextState);
  }

  void updateQuickAccess(QuickAccessModel quickAccessModel) {
    final index = state.indexWhere(
      (element) => element.surahNumber == quickAccessModel.surahNumber,
    );
    if (index == -1) return;
    final nextState = [...state]
      ..removeAt(index)
      ..insert(index, quickAccessModel);
    emit(nextState);
    _persistAndSync(nextState);
  }

  void reorderQuickAccess(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= state.length) return;
    final targetIndex = newIndex.clamp(0, state.length - 1);
    if (oldIndex == targetIndex) return;

    final nextState = [...state];
    final item = nextState.removeAt(oldIndex);
    nextState.insert(targetIndex, item);
    emit(nextState);
    _persistAndSync(nextState);
  }

  void reload() {
    if (!Hive.isBoxOpen("user")) return;
    final raw = Hive.box("user").get(quickAccessHiveKey, defaultValue: null);
    if (raw is List) {
      emit(_parseRawList(raw));
    }
  }
}
