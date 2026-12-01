import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:tekko/features/api/data/models/security_model.dart';
import 'package:tekko/features/api/domain/usecases/send_pin_by_email.dart';
import 'package:tekko/features/api/domain/usecases/verify_security_pin.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';
import 'package:tekko/features/services/firebase_message.dart';

part 'security_pin_event.dart';
part 'security_pin_state.dart';

class SecurityPinBloc extends Bloc<SecurityPinEvent, SecurityPinState> {
  final VerifySecurityPinUseCase verifySecurityPin;
  final SendPinByEmail sendPinByEmail;
  StreamSubscription? _pinSubscription;
  final FirebaseAnalytics analytics;

  SecurityPinBloc({
    required this.verifySecurityPin,
    required this.sendPinByEmail,
    required this.analytics,
  }) : super(SecurityPinInitial()) {
    on<SecurityPinRequested>(_onVerifySecurityPin);
    on<SendSecurityPinRequested>(_onSenPinSecurity);
  }

  Future<void> _onVerifySecurityPin(
    SecurityPinRequested event,
    Emitter<SecurityPinState> emit,
  ) async {
    emit(SecurityPinLoading());

    try {
      await _pinSubscription?.cancel();
      final result = await verifySecurityPin.call(event.securityModel);

      if (result['success'] == true) {
        emit(SecurityPinSuccess(fullName: result['fullName'] as String));
      } else {
        emit(
          const SecurityPinError(
            message: 'El PIN ingresado no es correcto.',
          ),
        );
      }
    } catch (e) {
      emit(
        SecurityPinError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'El PIN ingresado no es correcto.',
          ),
        ),
      );
    }
  }

  Future<void> _onSenPinSecurity(
    SendSecurityPinRequested event,
    Emitter<SecurityPinState> emit,
  ) async {
    emit(SecurityPinLoading());

    try {
      await sendPinByEmail(event.token);
      await analytics.logEvent(name: 'resend_security_pin_requested');

      await FirebaseMessageService.showLocalNotification(
        title: 'PIN enviado a tu correo',
        body: 'Revisa tu bandeja de entrada para ingresar al Modo Adulto.',
      );
      emit(
        const SendPinSecuritySuccess(
          message: 'Enviamos tu PIN al correo registrado.',
        ),
      );
    } catch (e) {
      emit(
        SendPinSecurityError(
          message: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos reenviar el PIN en este momento.',
          ),
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _pinSubscription?.cancel();
    return super.close();
  }
}
