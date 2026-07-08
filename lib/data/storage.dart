import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// 로컬 영구 저장 (RN storage.ts 대응).
class Storage {
  static const onboardedKey = 'vg.onboarded';
  static const settingsKey = 'vg.settings';
  static const resultsKey = 'vg.results';

  static Future<Map<String, dynamic>?> loadMap(String key) async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<List<dynamic>?> loadList(String key) async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as List<dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(String key, Object value) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(key, jsonEncode(value));
  }

  static Future<bool> loadBool(String key) async {
    final p = await SharedPreferences.getInstance();
    return p.getBool(key) ?? false;
  }

  static Future<void> saveBool(String key, bool value) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(key, value);
  }
}
