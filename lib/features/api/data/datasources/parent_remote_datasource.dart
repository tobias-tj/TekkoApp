import 'package:dio/dio.dart';
import 'package:tekko/features/api/data/models/create_task_model.dart';
import 'package:tekko/features/api/data/models/filter_activity_dto.dart';
import 'package:tekko/features/api/data/models/form_activity_model.dart';
import 'package:tekko/features/api/data/models/get_task_dto.dart';
import 'package:tekko/features/core/constants/api_constants.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';
import 'package:tekko/features/core/errors/app_exception.dart';

class ParentRemoteDatasource {
  final Dio dio;

  ParentRemoteDatasource({required this.dio});

  Future<Map<String, dynamic>> createActivity(FormActivityModel model) async {
    try {
      final response = await dio.post(
        ApiConstants.createActivityEndpoint,
        data: model.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer ${model.token}'},
        ),
      );

      final body = response.data;
      final data = body is Map ? body['data'] : null;
      if (data is Map &&
          data['activityId'] != null &&
          data['activityDetailId'] != null) {
        return {
          'message': 'Actividad asignada con éxito',
          'activityId': data['activityId'],
          'activityDetailId': data['activityDetailId'],
        };
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos crear la actividad.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos crear la actividad. Intenta de nuevo.',
      );
    }
  }

  Future<List<FilterActivityDto>> getActivities(
    String dateFilter,
    String token,
    String? statusFilter,
  ) async {
    try {
      final url = statusFilter != null
          ? '${ApiConstants.getActivityEndpoint}/?dateFilter=$dateFilter&statusFilter=$statusFilter'
          : '${ApiConstants.getActivityEndpoint}/?dateFilter=$dateFilter';

      final response = await dio.get(
        url,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final body = response.data;
      if (body is Map && body['success'] == true) {
        final List<dynamic> dataList = body['data'] as List<dynamic>;

        return dataList
            .map(
              (data) => FilterActivityDto(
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
        userMessage: 'No pudimos cargar las actividades.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos cargar las actividades.',
      );
    }
  }

  Future<Map<String, dynamic>> createTask(
    CreateTaskModel createTaskModel,
  ) async {
    try {
      final response = await dio.post(
        ApiConstants.createTasksEndpoint,
        data: createTaskModel.toJson(),
        options: Options(
          headers: {'Authorization': 'Bearer ${createTaskModel.token}'},
        ),
      );

      final body = response.data;
      final data = body is Map ? body['data'] : null;
      if (data is Map && data['taskId'] != null) {
        return {
          'message': 'Tarea guardada exitosamente',
          'taskId': data['taskId'],
        };
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos crear la tarea.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos crear la tarea. Intenta nuevamente.',
      );
    }
  }

  Future<GetTaskDto> getTasks(String token) async {
    try {
      final response = await dio.get(
        ApiConstants.getTaskByKid,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final body = response.data;
      if (body is Map && body['success'] == true) {
        final data = body['data'];
        final int pendingTasks = data['pendingTasks'] as int;
        final List<Tasks> tasks = (data['tasks'] as List).map((task) {
          return Tasks(
            taskid: int.parse(task['taskid'].toString()),
            number1: int.parse(task['number1'].toString()),
            number2: int.parse(task['number2'].toString()),
            operation: task['operation'],
            correctanswer: int.parse(task['correctanswer'].toString()),
            iscompleted: task['iscompleted'],
            childanswer: task['childanswer'] != null
                ? int.tryParse(task['childanswer'].toString())
                : null,
          );
        }).toList();

        return GetTaskDto(pendingTasks: pendingTasks, taskList: tasks);
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos obtener las tareas.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos obtener las tareas.',
      );
    }
  }

  Future<void> deleteTaskByKid(String token) async {
    try {
      final response = await dio.delete(
        ApiConstants.deleteTaskByKid,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );

      final body = response.data;
      if ((body is Map && body['success'] == true) ||
          response.statusCode == 200) {
        return;
      }
      throw const AppException(
        kind: AppErrorKind.service,
        userMessage: 'No pudimos eliminar las tareas.',
      );
    } catch (e) {
      throw AppErrorMapper.fromError(
        e,
        fallbackMessage: 'No pudimos eliminar las tareas.',
      );
    }
  }
}
