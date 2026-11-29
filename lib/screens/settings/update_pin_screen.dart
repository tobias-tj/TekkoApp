import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tekko/components/admin/forms/tekko_form_section_card.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/features/api/data/bloc/setting/setting_bloc.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class UpdatePinScreen extends StatefulWidget {
  const UpdatePinScreen({super.key});

  @override
  State<UpdatePinScreen> createState() => _UpdatePinScreenState();
}

class _UpdatePinScreenState extends State<UpdatePinScreen> {
  final TextEditingController _currentPinController = TextEditingController();
  final TextEditingController _newPinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();

  bool _isLoading = false;
  bool _showCurrentPin = false;
  bool _showNewPin = false;
  bool _showConfirmPin = false;

  @override
  void dispose() {
    _currentPinController.dispose();
    _newPinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _updatePin() async {
    if (_isLoading) return;

    final currentPin = _currentPinController.text.trim();
    final newPin = _newPinController.text.trim();
    final confirmPin = _confirmPinController.text.trim();

    if (currentPin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa tu PIN actual'),
          backgroundColor: AppColors.warningAmber,
        ),
      );
      return;
    }

    if (newPin.length < 4 || newPin.length > 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El nuevo PIN debe tener entre 4 y 8 caracteres'),
          backgroundColor: AppColors.warningAmber,
        ),
      );
      return;
    }

    if (newPin != confirmPin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La confirmación no coincide con el nuevo PIN'),
          backgroundColor: AppColors.dangerRed,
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

    context.read<SettingBloc>().add(
          SettingUpdatePinTokenRequested(
            token: token,
            pinToken: confirmPin,
            oldToken: currentPin,
          ),
        );
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed('adminSettings');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingBloc, SettingState>(
      listener: (context, state) {
        if (state is SettingUpdatePinTokenSuccess) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.successGreen,
            ),
          );
          _handleBack();
        } else if (state is SettingError) {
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
            TekkoHeaderBar(
              title: 'Cambiar PIN',
              subtitle: 'Protege el acceso al Modo Adulto',
              showBack: true,
              onBack: _handleBack,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                child: Column(
                  children: [
                    TekkoFormSectionCard(
                      icon: HugeIcons.strokeRoundedBlocked,
                      title: 'PIN actual',
                      child: _PinField(
                        controller: _currentPinController,
                        hint: 'Ingresa tu PIN actual',
                        visible: _showCurrentPin,
                        onToggleVisible: () => setState(
                          () => _showCurrentPin = !_showCurrentPin,
                        ),
                      ),
                    ),
                    TekkoFormSectionCard(
                      icon: HugeIcons.strokeRoundedCircleLockCheck01,
                      title: 'Nuevo PIN',
                      helperText: 'Entre 4 y 8 caracteres',
                      child: _PinField(
                        controller: _newPinController,
                        hint: 'Escribe el nuevo PIN',
                        visible: _showNewPin,
                        onToggleVisible: () => setState(
                          () => _showNewPin = !_showNewPin,
                        ),
                      ),
                    ),
                    TekkoFormSectionCard(
                      icon: HugeIcons.strokeRoundedCircleLockCheck01,
                      title: 'Confirmar nuevo PIN',
                      child: _PinField(
                        controller: _confirmPinController,
                        hint: 'Repite el nuevo PIN',
                        visible: _showConfirmPin,
                        onToggleVisible: () => setState(
                          () => _showConfirmPin = !_showConfirmPin,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SafeArea(
                      top: false,
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _updatePin,
                          icon: _isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save_rounded),
                          label: Text(
                            _isLoading ? 'Actualizando...' : 'Actualizar PIN',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool visible;
  final VoidCallback onToggleVisible;

  const _PinField({
    required this.controller,
    required this.hint,
    required this.visible,
    required this.onToggleVisible,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: !visible,
      maxLength: 8,
      decoration: InputDecoration(
        hintText: hint,
        counterText: '',
        suffixIcon: IconButton(
          icon: Icon(
            visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          ),
          onPressed: onToggleVisible,
        ),
      ),
    );
  }
}
