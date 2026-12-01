import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:tekko/features/api/data/models/activity_kid_dto.dart';
import 'package:tekko/features/api/data/models/experience_dto.dart';
import 'package:tekko/features/api/data/models/filter_activity_dto.dart';
import 'package:tekko/features/api/data/models/form_activity_model.dart';
import 'package:tekko/features/api/domain/usecases/create_activity.dart';
import 'package:tekko/features/api/domain/usecases/get_activities.dart';
import 'package:tekko/features/api/domain/usecases/get_activities_by_kid.dart';
import 'package:tekko/features/api/domain/usecases/update_activity.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';

part 'activity_event.dart';
part 'activity_state.dart';

class ActivityBloc extends Bloc<ActivityEvent, ActivityState> {
  final CreateActivityUseCases createActivity;
  final GetActivitiesUseCases getActivities;
  final GetActivitiesByKidUseCases getActivitiesByKid;
  final UpdateActivityUseCases updateActivity;
  final FirebaseAnalytics analytics;

  ActivityBloc({
    required this.createActivity,
    required this.getActivities,
    required this.getActivitiesByKid,
    required this.updateActivity,
    required this.analytics,
  }) : super(ActivityInitial()) {
    on<ActivityRequested>(_onActivityRequested);
    on<ActivitiesLoadRequested>(_onActivitiesLoadRequested);
    on<ActivityLoadKidRequested>(_onActivitiesKidLoadRequested);
    on<ActivityUpdateLoadRequested>(_onActivitiesUpdateRequested);
  }

  Future<void> _onActivityRequested(
    ActivityRequested event,
    Emitter<ActivityState> emit,
  ) async {
    emit(ActivityLoading());

    try {
      final result = await createActivity(event.activityModel);

      if (result.containsKey('activityId') &&
          result.containsKey('activityDetailId')) {
        await analytics.logEvent(
          name: 'activity_created',
          parameters: {
            'activity_id': result['activityId'],
            'detail_id': result['activityDetailId'],
            'timestamp': DateTime.now().toIso8601String(),
          },
        );
        emit(
          ActivitySuccess(
            message: 'Actividad creada con éxito',
            activityId: result['activityId'] as int,
            activityDetailId: result['activityDetailId'] as int,
          ),
        );
      } else {
        emit(
          const ActivityError(
            message: 'No pudimos crear la actividad. Intenta de nuevo.',
          ),
        );
      }
    } catch (e) {
      emit(
        ActivityError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos crear la actividad. Intenta de nuevo.',
          ),
        ),
      );
    }
  }

  Future<void> _onActivitiesLoadRequested(
    ActivitiesLoadRequested event,
    Emitter<ActivityState> emit,
  ) async {
    if (state is! ActivitiesLoadSuccess) {
      emit(ActivityLoading());
    }

    try {
      final activities = await getActivities(
        event.dateFilter,
        event.token,
        event.statusFilter,
      );
      emit(ActivitiesLoadSuccess(activities: activities));
    } catch (e) {
      emit(
        ActivityError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos cargar las actividades.',
          ),
        ),
      );
    }
  }

  Future<void> _onActivitiesKidLoadRequested(
    ActivityLoadKidRequested event,
    Emitter<ActivityState> emit,
  ) async {
    if (state is! ActivitiesKidLoadSuccess) {
      emit(ActivityLoading());
    }

    try {
      final activities =
          await getActivitiesByKid(event.dateFilter, event.token);
      emit(ActivitiesKidLoadSuccess(activities: activities));
    } catch (e) {
      emit(
        ActivityError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos cargar las actividades del día.',
          ),
        ),
      );
    }
  }

  Future<void> _onActivitiesUpdateRequested(
    ActivityUpdateLoadRequested event,
    Emitter<ActivityState> emit,
  ) async {
    try {
      final result = await updateActivity(event.activityId, event.token);
      emit(
        ActivityUpdateSuccess(
          message: result.alreadyCompleted
              ? 'Esta actividad ya estaba completada.'
              : result.earnedExp > 0
                  ? '¡Actividad completada! +${result.earnedExp} XP'
                  : '¡Actividad completada!',
          earnedExp: result.earnedExp,
          leveledUp: result.leveledUp,
          alreadyCompleted: result.alreadyCompleted,
          experience: result.experience,
        ),
      );
    } catch (e) {
      emit(
        ActivityError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos actualizar la actividad.',
          ),
        ),
      );
    }
  }
}
