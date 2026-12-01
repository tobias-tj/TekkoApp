import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/components/input_account.dart';
import 'package:tekko/components/tekko_account_page.dart';
import 'package:tekko/features/api/data/bloc/recovery/recovery_bloc.dart';
import 'package:tekko/styles/app_colors.dart';

class RecoveryAccount extends StatefulWidget {
  const RecoveryAccount({super.key});

  @override
  State<RecoveryAccount> createState() => _RecoveryAccountState();
}

class _RecoveryAccountState extends State<RecoveryAccount> {
  final _emailController = TextEditingController();
  bool _isLoading = false;
  String? _error;
  String? _emailError;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed('login');
    }
  }

  void _recover() {
    if (_isLoading) return;
    final email = _emailController.text.trim();
    final isValid = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);
    setState(() {
      _error = null;
      _emailError = isValid ? null : 'Ingresa un correo electrónico válido.';
      _isLoading = isValid;
    });
    if (isValid) {
      FocusScope.of(context).unfocus();
      context.read<RecoveryBloc>().add(RecoveryRequested(email: email));
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RecoveryBloc, RecoveryState>(
      listener: (context, state) {
        if (state is RecoverySuccess) {
          TekkoTopNotice.success(context, state.message);
          _back();
        } else if (state is RecoveryError) {
          setState(() {
            _isLoading = false;
            _error = state.error;
          });
        }
      },
      child: TekkoAccountPage(
        title: 'Recuperar cuenta',
        subtitle:
            'Te enviaremos instrucciones al correo registrado para volver a entrar.',
        onBack: _isLoading ? null : _back,
        children: [
          InputAccount(
            hintText: 'Correo electrónico',
            prefixIcon: Icons.mail_outline_rounded,
            isPass: false,
            inputType: TextInputType.emailAddress,
            inputController: _emailController,
            autofillHints: const [AutofillHints.email],
            enabled: !_isLoading,
            errorText: _emailError,
            onChanged: (_) {
              if (_emailError != null) setState(() => _emailError = null);
            },
            onSubmitted: (_) => _recover(),
          ),
          if (_error != null) ...[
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
                        _error!,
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
            label: _isLoading ? 'Enviando…' : 'Enviar correo',
            icon: Icons.send_rounded,
            variant: TekkoButtonVariant.gold,
            loading: _isLoading,
            onPressed: _recover,
          ),
        ],
      ),
    );
  }
}
