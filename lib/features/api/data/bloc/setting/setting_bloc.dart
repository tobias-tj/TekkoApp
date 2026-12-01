import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tekko/features/api/data/models/details_profile_dto.dart';
import 'package:tekko/features/api/data/models/update_profile_dto.dart';
import 'package:tekko/features/api/domain/usecases/get_profile_details.dart';
import 'package:tekko/features/api/domain/usecases/update_pin.dart';
import 'package:tekko/features/api/domain/usecases/update_profile.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';

part 'setting_event.dart';
part 'setting_state.dart';

class SettingBloc extends Bloc<SettingEvent, SettingState> {
  final GetProfileDetailsUseCases getProfileDetails;
  final UpdateProfileUseCases updateProfileDetails;
  final UpdatePinUseCases updatePinDetails;
  DetailsProfileDto? _cachedProfile;

  SettingBloc({
    required this.getProfileDetails,
    required this.updateProfileDetails,
    required this.updatePinDetails,
  }) : super(SettingInitial()) {
    on<SettingProfileRequested>(_onSettingProfileRequested);
    on<SettingUpdateProfileRequested>(_onSettingUpdateProfileRequested);
    on<SettingUpdatePinTokenRequested>(_onSettingUpdatePinTokenRequested);
  }

  Future<void> _onSettingProfileRequested(
    SettingProfileRequested event,
    Emitter<SettingState> emit,
  ) async {
    if (_cachedProfile == null) {
      emit(SettingLoading());
    }

    try {
      final profile = await getProfileDetails(event.token);
      _cachedProfile = profile;
      emit(SettingProfileSuccess(detailsProfileDto: profile));
    } catch (e) {
      if (_cachedProfile != null) {
        emit(SettingProfileSuccess(detailsProfileDto: _cachedProfile!));
      } else {
        emit(
          SettingError(
            message: AppErrorMapper.messageFrom(
              e,
              fallback: 'No pudimos obtener los datos del perfil.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _onSettingUpdateProfileRequested(
    SettingUpdateProfileRequested event,
    Emitter<SettingState> emit,
  ) async {
    emit(SettingLoading());

    try {
      await updateProfileDetails(event.updateProfileDto);
      emit(
        const SettingUpdateProfileSuccess(
          message: 'Perfil actualizado con éxito',
        ),
      );
    } catch (e) {
      emit(
        SettingError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos guardar los cambios del perfil.',
          ),
        ),
      );
    }
  }

  Future<void> _onSettingUpdatePinTokenRequested(
    SettingUpdatePinTokenRequested event,
    Emitter<SettingState> emit,
  ) async {
    emit(SettingLoading());

    try {
      await updatePinDetails(event.token, event.pinToken, event.oldToken);
      emit(
        const SettingUpdatePinTokenSuccess(
          message: 'PIN actualizado correctamente',
        ),
      );
    } catch (e) {
      emit(
        SettingError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos actualizar el PIN. Revisa tu PIN actual.',
          ),
        ),
      );
    }
  }
}
