import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:tekko/features/core/errors/app_exception.dart';

/// Traduce cualquier excepción de red, backend o plataforma en un [AppException]
/// seguro en español, evitando exponer URLs, SQL, HTML o errores internos.
class AppErrorMapper {
  AppErrorMapper._();

  static const String defaultFallback =
      'Ocurrió un inconveniente inesperado. Intenta nuevamente.';

  static const String networkMessage =
      'Sin conexión con el servidor. Revisa tu internet e inténtalo de nuevo.';

  static const String timeoutMessage =
      'El servidor tardó demasiado en responder. Intenta nuevamente.';

  static const String serviceUnavailableMessage =
      'El servicio no está disponible en este momento. Intenta en unos instantes.';

  static const String sessionExpiredMessage =
      'Tu sesión expiró. Vuelve a iniciar sesión para continuar.';

  /// Patrones técnicos o sensibles que jamás deben mostrarse en interfaz.
  static final RegExp _unsafeTechnicalPattern = RegExp(
    r'(https?://|localhost|\b\d{1,3}(?:\.\d{1,3}){3}\b|exception|typeerror|formatexception|socketexception|nosuchmethod|null check|stacktrace|econnrefused|enotfound|etimedout|<html>|<!doctype|select\s+|insert\s+|update\s+|delete\s+|duplicate key|violates\s+|relation\s+"|column\s+"|syntax error|failed to|unexpected error|internal server|[a-z]:\\|/usr/|/var/)',
    caseSensitive: false,
  );

  static String messageFrom(Object error, {String? fallback}) {
    return fromError(error, fallbackMessage: fallback).userMessage;
  }

  static AppException fromError(
    Object error, {
    String? fallbackMessage,
    bool isPinFlow = false,
    bool isCredentialsFlow = false,
  }) {
    if (error is AppException) {
      return error;
    }

    if (error is SocketException) {
      return const AppException(
        kind: AppErrorKind.network,
        userMessage: networkMessage,
      );
    }

    if (error is DioException) {
      return _fromDioException(
        error,
        fallbackMessage: fallbackMessage,
        isPinFlow: isPinFlow,
        isCredentialsFlow: isCredentialsFlow,
      );
    }

    // Si algún datasource antiguo lanzó String o Exception("..."), solo se acepta
    // si pasa el filtro estricto de seguridad; de lo contrario usamos fallback.
    final candidate = _cleanRawCandidate(error);
    if (candidate != null) {
      return AppException(
        kind: AppErrorKind.validation,
        userMessage: candidate,
      );
    }

    return AppException(
      kind: AppErrorKind.unknown,
      userMessage: fallbackMessage ?? defaultFallback,
    );
  }

  static AppException _fromDioException(
    DioException e, {
    String? fallbackMessage,
    required bool isPinFlow,
    required bool isCredentialsFlow,
  }) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const AppException(
          kind: AppErrorKind.network,
          userMessage: timeoutMessage,
        );
      case DioExceptionType.connectionError:
        return const AppException(
          kind: AppErrorKind.network,
          userMessage: networkMessage,
        );
      case DioExceptionType.badCertificate:
        return const AppException(
          kind: AppErrorKind.network,
          userMessage: 'No se pudo establecer una conexión segura.',
        );
      case DioExceptionType.cancel:
        return const AppException(
          kind: AppErrorKind.unknown,
          userMessage: 'La operación fue cancelada.',
        );
      case DioExceptionType.unknown:
        if (e.error is SocketException) {
          return const AppException(
            kind: AppErrorKind.network,
            userMessage: networkMessage,
          );
        }
        if (e.response == null) {
          return const AppException(
            kind: AppErrorKind.network,
            userMessage: networkMessage,
          );
        }
        return _fromHttpResponse(
          e.response!,
          fallbackMessage: fallbackMessage,
          isPinFlow: isPinFlow,
          isCredentialsFlow: isCredentialsFlow,
        );
      case DioExceptionType.badResponse:
        final response = e.response;
        if (response == null) {
          return AppException(
            kind: AppErrorKind.service,
            userMessage: fallbackMessage ?? serviceUnavailableMessage,
          );
        }
        return _fromHttpResponse(
          response,
          fallbackMessage: fallbackMessage,
          isPinFlow: isPinFlow,
          isCredentialsFlow: isCredentialsFlow,
        );
    }
  }

  static AppException _fromHttpResponse(
    Response<dynamic> response, {
    String? fallbackMessage,
    required bool isPinFlow,
    required bool isCredentialsFlow,
  }) {
    final status = response.statusCode ?? 0;
    final payload = _tryExtractMap(response.data);
    final errorCode = _extractErrorCode(payload);

    // 1. Prioridad máxima: códigos explícitos del backend (`errorCode`)
    if (errorCode != null) {
      final mappedByCode = _mapBackendErrorCode(
        errorCode,
        statusCode: status,
        payload: payload,
      );
      if (mappedByCode != null) {
        return mappedByCode;
      }
    }

    // 2. Errores >= 500 jamás exponen mensajes del cuerpo (pueden traer SQL/stack)
    if (status >= 500) {
      return AppException(
        kind: AppErrorKind.service,
        userMessage: serviceUnavailableMessage,
        errorCode: errorCode,
        statusCode: status,
      );
    }

    // 3. Detección de sesión/token inválido en respuestas 401
    if (status == 401) {
      if (isPinFlow) {
        return AppException(
          kind: AppErrorKind.validation,
          userMessage: 'El PIN ingresado no es correcto.',
          errorCode: errorCode,
          statusCode: status,
        );
      }
      if (isCredentialsFlow) {
        return AppException(
          kind: AppErrorKind.validation,
          userMessage: 'El correo o la contraseña no coinciden.',
          errorCode: errorCode,
          statusCode: status,
        );
      }
      return AppException(
        kind: AppErrorKind.session,
        userMessage: sessionExpiredMessage,
        errorCode: errorCode,
        statusCode: status,
      );
    }

    if (status == 403) {
      return AppException(
        kind: AppErrorKind.permission,
        userMessage: 'No tienes permiso para realizar esta acción.',
        errorCode: errorCode,
        statusCode: status,
      );
    }

    if (status == 429) {
      return AppException(
        kind: AppErrorKind.service,
        userMessage:
            'Realizaste demasiados intentos seguidos. Espera un momento e inténtalo otra vez.',
        errorCode: errorCode,
        statusCode: status,
      );
    }

    // 4. Validaciones 400 / 404 / 409 / 422 con mensaje saneado
    final safeBackendMsg = _extractSafeMessageFromPayload(payload);
    if (safeBackendMsg != null) {
      final kind = switch (status) {
        404 => AppErrorKind.notFound,
        409 => AppErrorKind.conflict,
        _ => AppErrorKind.validation,
      };
      return AppException(
        kind: kind,
        userMessage: safeBackendMsg,
        errorCode: errorCode,
        statusCode: status,
      );
    }

    if (status == 404) {
      return AppException(
        kind: AppErrorKind.notFound,
        userMessage:
            fallbackMessage ?? 'No encontramos la información solicitada.',
        errorCode: errorCode,
        statusCode: status,
      );
    }

    if (status == 409) {
      return AppException(
        kind: AppErrorKind.conflict,
        userMessage:
            fallbackMessage ?? 'Esta información ya se encuentra registrada.',
        errorCode: errorCode,
        statusCode: status,
      );
    }

    return AppException(
      kind: AppErrorKind.validation,
      userMessage:
          fallbackMessage ?? 'Revisa los datos ingresados e inténtalo de nuevo.',
      errorCode: errorCode,
      statusCode: status,
    );
  }

  static AppException? _mapBackendErrorCode(
    String code, {
    required int statusCode,
    Map<String, dynamic>? payload,
  }) {
    switch (code) {
      case 'EMAIL_ALREADY_EXISTS':
        return AppException(
          kind: AppErrorKind.conflict,
          userMessage:
              'Ya existe una cuenta registrada con este correo electrónico.',
          errorCode: code,
          statusCode: statusCode,
        );
      case 'EMAIL_NOT_EXISTS':
        return AppException(
          kind: AppErrorKind.notFound,
          userMessage:
              'No encontramos una cuenta asociada a ese correo electrónico.',
          errorCode: code,
          statusCode: statusCode,
        );
      case 'PASSWORD_NOT_FOUND':
        return AppException(
          kind: AppErrorKind.validation,
          userMessage: 'El correo o la contraseña no coinciden.',
          errorCode: code,
          statusCode: statusCode,
        );
      case 'PARENT_NOT_FOUND':
        return AppException(
          kind: AppErrorKind.notFound,
          userMessage: 'No encontramos los datos del perfil adulto.',
          errorCode: code,
          statusCode: statusCode,
        );
      case 'EMAIL_NOT_ADMIN':
        return AppException(
          kind: AppErrorKind.permission,
          userMessage: 'Tu cuenta no tiene permisos para realizar esta acción.',
          errorCode: code,
          statusCode: statusCode,
        );
      case 'BOOK_NOT_FOUND':
        return AppException(
          kind: AppErrorKind.notFound,
          userMessage: 'Este cuento no está disponible en este momento.',
          errorCode: code,
          statusCode: statusCode,
        );
      case 'UPDATE_FAILED':
        return AppException(
          kind: AppErrorKind.service,
          userMessage: 'No pudimos guardar el cambio. Intenta nuevamente.',
          errorCode: code,
          statusCode: statusCode,
        );
      case 'UNAUTHORIZED':
        return AppException(
          kind: AppErrorKind.session,
          userMessage: sessionExpiredMessage,
          errorCode: code,
          statusCode: statusCode,
        );
      case 'NOT_FOUND':
        return AppException(
          kind: AppErrorKind.notFound,
          userMessage: 'No encontramos el contenido solicitado.',
          errorCode: code,
          statusCode: statusCode,
        );
      case 'BAD_REQUEST':
        final safeMsg = _extractSafeMessageFromPayload(payload);
        return AppException(
          kind: AppErrorKind.validation,
          userMessage:
              safeMsg ?? 'Revisa los datos ingresados e inténtalo de nuevo.',
          errorCode: code,
          statusCode: statusCode,
        );
      case 'DATABASE_ERROR':
      case 'INTERNAL_SERVER_ERROR':
        return AppException(
          kind: AppErrorKind.service,
          userMessage: serviceUnavailableMessage,
          errorCode: code,
          statusCode: statusCode,
        );
      default:
        return null;
    }
  }

  static Map<String, dynamic>? _tryExtractMap(dynamic rawData) {
    if (rawData is Map<String, dynamic>) {
      return rawData;
    }
    if (rawData is Map) {
      return rawData.map((key, value) => MapEntry(key.toString(), value));
    }
    if (rawData is List<int>) {
      try {
        final decoded = jsonDecode(utf8.decode(rawData));
        if (decoded is Map<String, dynamic>) return decoded;
      } catch (_) {
        return null;
      }
    }
    if (rawData is String) {
      final trimmed = rawData.trim();
      if (trimmed.startsWith('{') && trimmed.endsWith('}')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is Map<String, dynamic>) return decoded;
        } catch (_) {
          return null;
        }
      }
    }
    return null;
  }

  static String? _extractErrorCode(Map<String, dynamic>? payload) {
    if (payload == null) return null;
    final code = payload['errorCode'];
    if (code is String && code.trim().isNotEmpty) {
      return code.trim().toUpperCase();
    }
    return null;
  }

  static String? _extractSafeMessageFromPayload(Map<String, dynamic>? payload) {
    if (payload == null) return null;

    // 1. Lista de validaciones de express-validator (`errors: [{ msg: '...' }]`)
    final errors = payload['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = errors.first;
      if (first is Map && first['msg'] is String) {
        final safe = _sanitizeHumanMessage(first['msg'] as String);
        if (safe != null) return safe;
      }
    }

    // 2. Campos `message` o `error`
    for (final key in const ['message', 'error']) {
      final raw = payload[key];
      if (raw is String) {
        if (raw.contains('Token no válido') ||
            raw.contains('Token no proporcionado') ||
            raw.contains('Error autenticando Token')) {
          return sessionExpiredMessage;
        }
        final safe = _sanitizeHumanMessage(raw);
        if (safe != null) return safe;
      }
    }

    return null;
  }

  static String? _cleanRawCandidate(Object error) {
    if (error is String) {
      return _sanitizeHumanMessage(error);
    }
    if (error is Exception) {
      final raw = error.toString();
      if (raw.startsWith('Exception:')) {
        final stripped = raw.substring('Exception:'.length).trim();
        return _sanitizeHumanMessage(stripped);
      }
    }
    return null;
  }

  static String? _sanitizeHumanMessage(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.length > 140) return null;
    if (trimmed.contains('{') || trimmed.contains('}')) return null;
    if (_unsafeTechnicalPattern.hasMatch(trimmed)) return null;
    return trimmed;
  }
}
