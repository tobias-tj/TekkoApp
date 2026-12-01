import 'package:dio/dio.dart';
import 'package:tekko/features/api/data/models/activity_kid_dto.dart';
import 'package:tekko/features/api/data/models/completion_result_dto.dart';
import 'package:tekko/features/api/data/models/experience_dto.dart';
import 'package:tekko/features/api/data/models/update_task_status_dto.dart';
import 'package:tekko/features/core/constants/api_constants.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';
import 'package:tekko/features/core/errors/app_exception.dart';

class KidsRemoteDatasource {
  final Dio dio;

  KidsRemoteDatasource({required this.dio});

  Future<ExperienceDto> getExperienceData(String token) async {
    try {
      final response = await dio.get(
        ApiConstants.experienceEndpoint,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final body = response.data;
      if (body is Map && body['success'] == true) {
        final data = body['data'];
        return ExperienceDto(
          fullName: data['fullName'],
          exp: data['exp'],
          level: data['level'],
          expNextlevel: data['expNextLevel'],
          nextLevel: data['nextLevel'],
        );
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos cargar tu progreso.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos cargar tu progreso.',
      );
    }
  }

  Future<List<ActivityKidDto>> getActivitiesByKid(
    String dateFilter,
    String token,
  ) async {
    try {
      final response = await dio.get(
        '${ApiConstants.getActivityKidEndpoint}/?dateFilter=$dateFilter',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final body = response.data;
      if (body is Map && body['success'] == true) {
        final List<dynamic> dataList = body['data'] as List<dynamic>;

        return dataList
            .map(
              (data) => ActivityKidDto(
                activityDetailId: data['activity_detail_id'] as int,
                startActivityTime: data['start_activity_time'] as String,
                expirationActivityTime:
                    data['expiration_activity_time'] as String,
                titleActivity: data['title_activity'] as String,
                descriptionActivity: data['description_activity'] as String,
                experienceActivity: data['experience_activity'] as int,
                activityId: data['activity_id'] as int,
                status: data['status'] as String,
              ),
            )
            .toList();
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos cargar las actividades del día.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos cargar las actividades del día.',
      );
    }
  }

  Future<ActivityCompletionDto> updateActivity(
    int activityId,
    String token,
  ) async {
    try {
      final response = await dio.put(
        ApiConstants.updateActivity,
        data: {'activityId': activityId},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return ActivityCompletionDto.fromResponse(response.data);
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos marcar la actividad como completada.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos actualizar la actividad.',
      );
    }
  }

  Future<TaskCompletionDto> updateTaskStatus(
    UpdateTaskStatusDto updateTask,
  ) async {
    try {
      final response = await dio.put(
        ApiConstants.updateTaskStatus,
        data: updateTask.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer ${updateTask.token}'},
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return TaskCompletionDto.fromResponse(response.data);
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos guardar tu respuesta.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos guardar tu respuesta.',
      );
    }
  }

  Future<void> updateExperienceData(String token, int newExp) async {
    try {
      final response = await dio.put(
        ApiConstants.updateExperienceEndpoint,
        data: {'points': newExp},
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return;
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos actualizar los puntos de experiencia.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos actualizar los puntos de experiencia.',
      );
    }
  }
}
