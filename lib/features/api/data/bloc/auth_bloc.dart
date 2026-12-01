import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tekko/features/api/data/models/auth_model.dart';
import 'package:tekko/features/api/data/models/login_model.dart';
import 'package:tekko/features/api/domain/usecases/login_google.dart';
import 'package:tekko/features/api/domain/usecases/login_usecase.dart';
import 'package:tekko/features/api/domain/usecases/register_google.dart';
import 'package:tekko/features/api/domain/usecases/register_usecase.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final RegisterUseCase registerUseCase;
  final LoginUsecase loginUsecase;
  final RegisterGoogle registerGoogle;
  final LoginGoogle loginGoogle;

  AuthBloc({
    required this.registerUseCase,
    required this.loginUsecase,
    required this.registerGoogle,
    required this.loginGoogle,
  }) : super(AuthInitial()) {
    on<RegisterRequested>(_onRegisterRequested);
    on<LoginRequested>(_onLoginRequested);
    on<RegisterWithGoogleRequested>(_onRegisterWithGoogleRequested);
    on<LoginWithGoogleRequested>(_onLoginWithGoogleRequested);
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final response = await registerUseCase(event.authModel);
      emit(AuthSuccess(token: response['token']));
    } catch (e) {
      emit(
        AuthFailure(
          error: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos crear la cuenta. Intenta nuevamente.',
          ),
        ),
      );
    }
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final response = await loginUsecase(event.loginModel);
      emit(AuthSuccess(token: response['token']));
    } catch (e) {
      emit(
        AuthFailure(
          error: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos iniciar sesión. Revisa tus datos.',
          ),
        ),
      );
    }
  }

  Future<void> _onRegisterWithGoogleRequested(
    RegisterWithGoogleRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final response = await registerGoogle(event.idToken);
      emit(AuthSuccess(token: response['token']));
    } catch (e) {
      emit(
        AuthFailure(
          error: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos continuar con Google. Intenta de nuevo.',
          ),
        ),
      );
    }
  }

  Future<void> _onLoginWithGoogleRequested(
    LoginWithGoogleRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final response = await loginGoogle(event.idToken);
      emit(AuthSuccess(token: response['token']));
    } catch (e) {
      emit(
        AuthFailure(
          error: AppErrorMapper.messageFrom(
            e,
            fallback: 'No pudimos ingresar con Google. Intenta de nuevo.',
          ),
        ),
      );
    }
  }
}
