import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tekko/features/api/data/models/create_list_map_dto.dart';
import 'package:tekko/features/api/data/models/get_maps_dto.dart';
import 'package:tekko/features/api/data/models/update_map_dto.dart';
import 'package:tekko/features/api/domain/usecases/create_map_info.dart';
import 'package:tekko/features/api/domain/usecases/get_map_info.dart';
import 'package:tekko/features/api/domain/usecases/update_map_info.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';

part 'map_event.dart';
part 'map_state.dart';

class MapBloc extends Bloc<MapEvent, MapState> {
  final CreateMapInfoUseCases createMapInfo;
  final GetMapInfoUseCases getMapInfo;
  final UpdateMapInfoUseCases updateMapInfo;

  MapBloc({
    required this.createMapInfo,
    required this.getMapInfo,
    required this.updateMapInfo,
  }) : super(MapInitial()) {
    on<MapCreatedRequested>(_onCreateMapRequested);
    on<MapGetRequested>(_onGetMapRequested);
    on<MapUpdateRequested>(_onUpdateMapRequested);
  }

  Future<void> _onCreateMapRequested(
    MapCreatedRequested event,
    Emitter<MapState> emit,
  ) async {
    emit(MapLoading());

    try {
      await createMapInfo(event.createMapDto);
      emit(const MapCreateInfoSuccess(message: 'Ubicación guardada con éxito'));
      add(MapGetRequested(token: event.createMapDto.maps.first.token));
    } catch (e) {
      emit(
        MapError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos guardar la ubicación.',
          ),
        ),
      );
    }
  }

  Future<void> _onGetMapRequested(
    MapGetRequested event,
    Emitter<MapState> emit,
  ) async {
    if (state is! MapGetInfoSuccess) {
      emit(MapLoading());
    }

    try {
      final mapInfo = await getMapInfo(event.token);
      emit(MapGetInfoSuccess(getMapInfo: mapInfo));
    } catch (e) {
      emit(
        MapError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos obtener las ubicaciones.',
          ),
        ),
      );
    }
  }

  Future<void> _onUpdateMapRequested(
    MapUpdateRequested event,
    Emitter<MapState> emit,
  ) async {
    try {
      await updateMapInfo(event.updateMapDto);
      emit(
        const MapUpdateInfoSuccess(
          message: 'Ubicación actualizada con éxito',
        ),
      );
      add(MapGetRequested(token: event.updateMapDto.token));
    } catch (e) {
      emit(
        MapError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos actualizar la ubicación.',
          ),
        ),
      );
    }
  }
}
