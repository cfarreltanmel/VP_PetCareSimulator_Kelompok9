import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists module state locally as JSON maps (SRS §3.2, NFR-DAT-01).
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  /// Awaits platform preferences once at startup so repositories can read synchronously.
  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  /// Reads a JSON object synchronously for repository initialization.
  Map<String, dynamic>? readJson(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;

    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  /// Writes a JSON object for a repository key.
  Future<void> writeJson(String key, Map<String, dynamic> data) =>
      _prefs.setString(key, jsonEncode(data));

  /// Deletes a single stored key.
  Future<void> remove(String key) => _prefs.remove(key);

  /// Clears all stored game state.
  Future<void> clear() => _prefs.clear();
}
