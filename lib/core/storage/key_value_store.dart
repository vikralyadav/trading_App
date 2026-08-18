import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Thin abstraction over the local key/value store.
///
/// Data sources depend on this instead of on `SharedPreferences` directly, so
/// the storage engine can be swapped (Hive, sqflite, secure storage) without
/// touching a single data source or repository.
abstract class KeyValueStore {
  Future<Map<String, dynamic>?> readJson(String key);

  Future<void> writeJson(String key, Map<String, dynamic> value);

  Future<int?> readInt(String key);

  Future<void> writeInt(String key, int value);

  Future<void> remove(String key);
}

class SharedPreferencesStore implements KeyValueStore {
  SharedPreferencesStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    final String? raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      // Corrupt payload: drop it rather than crashing on every launch.
      await _prefs.remove(key);
      return null;
    }
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> value) async {
    await _prefs.setString(key, jsonEncode(value));
  }

  @override
  Future<int?> readInt(String key) async => _prefs.getInt(key);

  @override
  Future<void> writeInt(String key, int value) async =>
      _prefs.setInt(key, value);

  @override
  Future<void> remove(String key) async => _prefs.remove(key);
}

/// Every key the app writes, in one place.
class StorageKeys {
  const StorageKeys._();

  static const String watchlists = 'watchlists.v1';
  static const String portfolio = 'portfolio.v1';
  static const String orders = 'orders.v1';
  static const String marketSnapshot = 'market.snapshot.v1';
  static const String tickRate = 'settings.tick_rate.v1';
}
