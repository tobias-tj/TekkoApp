import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:tekko/app_routes.dart';
import 'package:tekko/features/api/data/models/device_registration_models.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/features/services/device_session_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class TekkoPushEvent {
  final String? route;
  final String? type;
  final String? eventId;

  const TekkoPushEvent({
    this.route,
    this.type,
    this.eventId,
  });
}

class FirebaseMessageService {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static final StreamController<TekkoPushEvent> _pushEventsController =
      StreamController<TekkoPushEvent>.broadcast();

  static final Set<String> _handledEventIds = <String>{};
  static final List<String> _handledEventOrder = <String>[];
  static const int _maxTrackedEvents = 50;

  static String? _pendingInitialRoute;
  static bool _initialized = false;

  static Stream<TekkoPushEvent> get pushEvents => _pushEventsController.stream;

  /// Lista blanca de destinos permitidos al tocar una notificación push.
  /// Evita inyección de rutas inválidas o externas.
  static const Map<String, String> _allowedRouteMap = {
    'home': '/home',
    '/home': '/home',
    'calendar': '/calendar',
    '/calendar': '/calendar',
    'tasks': '/tasks',
    '/tasks': '/tasks',
    'activity': '/activity',
    '/activity': '/activity',
    'kidBooks': '/kidBooks',
    '/kidBooks': '/kidBooks',
    'adminHome': '/adminHome',
    '/adminHome': '/adminHome',
    'adminTask': '/adminTask',
    '/adminTask': '/adminTask',
    'adminBooks': '/adminBooks',
    '/adminBooks': '/adminBooks',
  };

  static const Set<String> _adultOnlyPaths = {
    '/adminHome',
    '/adminTask',
    '/adminBooks',
  };

  /// Convierte un destino crudo del payload (`route` o `payload`) en una ruta
  /// válida de GoRouter, o `null` si no pertenece a la lista blanca.
  static String? resolveAllowedPushPath(String? rawDestination) {
    if (rawDestination == null) return null;
    final trimmed = rawDestination.trim();
    if (trimmed.isEmpty) return null;
    return _allowedRouteMap[trimmed];
  }

  /// Verifica si el dispositivo tiene permitido abrir la ruta solicitada según
  /// el rol asignado al dispositivo (`CHILD` no abre pantallas de Modo Adulto).
  static String resolveAuthorizedPushDestination({
    required String allowedPath,
    required TekkoDeviceRole? deviceRole,
  }) {
    if (_adultOnlyPaths.contains(allowedPath) &&
        deviceRole == TekkoDeviceRole.child) {
      return '/home';
    }
    return allowedPath;
  }

  /// Deduplica notificaciones repetidas por `eventId`.
  /// Devuelve `true` si es la primera vez que se observa este `eventId`.
  static bool markEventIfNew(String? eventId) {
    final cleanId = eventId?.trim();
    if (cleanId == null || cleanId.isEmpty) return true;
    if (_handledEventIds.contains(cleanId)) return false;

    _handledEventIds.add(cleanId);
    _handledEventOrder.add(cleanId);
    if (_handledEventOrder.length > _maxTrackedEvents) {
      final oldest = _handledEventOrder.removeAt(0);
      _handledEventIds.remove(oldest);
    }
    return true;
  }

  @visibleForTesting
  static void resetDeduplicationForTest() {
    _handledEventIds.clear();
    _handledEventOrder.clear();
    _pendingInitialRoute = null;
  }

  @pragma('vm:entry-point')
  static Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
  ) async {
    await Firebase.initializeApp();
  }

  static Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    DeviceSessionService.ensureEarlyRegistrationCacheListener();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
    );

    // En Android 8+ aseguramos el canal de alta importancia desde el arranque.
    final androidPlugin = _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        'tekko_channel',
        'Tekko Notifications',
        description: 'Canal para notificaciones familiares de Tekko',
        importance: Importance.high,
        playSound: true,
      ),
    );

    await _localNotificationsPlugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (response) {
        _navigateFromRawPayload(response.payload);
      },
    );

    // Si la app se abrió en frío presionando una notificación local previa:
    final launchDetails =
        await _localNotificationsPlugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true) {
      final localPayload = launchDetails?.notificationResponse?.payload;
      final resolvedLocal = resolveAllowedPushPath(localPayload);
      if (resolvedLocal != null) {
        _pendingInitialRoute = resolvedLocal;
      }
    }

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // App abierta en primer plano: mostramos aviso local interactivo + refrescamos datos.
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final rawRoute = _extractRawRoute(message.data);
      final eventId = message.data['eventId']?.toString();
      final type = message.data['type']?.toString();

      if (!markEventIfNew(eventId)) return;

      _pushEventsController.add(
        TekkoPushEvent(route: rawRoute, type: type, eventId: eventId),
      );

      final notification = message.notification;
      if (notification != null) {
        _localNotificationsPlugin.show(
          id: eventId?.hashCode ?? notification.hashCode,
          title: notification.title,
          body: notification.body,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'tekko_channel',
              'Tekko Notifications',
              channelDescription: 'Canal para notificaciones familiares de Tekko',
              importance: Importance.high,
              priority: Priority.high,
              playSound: true,
            ),
            iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
          ),
          payload: rawRoute,
        );
      }
    });

    // App en segundo plano y el usuario toca la notificación del sistema:
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleRemoteMessageOpen(message);
    });

    // App cerrada completamente (cold start) y abierta desde la notificación:
    final initialMessage = await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      final rawRoute = _extractRawRoute(initialMessage.data);
      final resolved = resolveAllowedPushPath(rawRoute);
      if (resolved != null) {
        _pendingInitialRoute = resolved;
      }
      _pushEventsController.add(
        TekkoPushEvent(
          route: rawRoute,
          type: initialMessage.data['type']?.toString(),
          eventId: initialMessage.data['eventId']?.toString(),
        ),
      );
    }
  }

  /// Consume el destino pendiente de arranque en frío (si el usuario abrió
  /// la app tocando una notificación) validando el rol del dispositivo.
  static String? consumePendingRoute({TekkoDeviceRole? deviceRole}) {
    final pending = _pendingInitialRoute;
    _pendingInitialRoute = null;
    if (pending == null) return null;

    final allowedPath = resolveAllowedPushPath(pending);
    if (allowedPath == null) return null;

    return resolveAuthorizedPushDestination(
      allowedPath: allowedPath,
      deviceRole: deviceRole,
    );
  }

  static String? _extractRawRoute(Map<String, dynamic> data) {
    final route = data['route']?.toString();
    if (route != null && route.trim().isNotEmpty) return route;
    return data['payload']?.toString();
  }

  static Future<void> _handleRemoteMessageOpen(RemoteMessage message) async {
    final rawRoute = _extractRawRoute(message.data);
    final eventId = message.data['eventId']?.toString();
    final type = message.data['type']?.toString();

    _pushEventsController.add(
      TekkoPushEvent(route: rawRoute, type: type, eventId: eventId),
    );
    await _navigateFromRawPayload(rawRoute);
  }

  static Future<void> _navigateFromRawPayload(String? rawPayload) async {
    final allowedPath = resolveAllowedPushPath(rawPayload);
    if (allowedPath == null) return;

    final token = await StorageUtils.getString('token');
    if (token == null || token.isEmpty) {
      appRouter.go('/welcome');
      return;
    }

    final role = await DeviceSessionService.getSavedRole();
    final destination = resolveAuthorizedPushDestination(
      allowedPath: allowedPath,
      deviceRole: role,
    );

    appRouter.go(destination);
  }

  static Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    await _localNotificationsPlugin.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'tekko_channel',
          'Tekko Notifications',
          channelDescription: 'Canal para notificaciones familiares de Tekko',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
      ),
      payload: payload,
    );
  }
}
