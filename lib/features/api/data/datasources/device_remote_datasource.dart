import 'package:dio/dio.dart';
import 'package:tekko/features/api/data/models/device_registration_models.dart';
import 'package:tekko/features/core/constants/api_constants.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';
import 'package:tekko/features/core/errors/app_exception.dart';

class DeviceRemoteDatasource {
  final Dio dio;

  DeviceRemoteDatasource({required this.dio});

  Future<void> registerOrRefreshDevice({
    required String token,
    required String installationId,
    required String fcmToken,
    required TekkoDeviceRole deviceRole,
    required String platform,
    String? deviceLabel,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.registerDeviceEndpoint,
        data: {
          'installationId': installationId,
          'fcmToken': fcmToken,
          'deviceRole': deviceRole.apiValue,
          'platform': platform,
          if (deviceLabel != null && deviceLabel.trim().isNotEmpty)
            'deviceLabel': deviceLabel.trim(),
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final body = response.data;
      if (response.statusCode == 200 &&
          body is Map &&
          body['success'] == true) {
        return;
      }

      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos registrar este dispositivo para avisos.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos registrar este dispositivo para avisos.',
      );
    }
  }

  Future<void> updatePreferences({
    required String token,
    required String installationId,
    TekkoDeviceRole? deviceRole,
    bool? notifyTasks,
    bool? notifyActivities,
    bool? notifyCompletions,
  }) async {
    try {
      final response = await dio.put(
        ApiConstants.updateDevicePreferencesEndpoint,
        data: {
          'installationId': installationId,
          'deviceRole': ?deviceRole?.apiValue,
          'notifyTasks': ?notifyTasks,
          'notifyActivities': ?notifyActivities,
          'notifyCompletions': ?notifyCompletions,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final body = response.data;
      if (response.statusCode == 200 &&
          body is Map &&
          body['success'] == true) {
        return;
      }

      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos guardar las preferencias de notificación.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos guardar las preferencias de notificación.',
      );
    }
  }

  Future<void> unregisterDevice({
    required String token,
    required String installationId,
  }) async {
    try {
      await dio.post(
        ApiConstants.unregisterDeviceEndpoint,
        data: {'installationId': installationId},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos desvincular el dispositivo.',
      );
    }
  }
}
