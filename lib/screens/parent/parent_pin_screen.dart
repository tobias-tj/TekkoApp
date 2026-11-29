import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/features/api/data/bloc/security_pin/security_pin_bloc.dart';
import 'package:tekko/features/api/data/models/security_model.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class ParentPinScreen extends StatefulWidget {
  final String email;
  const ParentPinScreen({super.key, required this.email});

  @override
  State<ParentPinScreen> createState() => _ParentPinScreenState();
}

class _ParentPinScreenState extends State<ParentPinScreen> {
  final TextEditingController _pinController = TextEditingController();
  bool _isLoading = false;
  bool _isResending = false;
  bool _obscurePin = true;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _accessParent() async {
    if (_isLoading) return;
    final pin = _pinController.text.trim();
    if (pin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa tu PIN de acceso'),
          backgroundColor: AppColors.warningAmber,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final token = await StorageUtils.getString('token');
    if (!mounted || token == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    context.read<SecurityPinBloc>().add(
          SecurityPinRequested(
            securityModel: SecurityModel(pin: pin, token: token),
          ),
        );
  }

  Future<void> _resendPin() async {
    if (_isResending) return;
    setState(() => _isResending = true);

    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;

      context.read<SecurityPinBloc>().add(
            SendSecurityPinRequested(token: token, email: widget.email),
          );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enviamos tu PIN al correo registrado'),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo reenviar el PIN en este momento'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    } finally {
      await Future.delayed(const Duration(seconds: 4));
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SecurityPinBloc, SecurityPinState>(
      listener: (context, state) {
        if (state is SecurityPinSuccess) {
          setState(() => _isLoading = false);
          context.goNamed('adminHome');
        } else if (state is SecurityPinError) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.dangerRed,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.brandCream,
        body: Column(
          children: [
            const TekkoHeaderBar(
              title: 'Modo Adulto',
              subtitle: 'Acceso protegido por PIN',
              showBack: true,
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 400),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWarm,
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: AppColors.borderSoft,
                        width: 1.4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              AppColors.brandChocolate.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: AppColors.brandOrange.withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.lock_person_rounded,
                            size: 30,
                            color: AppColors.brandChocolate,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Ingresa tu PIN',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Si es tu primer ingreso, revisa el correo con el que creaste la cuenta.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.35,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _pinController,
                          obscureText: _obscurePin,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 4,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText: '••••',
                            suffixIcon: IconButton(
                              tooltip: _obscurePin
                                  ? 'Mostrar PIN'
                                  : 'Ocultar PIN',
                              icon: Icon(
                                _obscurePin
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () =>
                                  setState(() => _obscurePin = !_obscurePin),
                            ),
                          ),
                          onSubmitted: (_) => _accessParent(),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _accessParent,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Ingresar al Panel'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          onPressed: _isResending ? null : _resendPin,
                          child: Text(
                            _isResending
                                ? 'Reenviando PIN...'
                                : '¿Olvidaste tu PIN? Reenviar al correo',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
