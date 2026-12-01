import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:tekko/features/api/data/models/create_task_model.dart';
import 'package:tekko/features/api/data/models/experience_dto.dart';
import 'package:tekko/features/api/data/models/get_task_dto.dart';
import 'package:tekko/features/api/data/models/update_task_status_dto.dart';
import 'package:tekko/features/api/domain/usecases/create_task.dart';
import 'package:tekko/features/api/domain/usecases/delete_task_by_kid.dart';
import 'package:tekko/features/api/domain/usecases/get_task_by_kid.dart';
import 'package:tekko/features/api/domain/usecases/update_status_task.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final CreateTaskUseCases createTask;
  final GetTaskByKidUseCases getTasksByKid;
  final UpdateStatusTask updateStatusTask;
  final DeleteTaskByKidUseCases deleteTaskByKid;
  final FirebaseAnalytics analytics;

  TaskBloc({
    required this.createTask,
    required this.getTasksByKid,
    required this.updateStatusTask,
    required this.deleteTaskByKid,
    required this.analytics,
  }) : super(TaskInitial()) {
    on<TaskRequested>(_onTaskRequested);
    on<TaskGetRequested>(_onTaskGetRequested);
    on<TaskUpdateRequested>(_onTaskUpdateRequested);
    on<TaskDeleteRequested>(_onTaskDeleteRequested);
    on<TaskGetFromHomeRequested>(_onTaskGetFromHomeRequested);
  }

  Future<void> _onTaskRequested(
    TaskRequested event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());

    try {
      final result = await createTask(event.taskModel);

      if (result.containsKey('taskId')) {
        emit(
          TaskSuccess(
            message: 'Tarea asignada con éxito',
            taskId: result['taskId'] as int,
          ),
        );
        await analytics.logEvent(name: 'create_task', parameters: {});
      } else {
        emit(
          const TaskError(
            message: 'No pudimos crear la tarea. Intenta nuevamente.',
          ),
        );
      }
    } catch (e) {
      emit(
        TaskError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos crear la tarea. Intenta nuevamente.',
          ),
        ),
      );
    }
  }

  Future<void> _onTaskGetRequested(
    TaskGetRequested event,
    Emitter<TaskState> emit,
  ) async {
    if (state is! TaskGetSuccess) {
      emit(TaskLoading());
    }

    try {
      final result = await getTasksByKid(event.token);
      emit(TaskGetSuccess(tasks: result));
    } catch (e) {
      emit(
        TaskError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos cargar las tareas.',
          ),
        ),
      );
    }
  }

  Future<void> _onTaskUpdateRequested(
    TaskUpdateRequested event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final result = await updateStatusTask(event.updateTaskStatusDto);
      emit(
        TaskUpdateSuccess(
          message: 'Respuesta registrada',
          isCorrect: result.isCorrect,
          earnedExp: result.earnedExp,
          leveledUp: result.leveledUp,
          alreadyCompleted: result.alreadyCompleted,
          experience: result.experience,
        ),
      );
    } catch (e) {
      emit(
        TaskError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos guardar tu respuesta.',
          ),
        ),
      );
    }
  }

  Future<void> _onTaskDeleteRequested(
    TaskDeleteRequested event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await deleteTaskByKid(event.token);
      emit(
        const TaskDeleteSuccess(message: 'Todas las tareas fueron eliminadas'),
      );
    } catch (e) {
      emit(
        TaskError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos eliminar las tareas.',
          ),
        ),
      );
    }
  }

  Future<void> _onTaskGetFromHomeRequested(
    TaskGetFromHomeRequested event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final result = await getTasksByKid(event.token);
      emit(TaskGetHomeSuccess(tasks: result));
    } catch (e) {
      emit(
        TaskError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos actualizar las tareas pendientes.',
          ),
        ),
      );
    }
  }
}
