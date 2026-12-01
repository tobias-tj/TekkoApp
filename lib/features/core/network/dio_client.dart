import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:tekko/features/core/constants/api_constants.dart';
import 'package:tekko/features/services/device_session_service.dart';

class DioClient {
  final Dio _dio;

  DioClient() : _dio = Dio() {
    _dio.options.baseUrl = ApiConstants.baseUrl;
    _dio.options.connectTimeout = const Duration(seconds: 30);
    _dio.options.receiveTimeout = const Duration(seconds: 30);

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final installationId = DeviceSessionService.cachedInstallationId ??
              await DeviceSessionService.getOrCreateInstallationId();
          options.headers['x-installation-id'] = installationId;
          handler.next(options);
        },
      ),
    );

    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestHeader: false,
          responseHeader: false,
          requestBody: false,
          responseBody: false,
        ),
      );
    }
  }

  Dio get dio => _dio;
}
