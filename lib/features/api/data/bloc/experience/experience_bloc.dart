import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tekko/features/api/data/models/experience_dto.dart';
import 'package:tekko/features/api/domain/usecases/get_experience.dart';
import 'package:tekko/features/api/domain/usecases/update_experience.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';

part 'experience_event.dart';
part 'experience_state.dart';

class ExperienceBloc extends Bloc<ExperienceEvent, ExperienceState> {
  final GetExperience getExperience;
  final UpdateExperience updateExperience;
  ExperienceDto? _lastLoaded;

  ExperienceBloc({
    required this.getExperience,
    required this.updateExperience,
  }) : super(ExperienceInitial()) {
    on<FetchExperienceEvent>(_onFetchExperience);
    on<UpdateExperienceEvent>(_onUpdateExperience);
  }

  Future<void> _onFetchExperience(
    FetchExperienceEvent event,
    Emitter<ExperienceState> emit,
  ) async {
    if (_lastLoaded == null) {
      emit(ExperienceLoading());
    }

    try {
      final experience = await getExperience.execute(event.token);
      _lastLoaded = experience;
      emit(ExperienceLoaded(experience));
    } catch (e) {
      // Conservar datos visibles si ya teníamos experiencia cargada
      if (_lastLoaded != null) {
        emit(ExperienceLoaded(_lastLoaded!));
      } else {
        emit(
          ExperienceError(
            AppErrorMapper.messageFrom(
              e,
              fallback: 'No pudimos cargar tu progreso.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _onUpdateExperience(
    UpdateExperienceEvent event,
    Emitter<ExperienceState> emit,
  ) async {
    try {
      await updateExperience.execute(event.token, event.newExp);
      final refreshed = await getExperience.execute(event.token);
      _lastLoaded = refreshed;
      emit(ExperienceLoaded(refreshed));
    } catch (e) {
      if (_lastLoaded != null) {
        emit(ExperienceLoaded(_lastLoaded!));
      } else {
        emit(
          ExperienceError(
            AppErrorMapper.messageFrom(
              e,
              fallback: 'No pudimos actualizar tu experiencia.',
            ),
          ),
        );
      }
    }
  }
}
