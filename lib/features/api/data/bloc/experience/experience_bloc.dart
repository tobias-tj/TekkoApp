import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tekko/features/api/data/datasources/experience_local_cache.dart';
import 'package:tekko/features/api/data/models/experience_dto.dart';
import 'package:tekko/features/api/domain/usecases/get_experience.dart';
import 'package:tekko/features/api/domain/usecases/update_experience.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';

part 'experience_event.dart';
part 'experience_state.dart';

class ExperienceBloc extends Bloc<ExperienceEvent, ExperienceState> {
  final GetExperience getExperience;
  final UpdateExperience updateExperience;
  final Duration cacheTtl;

  ExperienceDto? _lastLoaded;
  String? _ownerFingerprint;
  DateTime? _lastFetchedAt;
  bool _fetchInFlight = false;

  ExperienceBloc({
    required this.getExperience,
    required this.updateExperience,
    this.cacheTtl = const Duration(minutes: 3),
  }) : super(ExperienceInitial()) {
    on<HydrateExperienceCacheEvent>(_onHydrateFromCache);
    on<FetchExperienceEvent>(_onFetchExperience);
    on<UpdateExperienceEvent>(_onUpdateExperience);
    on<ApplyExperienceSnapshotEvent>(_onApplySnapshot);
    on<ClearExperienceCacheEvent>(_onClearCache);
  }

  bool get isCacheExpired {
    if (_lastFetchedAt == null) return true;
    return DateTime.now().difference(_lastFetchedAt!) >= cacheTtl;
  }

  void _resetInMemoryIfDifferentOwner(String token) {
    final fingerprint = ExperienceLocalCache.ownerFingerprintForToken(token);
    if (_ownerFingerprint != null && _ownerFingerprint != fingerprint) {
      _lastLoaded = null;
      _lastFetchedAt = null;
      _fetchInFlight = false;
    }
    _ownerFingerprint = fingerprint;
  }

  Future<void> _onHydrateFromCache(
    HydrateExperienceCacheEvent event,
    Emitter<ExperienceState> emit,
  ) async {
    _resetInMemoryIfDifferentOwner(event.token);
    if (_lastLoaded != null) {
      emit(ExperienceLoaded(_lastLoaded!));
      return;
    }

    final cached = await ExperienceLocalCache.readForToken(event.token);
    if (cached != null) {
      _lastLoaded = cached.experience;
      _lastFetchedAt = cached.savedAt;
      _ownerFingerprint = cached.ownerFingerprint;
      emit(ExperienceLoaded(cached.experience));
    }
  }

  Future<void> _onFetchExperience(
    FetchExperienceEvent event,
    Emitter<ExperienceState> emit,
  ) async {
    _resetInMemoryIfDifferentOwner(event.token);

    // 1. Hidratar desde caché persistida si aún no está en memoria.
    if (_lastLoaded == null) {
      final cached = await ExperienceLocalCache.readForToken(event.token);
      if (cached != null) {
        _lastLoaded = cached.experience;
        _lastFetchedAt = cached.savedAt;
        _ownerFingerprint = cached.ownerFingerprint;
        emit(ExperienceLoaded(cached.experience));
      }
    }

    // 2. Si la caché sigue vigente y no se pidió recarga forzada, evitar red
    //    (cambiar de pestaña entre Inicio y Bibliotecas produce 0 lecturas).
    final isFresh = _lastLoaded != null && !isCacheExpired;
    if (!event.forceRefresh && isFresh) {
      if (state is! ExperienceLoaded) {
        emit(ExperienceLoaded(_lastLoaded!));
      }
      return;
    }

    // 3. Agrupar solicitudes concurrentes para el mismo usuario.
    if (_fetchInFlight) return;
    _fetchInFlight = true;

    if (_lastLoaded == null) {
      emit(ExperienceLoading());
    }

    try {
      final experience = await getExperience.execute(event.token);
      final now = DateTime.now();
      _lastLoaded = experience;
      _lastFetchedAt = now;
      await ExperienceLocalCache.saveForToken(
        token: event.token,
        experience: experience,
        savedAt: now,
      );
      emit(ExperienceLoaded(experience));
    } catch (e) {
      // Sin conexión o ante error temporal, conservar el último estado visible.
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
    } finally {
      _fetchInFlight = false;
    }
  }

  Future<void> _onUpdateExperience(
    UpdateExperienceEvent event,
    Emitter<ExperienceState> emit,
  ) async {
    _resetInMemoryIfDifferentOwner(event.token);

    try {
      await updateExperience.execute(event.token, event.newExp);
      final refreshed = await getExperience.execute(event.token);
      final now = DateTime.now();
      _lastLoaded = refreshed;
      _lastFetchedAt = now;
      await ExperienceLocalCache.saveForToken(
        token: event.token,
        experience: refreshed,
        savedAt: now,
      );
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

  Future<void> _onApplySnapshot(
    ApplyExperienceSnapshotEvent event,
    Emitter<ExperienceState> emit,
  ) async {
    final now = DateTime.now();
    if (event.token != null && event.token!.isNotEmpty) {
      _resetInMemoryIfDifferentOwner(event.token!);
      await ExperienceLocalCache.saveForToken(
        token: event.token!,
        experience: event.experience,
        savedAt: now,
      );
    }
    _lastLoaded = event.experience;
    _lastFetchedAt = now;
    emit(ExperienceLoaded(event.experience));
  }

  Future<void> _onClearCache(
    ClearExperienceCacheEvent event,
    Emitter<ExperienceState> emit,
  ) async {
    _lastLoaded = null;
    _lastFetchedAt = null;
    _ownerFingerprint = null;
    _fetchInFlight = false;
    await ExperienceLocalCache.clear();
    emit(ExperienceInitial());
  }
}
