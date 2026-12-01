import 'package:dio/dio.dart';
import 'package:tekko/features/api/data/models/details_profile_dto.dart';
import 'package:tekko/features/api/data/models/update_profile_dto.dart';
import 'package:tekko/features/core/constants/api_constants.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';
import 'package:tekko/features/core/errors/app_exception.dart';

class SettingRemoteDatasource {
  final Dio dio;

  SettingRemoteDatasource({required this.dio});

  Future<DetailsProfileDto> getProfileDetails(String token) async {
    try {
      final response = await dio.get(
        ApiConstants.getProfileDetails,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final body = response.data;
      if (body is Map && body['success'] == true) {
        final data = body['data'];

        return DetailsProfileDto(
          parentName: data['parent_name'],
          childName: data['childName'],
          email: data['email'],
          age: data['age'],
          totalActivitiesCreatedByParent: int.tryParse(
                data['total_activities_created_by_parent'].toString(),
              ) ??
              0,
          totalCompletedActivitiesByChild: int.tryParse(
                data['total_completed_activities_by_child'].toString(),
              ) ??
              0,
        );
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos obtener los datos del perfil.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos obtener los datos del perfil.',
      );
    }
  }

  Future<void> updateProfile(UpdateProfileDto updatedProfile) async {
    try {
      final response = await dio.put(
        ApiConstants.updateProfileDetails,
        data: updatedProfile.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer ${updatedProfile.token}'},
        ),
      );

      final body = response.data;
      if (body is Map && body['success'] == true) {
        return;
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos guardar los cambios del perfil.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos guardar los cambios del perfil.',
      );
    }
  }

  Future<void> updatePinToken(
    String token,
    String pinToken,
    String oldToken,
  ) async {
    try {
      final response = await dio.put(
        ApiConstants.updatePinToken,
        data: {
          'pinToken': pinToken,
          'oldToken': oldToken,
        },
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final body = response.data;
      if (body is Map && body['success'] == true) {
        return;
      }
      throw const AppException(
        kind: AppErrorKind.validation,
        userMessage: 'El PIN actual ingresado no es correcto.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        isPinFlow: true,
        fallbackMessage: 'No pudimos actualizar el PIN. Verifica tu PIN actual.',
      );
    }
  }
}
