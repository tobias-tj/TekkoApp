import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:tekko/features/api/data/datasources/device_remote_datasource.dart';
import 'package:tekko/features/api/data/models/device_registration_models.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';

/// Administra la identidad física de esta instalación (`installation_id`), el rol
/// del dispositivo (`PARENT`, `CHILD`, `SHARED`) y la sincronización de su token FCM
/// con el backend de Tekko.
class DeviceSessionService {
  DeviceSessionService._();

  static const String _roleKey = 'device_role';
  static const String _prefsKey = 'device_prefs';
  static const String _promptedKey = 'device_role_prompted';
  static const String _installationKey = 'installation_id';
  static const String _registrationIdKey = 'fcm_registration_id';

  static String? _cachedInstallationId;
  static String? _latestRegistrationId;
  static bool _earlyCacheListening = false;
  static bool _listeningTokenRefresh = false;
  static bool _explicitRegisterInFlight = false;

  static String? get cachedInstallationId => _cachedInstallationId;

  static Future<String> getOrCreateInstallationId() async {
    if (_cachedInstallationId != null && _cachedInstallationId!.isNotEmpty) {
      return _cachedInstallationId!;
    }

    final existing = await StorageUtils.getString(_installationKey);
    if (existing != null && existing.isNotEmpty) {
      _cachedInstallationId = existing;
      return existing;
    }

    final generated = _generateUuidV4();
    await StorageUtils.setString(_installationKey, generated);
    _cachedInstallationId = generated;
    return generated;
  }

  static Future<TekkoDeviceRole?> getSavedRole() async {
    final raw = await StorageUtils.getString(_roleKey);
    return TekkoDeviceRole.fromApi(raw);
  }

  static Future<bool> hasPromptedDeviceRole() async {
    final prompted = await StorageUtils.getBool(_promptedKey);
    if (prompted == true) return true;
    final savedRole = await getSavedRole();
    return savedRole != null;
  }

  static Future<void> markDeviceRolePrompted() async {
    await StorageUtils.setBool(_promptedKey, true);
  }

  static Future<DeviceNotificationPreferences> getSavedPreferences() async {
    final raw = await StorageUtils.getString(_prefsKey);
    final role = (await getSavedRole()) ?? TekkoDeviceRole.shared;

    if (raw == null || raw.isEmpty) {
      return DeviceNotificationPreferences.defaultsForRole(role);
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return DeviceNotificationPreferences.fromJson(decoded);
      }
    } catch (_) {}

    return DeviceNotificationPreferences.defaultsForRole(role);
  }

  static Future<void> _savePreferencesLocally(
    DeviceNotificationPreferences prefs,
  ) async {
    await StorageUtils.setString(_roleKey, prefs.deviceRole.apiValue);
    await StorageUtils.setString(_prefsKey, jsonEncode(prefs.toJson()));
    await StorageUtils.setBool(_promptedKey, true);
  }

  static String _currentPlatform() {
    if (kIsWeb) return 'android';
    if (Platform.isIOS) return 'ios';
    return 'android';
  }

  /// Guarda el rol elegido en el selector amigable, solicita permiso de avisos
  /// en contexto y registra/actualiza el token FCM + preferencias en el backend.
  static Future<bool> saveRoleAndRegisterDevice({
    required Dio dio,
    required TekkoDeviceRole role,
    bool requestNotificationPermission = true,
    String? deviceLabel,
  }) async {
    final defaults = DeviceNotificationPreferences.defaultsForRole(role);
    await _savePreferencesLocally(defaults);

    final token = await StorageUtils.getString('token');
    if (token == null || token.isEmpty) {
      return false;
    }

    if (requestNotificationPermission) {
      try {
        await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
      } catch (_) {}
    }

    final synced = await syncTokenWithBackend(
      dio: dio,
      token: token,
      role: role,
      deviceLabel: deviceLabel,
    );

    if (synced) {
      try {
        final installationId = await getOrCreateInstallationId();
        await DeviceRemoteDatasource(dio: dio).updatePreferences(
          token: token,
          installationId: installationId,
          deviceRole: defaults.deviceRole,
          notifyTasks: defaults.notifyTasks,
          notifyActivities: defaults.notifyActivities,
          notifyCompletions: defaults.notifyCompletions,
        );
      } catch (_) {}
    }

    return synced;
  }

  /// Captura eventos iniciales de `onRegistered` desde el arranque de Firebase
  /// para no perder el Firebase Installation ID (FID) emitido al iniciar la app.
  static void ensureEarlyRegistrationCacheListener() {
    if (_earlyCacheListening) return;
    try {
      FirebaseMessaging.instance.onRegistered.listen((registrationId) {
        final trimmed = registrationId.trim();
        if (trimmed.isEmpty) return;
        _latestRegistrationId = trimmed;
        StorageUtils.setString(_registrationIdKey, trimmed);
      });
      _earlyCacheListening = true;
    } catch (_) {}
  }

  /// Obtiene el FID actual usando la API moderna `register()` + `onRegistered`
  /// (suscribiendo el stream antes de registrar para no perder el evento) con
  /// respaldo del último identificador persistido localmente si está offline.
  static Future<String?> _resolveRegistrationId() async {
    ensureEarlyRegistrationCacheListener();

    final completer = Completer<String?>();
    StreamSubscription<String>? sub;
    _explicitRegisterInFlight = true;

    try {
      sub = FirebaseMessaging.instance.onRegistered.listen(
        (registrationId) {
          final trimmed = registrationId.trim();
          if (trimmed.isNotEmpty) {
            _latestRegistrationId = trimmed;
          }
          if (!completer.isCompleted) {
            completer.complete(trimmed.isEmpty ? null : trimmed);
          }
        },
        onError: (_) {
          if (!completer.isCompleted) {
            completer.complete(null);
          }
        },
      );

      await FirebaseMessaging.instance.register();
      final freshId = await completer.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () => null,
      );

      if (freshId != null && freshId.isNotEmpty) {
        _latestRegistrationId = freshId;
        await StorageUtils.setString(_registrationIdKey, freshId);
        return freshId;
      }
    } catch (_) {
      // Respaldo con caché local si el dispositivo está offline o pendiente.
    } finally {
      _explicitRegisterInFlight = false;
      await sub?.cancel();
    }

    if (_latestRegistrationId != null && _latestRegistrationId!.isNotEmpty) {
      return _latestRegistrationId;
    }

    final stored = await StorageUtils.getString(_registrationIdKey);
    if (stored != null && stored.isNotEmpty) {
      _latestRegistrationId = stored;
      return stored;
    }
    return null;
  }

  /// Sincroniza el identificador FCM/FID actual con `POST /api/devices/register`
  /// siempre que exista una sesión válida y un rol de dispositivo configurado.
  static Future<bool> syncTokenWithBackend({
    required Dio dio,
    String? token,
    TekkoDeviceRole? role,
    String? fcmTokenOverride,
    String? deviceLabel,
  }) async {
    try {
      final authToken = token ?? await StorageUtils.getString('token');
      final effectiveRole = role ?? await getSavedRole();
      if (authToken == null || authToken.isEmpty || effectiveRole == null) {
        return false;
      }

      final fcmToken = fcmTokenOverride ?? await _resolveRegistrationId();
      if (fcmToken == null || fcmToken.trim().isEmpty) {
        return false;
      }

      final installationId = await getOrCreateInstallationId();
      await DeviceRemoteDatasource(dio: dio).registerOrRefreshDevice(
        token: authToken,
        installationId: installationId,
        fcmToken: fcmToken.trim(),
        deviceRole: effectiveRole,
        platform: _currentPlatform(),
        deviceLabel: deviceLabel,
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Si ya hay una sesión activa con permiso concedido, refresca el registro al
  /// abrir la app sin mostrar diálogos invasivos de permiso.
  static Future<void> syncSilentlyIfAuthorized(Dio dio) async {
    try {
      final token = await StorageUtils.getString('token');
      final role = await getSavedRole();
      if (token == null || token.isEmpty || role == null) return;

      final settings = await FirebaseMessaging.instance.getNotificationSettings();
      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        await syncTokenWithBackend(dio: dio, token: token, role: role);
      }
    } catch (_) {}
  }

  /// Escucha registros/rotaciones automáticas del FID en `onRegistered`
  /// mientras la app permanece viva.
  static void ensureTokenRefreshListener(Dio dio) {
    if (_listeningTokenRefresh) return;
    _listeningTokenRefresh = true;

    try {
      FirebaseMessaging.instance.onRegistered.listen((newRegistrationId) {
        final trimmed = newRegistrationId.trim();
        if (trimmed.isEmpty) return;
        _latestRegistrationId = trimmed;
        StorageUtils.setString(_registrationIdKey, trimmed);

        if (_explicitRegisterInFlight) return;
        syncTokenWithBackend(dio: dio, fcmTokenOverride: trimmed);
      });
    } catch (_) {
      _listeningTokenRefresh = false;
    }
  }

  /// Actualiza rol y preferencias booleanas tanto en almacenamiento local como
  /// en PostgreSQL (`PUT /api/devices/preferences`).
  static Future<void> updatePreferences({
    required Dio dio,
    required DeviceNotificationPreferences preferences,
    bool ensurePermission = false,
  }) async {
    await _savePreferencesLocally(preferences);

    final token = await StorageUtils.getString('token');
    if (token == null || token.isEmpty) return;

    if (ensurePermission) {
      try {
        await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
      } catch (_) {}
      await syncTokenWithBackend(
        dio: dio,
        token: token,
        role: preferences.deviceRole,
      );
    }

    final installationId = await getOrCreateInstallationId();
    await DeviceRemoteDatasource(dio: dio).updatePreferences(
      token: token,
      installationId: installationId,
      deviceRole: preferences.deviceRole,
      notifyTasks: preferences.notifyTasks,
      notifyActivities: preferences.notifyActivities,
      notifyCompletions: preferences.notifyCompletions,
    );
  }

  /// Desvincula el dispositivo actual al cerrar sesión sin bloquear al usuario si
  /// no hay red disponible en ese momento.
  static Future<void> deactivateOnLogout(Dio dio) async {
    try {
      final token = await StorageUtils.getString('token');
      final installationId = await getOrCreateInstallationId();
      if (token != null && token.isNotEmpty) {
        await DeviceRemoteDatasource(dio: dio).unregisterDevice(
          token: token,
          installationId: installationId,
        );
      }
    } catch (_) {
      // Logout siempre debe completar aunque no haya internet.
    }
  }

  static String _generateUuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    String hex(int byte) => byte.toRadixString(16).padLeft(2, '0');
    final buffer = StringBuffer();
    for (int i = 0; i < 16; i++) {
      buffer.write(hex(bytes[i]));
      if (i == 3 || i == 5 || i == 7 || i == 9) {
        buffer.write('-');
      }
    }
    return buffer.toString();
  }
}
