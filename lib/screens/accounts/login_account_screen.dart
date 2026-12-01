import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:tekko/components/account/device_role_selector_sheet.dart';
import 'package:tekko/components/account/tekko_account_switch_pill.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/components/google_button.dart';
import 'package:tekko/components/input_account.dart';
import 'package:tekko/components/tekko_account_page.dart';
import 'package:tekko/features/api/data/bloc/auth_bloc.dart';
import 'package:tekko/features/api/data/bloc/experience/experience_bloc.dart';
import 'package:tekko/features/api/data/models/device_registration_models.dart';
import 'package:tekko/features/api/data/models/login_model.dart';
import 'package:tekko/features/core/network/dio_client.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/features/services/device_session_service.dart';
import 'package:tekko/styles/app_colors.dart';

class LoginAccount extends StatefulWidget {
  const LoginAccount({super.key});

  @override
  State<LoginAccount> createState() => _LoginAccountState();
}

class _LoginAccountState extends State<LoginAccount> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _submitError;

  String? _emailError;
  String? _passwordError;

  void _goToRegister() => context.goNamed('create-account');
  void _goToRecoveryAccount() => context.pushNamed('recovery');

  bool _isValidEmail(String email) {
    final regex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    return regex.hasMatch(email);
  }

  Future<void> _login() async {
    if (_isLoading) return;

    setState(() {
      _submitError = null;
      _emailError = _emailController.text.trim().isEmpty
          ? 'El correo es obligatorio'
          : !_isValidEmail(_emailController.text.trim())
              ? 'Correo inválido'
              : null;

      _passwordError = _passwordController.text.isEmpty
          ? 'La contraseña es obligatoria'
          : _passwordController.text.length < 6
              ? 'Debe tener al menos 6 caracteres'
              : null;
    });

    if (_emailError != null || _passwordError != null) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final loginModel = LoginModel(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      context.read<AuthBloc>().add(LoginRequested(loginModel: loginModel));
    } catch (_) {
      setState(() {
        _isLoading = false;
        _submitError = 'No pudimos continuar. Intenta de nuevo.';
      });
    }
  }

  Future<void> _loginWithGoogle() async {
    if (_isLoading) return;
    try {
      setState(() {
        _isLoading = true;
        _submitError = null;
      });

      const scopes = [
        'https://www.googleapis.com/auth/userinfo.email',
        'https://www.googleapis.com/auth/userinfo.profile',
        'openid',
      ];
      final googleSignIn = GoogleSignIn.instance;
      await googleSignIn.initialize(
        serverClientId:
            '746910990367-lmf3ajat3u3lmmkh52bqfptub12luc09.apps.googleusercontent.com',
      );

      final googleUser = await googleSignIn.authenticate(scopeHint: scopes);
      final googleAuthentication = googleUser.authentication;
      final idToken = googleAuthentication.idToken;

      if (idToken == null) {
        throw Exception('Google no devolvió idToken');
      }

      if (!mounted) return;
      context.read<AuthBloc>().add(LoginWithGoogleRequested(idToken: idToken));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _submitError = 'No pudimos continuar con Google. Intenta de nuevo.';
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) async {
        if (state is AuthSuccess) {
          try {
            await StorageUtils.setString('token', state.token);
            if (!context.mounted) return;

            final dio = context.read<DioClient>().dio;
            DeviceSessionService.ensureTokenRefreshListener(dio);
            context.read<ExperienceBloc>().add(
                  FetchExperienceEvent(state.token, forceRefresh: true),
                );

            final savedRole = await DeviceSessionService.getSavedRole();
            if (!context.mounted) return;
            final chosenRole = await showTekkoDeviceRoleSheet(
              context,
              initialRole: savedRole ?? TekkoDeviceRole.shared,
            );
            if (!context.mounted) return;

            final effectiveRole = chosenRole ?? savedRole;
            if (effectiveRole == TekkoDeviceRole.parent) {
              context.go('/adminHome');
            } else {
              context.goNamed('home');
            }
          } catch (_) {
            if (!mounted) return;
            setState(() {
              _isLoading = false;
              _submitError = 'No pudimos guardar tu sesión. Intenta de nuevo.';
            });
          }
        } else if (state is AuthFailure) {
          setState(() {
            _isLoading = false;
            _submitError = state.error;
          });
        }
      },
      child: TekkoAccountPage(
        title: '¡Qué bueno verte!',
        subtitle: 'Ingresa para volver a tus actividades y pictogramas.',
        onBack: _isLoading ? null : () => context.goNamed('welcome'),
        footer: TekkoAccountSwitchPill(
          prompt: '¿Todavía no tienes cuenta?',
          actionLabel: 'Crear cuenta familiar',
          onTap: _isLoading ? null : _goToRegister,
        ),
        children: [
          InputAccount(
            hintText: 'Correo electrónico',
            prefixIcon: Icons.mail_outline_rounded,
            inputController: _emailController,
            inputType: TextInputType.emailAddress,
            isPass: false,
            enabled: !_isLoading,
            autofillHints: const [AutofillHints.email],
            errorText: _emailError,
            onChanged: (_) {
              if (_emailError != null) setState(() => _emailError = null);
            },
          ),
          const SizedBox(height: 14),
          InputAccount(
            hintText: 'Contraseña',
            prefixIcon: Icons.lock_outline_rounded,
            inputController: _passwordController,
            inputType: TextInputType.visiblePassword,
            isPass: true,
            enabled: !_isLoading,
            autofillHints: const [AutofillHints.password],
            errorText: _passwordError,
            onChanged: (_) {
              if (_passwordError != null) setState(() => _passwordError = null);
            },
            onSubmitted: (_) => _login(),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _isLoading ? null : _goToRecoveryAccount,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.brandChocolateSoft,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              ),
              icon: const Icon(Icons.key_rounded, size: 16),
              label: const Text(
                '¿Olvidaste tu contraseña?',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          if (_submitError != null) ...[
            const SizedBox(height: 6),
            Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.dangerBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFE05246).withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 18,
                      color: Color(0xFFD63B2F),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _submitError!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFD63B2F),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          TekkoTactileButton(
            label: _isLoading ? 'Ingresando…' : 'Iniciar sesión',
            icon: Icons.login_rounded,
            variant: TekkoButtonVariant.coral,
            loading: _isLoading,
            onPressed: _login,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: _OrDivider(),
          ),
          GoogleButton(onPressed: _loginWithGoogle, loading: _isLoading),
        ],
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Divider(color: Color(0xFFE8C89E), thickness: 1.2),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'o ingresa con',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary.withValues(alpha: 0.85),
            ),
          ),
        ),
        const Expanded(
          child: Divider(color: Color(0xFFE8C89E), thickness: 1.2),
        ),
      ],
    );
  }
}
