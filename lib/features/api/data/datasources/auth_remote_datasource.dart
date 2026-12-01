import 'package:dio/dio.dart';
import 'package:tekko/features/api/data/models/auth_model.dart';
import 'package:tekko/features/api/data/models/login_model.dart';
import 'package:tekko/features/api/data/models/security_model.dart';
import 'package:tekko/features/core/constants/api_constants.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';
import 'package:tekko/features/core/errors/app_exception.dart';

class AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSource({required this.dio});

  Future<Map<String, dynamic>> register(AuthModel authModel) async {
    try {
      final response = await dio.post(
        ApiConstants.registerEndpoint,
        data: authModel.toJson(),
      );
      final data = response.data;
      final inner = data is Map ? data['data'] : null;
      final token = inner is Map ? inner['token'] : null;
      if (token is! String || token.isEmpty) {
        throw const AppException(
          kind: AppErrorKind.service,
          userMessage: 'No pudimos completar el registro. Intenta de nuevo.',
        );
      }
      return {'token': token};
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos crear la cuenta. Intenta nuevamente.',
      );
    }
  }

  Future<Map<String, dynamic>> login(LoginModel loginModel) async {
    try {
      final response = await dio.post(
        ApiConstants.loginEndpoint,
        data: loginModel.toJson(),
      );
      final data = response.data;
      final inner = data is Map ? data['data'] : null;
      final token = inner is Map ? inner['token'] : null;
      if (token is! String || token.isEmpty) {
        throw const AppException(
          kind: AppErrorKind.validation,
          userMessage: 'El correo o la contraseña no coinciden.',
        );
      }
      return {'token': token};
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        isCredentialsFlow: true,
        fallbackMessage: 'No pudimos iniciar sesión. Revisa tus datos.',
      );
    }
  }

  Future<Map<String, dynamic>> accessParentPin(
    SecurityModel securityModel,
  ) async {
    try {
      final response = await dio.post(
        ApiConstants.pinEndpoint,
        data: securityModel.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer ${securityModel.token}'},
        ),
      );
      final data = response.data;
      if (data is Map && data['success'] == true) {
        final parentInfo = data['parentInfo'];
        final fullName =
            parentInfo is Map ? parentInfo['fullName']?.toString() ?? '' : '';
        return {
          'success': true,
          'fullName': fullName,
        };
      }
      throw const AppException(
        kind: AppErrorKind.validation,
        userMessage: 'El PIN ingresado no es correcto.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        isPinFlow: true,
        fallbackMessage: 'El PIN ingresado no es correcto.',
      );
    }
  }

  Future<void> recoveryAccount(String email) async {
    try {
      final response = await dio.post(
        ApiConstants.recoverAccountEndpoint,
        data: {'emailAccount': email},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos procesar la recuperación de tu cuenta.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage:
            'No pudimos enviar el correo de recuperación. Intenta de nuevo.',
      );
    }
  }

  Future<void> sendPinByEmail(String token) async {
    try {
      final response = await dio.post(
        ApiConstants.sendPinByEmailEndpoint,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos enviar el PIN a tu correo.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage:
            'No pudimos enviar el PIN por correo en este momento.',
      );
    }
  }

  Future<Map<String, dynamic>> authGoogle(String googleToken) async {
    try {
      final response = await dio.post(
        ApiConstants.authGoogleEndpoint,
        data: {'idToken': googleToken},
      );
      final data = response.data;
      final inner = data is Map ? data['data'] : null;
      final token = inner is Map ? inner['token'] : null;
      if (token is! String || token.isEmpty) {
        throw const AppException(
          kind: AppErrorKind.service,
          userMessage: 'No pudimos autenticar tu cuenta de Google.',
        );
      }
      return {'token': token};
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos continuar con Google. Intenta de nuevo.',
      );
    }
  }
}
