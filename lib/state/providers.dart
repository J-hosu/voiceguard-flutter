import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/utils/risk_level.dart';
import '../data/models.dart';
import '../data/mock_results.dart';
import '../data/storage.dart';

// ---------- 설정 ----------
class SettingsState {
  final ThemeMode themeMode;
  final bool largeText;
  final double dangerThreshold;
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.largeText = false,
    this.dangerThreshold = kDefaultDangerThreshold,
  });

  SettingsState copyWith({ThemeMode? themeMode, bool? largeText, double? dangerThreshold}) =>
      SettingsState(
        themeMode: themeMode ?? this.themeMode,
        largeText: largeText ?? this.largeText,
        dangerThreshold: dangerThreshold ?? this.dangerThreshold,
      );
}

ThemeMode _modeFrom(Object? v) => switch (v) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

class SettingsNotifier extends Notifier<SettingsState> {
  @override
  SettingsState build() {
    _hydrate();
    return const SettingsState();
  }

  Future<void> _hydrate() async {
    final m = await Storage.loadMap(Storage.settingsKey);
    if (m != null) {
      state = SettingsState(
        themeMode: _modeFrom(m['themeMode']),
        largeText: m['largeText'] ?? false,
        dangerThreshold: (m['dangerThreshold'] as num?)?.toDouble() ?? kDefaultDangerThreshold,
      );
    }
  }

  void _persist() => Storage.save(Storage.settingsKey, {
        'themeMode': state.themeMode.name,
        'largeText': state.largeText,
        'dangerThreshold': state.dangerThreshold,
      });

  void setThemeMode(ThemeMode m) {
    state = state.copyWith(themeMode: m);
    _persist();
  }

  void setLargeText(bool v) {
    state = state.copyWith(largeText: v);
    _persist();
  }

  void setDangerThreshold(double v) {
    state = state.copyWith(dangerThreshold: v);
    _persist();
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, SettingsState>(SettingsNotifier.new);

// ---------- 통화 히스토리 ----------
class CallsNotifier extends Notifier<List<CallResult>> {
  List<CallResult> _saved = [];

  @override
  List<CallResult> build() {
    _hydrate();
    return _recompute();
  }

  List<CallResult> _recompute() {
    final all = [..._saved, ...kMockResults];
    all.sort((a, b) => DateTime.parse(b.createdAt).compareTo(DateTime.parse(a.createdAt)));
    return all;
  }

  Future<void> _hydrate() async {
    final l = await Storage.loadList(Storage.resultsKey);
    if (l != null) {
      _saved = l.map((e) => CallResult.fromJson(e as Map<String, dynamic>)).toList();
      state = _recompute();
    }
  }

  void addResult(CallResult r) {
    _saved = [r, ..._saved];
    Storage.save(Storage.resultsKey, _saved.map((e) => e.toJson()).toList());
    state = _recompute();
  }

  CallResult? getResult(int id) {
    for (final r in state) {
      if (r.id == id) return r;
    }
    return null;
  }

  void clearSaved() {
    _saved = [];
    Storage.save(Storage.resultsKey, []);
    state = _recompute();
  }
}

final callsProvider = NotifierProvider<CallsNotifier, List<CallResult>>(CallsNotifier.new);

// ---------- 온보딩 ----------
class AppNotifier extends Notifier<bool?> {
  @override
  bool? build() {
    _hydrate();
    return null;
  }

  Future<void> _hydrate() async {
    state = await Storage.loadBool(Storage.onboardedKey);
  }

  void complete() {
    Storage.saveBool(Storage.onboardedKey, true);
    state = true;
  }
}

final appProvider = NotifierProvider<AppNotifier, bool?>(AppNotifier.new);

// ---------- 하단 탭 인덱스 ----------
final tabIndexProvider = StateProvider<int>((ref) => 0);
