import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:tekko/components/account/tekko_account_switch_pill.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/components/google_button.dart';
import 'package:tekko/components/input_account.dart';
import 'package:tekko/components/tekko_account_page.dart';
import 'package:tekko/features/api/data/bloc/auth_bloc.dart';
import 'package:tekko/features/api/data/models/auth_model.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class RegisterAccount extends StatefulWidget {
  const RegisterAccount({
    super.key,
    required this.childName,
    required this.childAge,
  });

  final String childName;
  final int childAge;

  @override
  State<RegisterAccount> createState() => _RegisterAccountState();
}

class _RegisterAccountState extends State<RegisterAccount> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  String? _submitError;

  String? _nameError;
  String? _emailError;
  String? _passwordError;

  void _goToLogin() => context.goNamed('login');

  bool _isValidEmail(String email) {
    final regex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    return regex.hasMatch(email);
  }

  Future<void> _register() async {
    if (_isLoading) return;

    setState(() {
      _nameError = _nameController.text.trim().isEmpty
          ? 'El nombre es obligatorio'
          : null;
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

    if (_nameError != null || _emailError != null || _passwordError != null) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final authModel = AuthModel(
        fullNameParent: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        nameKid: widget.childName,
        ageKid: widget.childAge,
      );

      context.read<AuthBloc>().add(RegisterRequested(authModel: authModel));
    } catch (_) {
      setState(() {
        _isLoading = false;
        _submitError = 'No pudimos continuar. Intenta de nuevo.';
      });
    }
  }

  Future<void> _registerWithGoogle() async {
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
      context.read<AuthBloc>().add(
            RegisterWithGoogleRequested(idToken: idToken),
          );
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
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ageLabel = widget.childAge == 1 ? '1 año' : '${widget.childAge} años';

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) async {
        if (state is AuthSuccess) {
          try {
            await StorageUtils.setString('token', state.token);
            if (!context.mounted) return;
            context.goNamed('loading');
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
        title: 'Crear cuenta familiar',
        subtitle:
            'Completa los datos del adulto que acompañará a ${widget.childName}.',
        badge: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.brandOrange.withValues(alpha: 0.30),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.child_care_rounded,
                size: 16,
                color: AppColors.brandChocolate,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Perfil infantil: ${widget.childName} · $ageLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandChocolate,
                  ),
                ),
              ),
            ],
          ),
        ),
        onBack: _isLoading ? null : () => context.pop(),
        footer: TekkoAccountSwitchPill(
          prompt: '¿Ya tienes una cuenta?',
          actionLabel: 'Iniciar sesión',
          onTap: _isLoading ? null : _goToLogin,
        ),
        children: [
          InputAccount(
            hintText: 'Nombre completo del adulto',
            prefixIcon: Icons.person_outline_rounded,
            inputController: _nameController,
            inputType: TextInputType.name,
            isPass: false,
            enabled: !_isLoading,
            autofillHints: const [AutofillHints.name],
            errorText: _nameError,
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
          ),
          const SizedBox(height: 12),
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
          const SizedBox(height: 12),
          InputAccount(
            hintText: 'Contraseña',
            prefixIcon: Icons.lock_outline_rounded,
            inputController: _passwordController,
            inputType: TextInputType.visiblePassword,
            isPass: true,
            enabled: !_isLoading,
            autofillHints: const [AutofillHints.newPassword],
            errorText: _passwordError,
            onChanged: (_) {
              if (_passwordError != null) setState(() => _passwordError = null);
            },
            onSubmitted: (_) => _register(),
          ),
          if (_submitError != null) ...[
            const SizedBox(height: 12),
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
          const SizedBox(height: 18),
          TekkoTactileButton(
            label: _isLoading ? 'Creando cuenta…' : 'Crear cuenta',
            icon: Icons.favorite_rounded,
            variant: TekkoButtonVariant.coral,
            loading: _isLoading,
            onPressed: _register,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: _RegisterOrDivider(),
          ),
          GoogleButton(onPressed: _registerWithGoogle, loading: _isLoading),
        ],
      ),
    );
  }
}

class _RegisterOrDivider extends StatelessWidget {
  const _RegisterOrDivider();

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
            'o regístrate con',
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
