import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:tekko/features/api/domain/usecases/send_pin_by_email.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';

part 'send_pin_event.dart';
part 'send_pin_state.dart';

class SendPinBloc extends Bloc<SendPinEvent, SendPinState> {
  final SendPinByEmail sendPinByEmail;
  final FirebaseAnalytics analytics;

  SendPinBloc({required this.sendPinByEmail, required this.analytics})
      : super(SendPinInitial()) {
    on<SendPinRequested>(_onSendPinRequested);
  }

  Future<void> _onSendPinRequested(
    SendPinRequested event,
    Emitter<SendPinState> emit,
  ) async {
    emit(SendPinLoading());

    try {
      await sendPinByEmail(event.token);
      await analytics.logEvent(name: 'send_pin_requested');
      emit(
        const SendPinSuccess(
          message: 'Enviamos tu PIN de seguridad al correo registrado.',
        ),
      );
    } catch (e) {
      emit(
        SendPinError(
          error: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos enviar el PIN por correo.',
          ),
        ),
      );
    }
  }
}
