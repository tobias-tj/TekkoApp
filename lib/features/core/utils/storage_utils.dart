import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageUtils {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const Set<String> _secureKeys = {'token', 'installation_id'};

  static Future<String?> getString(String key) async {
    if (_secureKeys.contains(key)) {
      try {
        final secureValue = await _secureStorage.read(key: key);
        if (secureValue != null && secureValue.isNotEmpty) {
          return secureValue;
        }
      } catch (_) {
        await _secureStorage.delete(key: key);
      }

      // Lectura de transición desde SharedPreferences y limpieza inmediata
      final prefs = await SharedPreferences.getInstance();
      final legacyValue = prefs.getString(key);
      if (legacyValue != null && legacyValue.isNotEmpty) {
        await _secureStorage.write(key: key, value: legacyValue);
        await prefs.remove(key);
        return legacyValue;
      }
      return null;
    }

    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  static Future<int?> getInt(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key);
  }

  static Future<bool?> getBool(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key);
  }

  static Future<void> remove(String key) async {
    if (_secureKeys.contains(key)) {
      try {
        await _secureStorage.delete(key: key);
      } catch (_) {}
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  /// Limpia datos de sesión y cachés al cerrar sesión, pero preserva el
  /// `installation_id` del teléfono/tablet para mantener unívoca la fila del dispositivo.
  static Future<void> clearSession() async {
    try {
      await _secureStorage.delete(key: 'token');
    } catch (_) {}

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('levelCurrent');
    await prefs.remove('device_role');
    await prefs.remove('device_prefs');
    await prefs.remove('device_role_prompted');
    await prefs.remove('experience_cache_snapshot');
    await prefs.remove('experience_cache_timestamp');
    await prefs.remove('experience_cache_owner');
  }

  static Future<void> clearStorage() async {
    try {
      await _secureStorage.delete(key: 'token');
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<void> setInt(String key, int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, value);
  }

  static Future<void> setBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  static Future<void> setString(String key, String value) async {
    if (_secureKeys.contains(key)) {
      await _secureStorage.write(key: key, value: value);
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey(key)) {
        await prefs.remove(key);
      }
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }
}
