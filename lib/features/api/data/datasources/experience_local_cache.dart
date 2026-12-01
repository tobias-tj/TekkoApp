import 'dart:convert';

import 'package:tekko/features/api/data/models/experience_dto.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';

class CachedExperienceSnapshot {
  final ExperienceDto experience;
  final DateTime savedAt;
  final String ownerFingerprint;

  const CachedExperienceSnapshot({
    required this.experience,
    required this.savedAt,
    required this.ownerFingerprint,
  });
}

/// Persiste la última instantánea de XP/nivel por cuenta autenticada sin
/// guardar el JWT en texto plano dentro de SharedPreferences.
class ExperienceLocalCache {
  ExperienceLocalCache._();

  static const String _snapshotKey = 'experience_cache_snapshot';
  static const String _timestampKey = 'experience_cache_timestamp';
  static const String _ownerKey = 'experience_cache_owner';

  /// Huella determinística (FNV-1a 32-bit) para distinguir cuentas al cerrar o
  /// cambiar de sesión entre reinicios de la app sin persistir el JWT.
  static String ownerFingerprintForToken(String token) {
    var hash = 0x811c9dc5;
    for (final unit in token.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  static Future<CachedExperienceSnapshot?> readForToken(String token) async {
    final owner = ownerFingerprintForToken(token);
    final storedOwner = await StorageUtils.getString(_ownerKey);
    if (storedOwner == null || storedOwner != owner) {
      return null;
    }

    final rawJson = await StorageUtils.getString(_snapshotKey);
    final savedMillis = await StorageUtils.getInt(_timestampKey);
    if (rawJson == null || rawJson.isEmpty || savedMillis == null) {
      return null;
    }

    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) return null;
      return CachedExperienceSnapshot(
        experience: ExperienceDto.fromJson(decoded),
        savedAt: DateTime.fromMillisecondsSinceEpoch(savedMillis),
        ownerFingerprint: owner,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveForToken({
    required String token,
    required ExperienceDto experience,
    DateTime? savedAt,
  }) async {
    final timestamp = (savedAt ?? DateTime.now()).millisecondsSinceEpoch;
    await StorageUtils.setString(_ownerKey, ownerFingerprintForToken(token));
    await StorageUtils.setString(
      _snapshotKey,
      jsonEncode(experience.toJson()),
    );
    await StorageUtils.setInt(_timestampKey, timestamp);
  }

  static Future<void> clear() async {
    await StorageUtils.remove(_snapshotKey);
    await StorageUtils.remove(_timestampKey);
    await StorageUtils.remove(_ownerKey);
  }
}
