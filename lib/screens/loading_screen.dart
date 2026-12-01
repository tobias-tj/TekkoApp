import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/components/account/tekko_wave_backgrounds.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/features/api/data/bloc/send_pin/send_pin_bloc.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  String _statusMessage = 'Preparando tu espacio familiar...';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _sendPinByEmail();
  }

  Future<void> _sendPinByEmail() async {
    setState(() {
      _errorMessage = null;
      _statusMessage = 'Enviando PIN de seguridad al correo...';
    });

    final token = await StorageUtils.getString('token');
    if (!mounted) return;

    if (token != null && token.isNotEmpty) {
      context.read<SendPinBloc>().add(SendPinRequested(token: token));
    } else {
      setState(() {
        _errorMessage = 'Tu sesión no está activa. Vuelve a iniciar sesión.';
      });
    }
  }

  void _goNext() {
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) context.go('/home');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: BlocListener<SendPinBloc, SendPinState>(
        listener: (context, state) {
          if (state is SendPinLoading) {
            setState(() {
              _errorMessage = null;
              _statusMessage = 'Validando datos familiares...';
            });
          } else if (state is SendPinSuccess) {
            setState(() {
              _errorMessage = null;
              _statusMessage = '¡Todo listo! Entrando a Tekko...';
            });
            TekkoTopNotice.success(context, state.message);
            _goNext();
          } else if (state is SendPinError) {
            setState(() {
              _errorMessage = state.error;
              _statusMessage = 'No pudimos enviar el PIN ahora';
            });
            TekkoTopNotice.warning(context, state.error);
          }
        },
        child: TekkoWelcomeHillBackground(
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'TEKKO',
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                          color: AppColors.brandChocolate,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Lottie.asset(
                        'assets/animations/dogChill.json',
                        width: 220,
                        height: 220,
                      ),
                      const SizedBox(height: 16),
                      if (_errorMessage == null) ...[
                        Lottie.asset(
                          'assets/animations/loadingFrame.json',
                          width: 84,
                          height: 84,
                        ),
                        const SizedBox(height: 8),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          child: Text(
                            _statusMessage,
                            key: ValueKey(_statusMessage),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ] else ...[
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandCream,
                          ),
                        ),
                        const SizedBox(height: 18),
                        TekkoTactileButton(
                          label: 'Reintentar envío de PIN',
                          icon: Icons.refresh_rounded,
                          variant: TekkoButtonVariant.gold,
                          onPressed: _sendPinByEmail,
                        ),
                        const SizedBox(height: 10),
                        TekkoTactileButton(
                          label: 'Continuar al Inicio',
                          variant: TekkoButtonVariant.cream,
                          onPressed: () => context.go('/home'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
