import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tekko/features/api/domain/usecases/recovery_account.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';

part 'recovery_event.dart';
part 'recovery_state.dart';

class RecoveryBloc extends Bloc<RecoveryEvent, RecoveryState> {
  final RecoveryAccount recoveryAccount;

  RecoveryBloc({required this.recoveryAccount}) : super(RecoveryInitial()) {
    on<RecoveryRequested>(_onRecoveryRequested);
  }

  Future<void> _onRecoveryRequested(
    RecoveryRequested event,
    Emitter<RecoveryState> emit,
  ) async {
    emit(RecoveryLoading());

    try {
      await recoveryAccount(event.email);
      emit(
        const RecoverySuccess(
          message: 'Enviamos tu nueva contraseña al correo registrado.',
        ),
      );
    } catch (e) {
      emit(
        RecoveryError(
          error: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos enviar el correo de recuperación.',
          ),
        ),
      );
    }
  }
}
