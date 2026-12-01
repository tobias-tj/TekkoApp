import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/features/api/data/models/device_registration_models.dart';
import 'package:tekko/features/core/network/dio_client.dart';
import 'package:tekko/features/services/device_session_service.dart';
import 'package:tekko/styles/app_colors.dart';

/// Selector amigable para preguntar quién usará este teléfono o tablet y
/// registrar el rol + token FCM en el backend de Tekko.
Future<TekkoDeviceRole?> showTekkoDeviceRoleSheet(
  BuildContext context, {
  TekkoDeviceRole initialRole = TekkoDeviceRole.shared,
}) {
  return showModalBottomSheet<TekkoDeviceRole>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: Colors.transparent,
    builder: (_) => _DeviceRoleSheetContent(initialRole: initialRole),
  );
}

class _DeviceRoleSheetContent extends StatefulWidget {
  final TekkoDeviceRole initialRole;

  const _DeviceRoleSheetContent({required this.initialRole});

  @override
  State<_DeviceRoleSheetContent> createState() =>
      _DeviceRoleSheetContentState();
}

class _DeviceRoleSheetContentState extends State<_DeviceRoleSheetContent> {
  late TekkoDeviceRole _selectedRole;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
  }

  Future<void> _confirmSelection() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final Dio dio = context.read<DioClient>().dio;
    final synced = await DeviceSessionService.saveRoleAndRegisterDevice(
      dio: dio,
      role: _selectedRole,
      requestNotificationPermission: true,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (!synced) {
      TekkoTopNotice.info(
        context,
        'Configuramos este dispositivo. Si activas permisos de aviso, te llegarán al instante.',
      );
    }

    Navigator.of(context).pop(_selectedRole);
  }

  Future<void> _skipForNow() async {
    if (_isSaving) return;
    await DeviceSessionService.markDeviceRolePrompted();
    if (!mounted) return;
    Navigator.of(context).pop(null);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFFFBF5),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        border: Border(
          top: BorderSide(color: Color(0xFFE7C294), width: 2.2),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5C090),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFECC4),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFE8B065),
                        width: 2,
                      ),
                    ),
                    child: Image.asset(
                      'assets/images/tekko_wink.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '¿Quién usará este dispositivo?',
                          style: TextStyle(
                            fontSize: 18.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Así Tekko envía cada aviso al teléfono correcto.',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _RoleOptionTile(
                role: TekkoDeviceRole.child,
                icon: Icons.child_care_rounded,
                badgeText: 'Modo Niño',
                selected: _selectedRole == TekkoDeviceRole.child,
                onTap: () =>
                    setState(() => _selectedRole = TekkoDeviceRole.child),
              ),
              const SizedBox(height: 10),
              _RoleOptionTile(
                role: TekkoDeviceRole.parent,
                icon: Icons.family_restroom_rounded,
                badgeText: 'Panel Familiar',
                selected: _selectedRole == TekkoDeviceRole.parent,
                onTap: () =>
                    setState(() => _selectedRole = TekkoDeviceRole.parent),
              ),
              const SizedBox(height: 10),
              _RoleOptionTile(
                role: TekkoDeviceRole.shared,
                icon: Icons.devices_other_rounded,
                badgeText: 'Ambos',
                selected: _selectedRole == TekkoDeviceRole.shared,
                onTap: () =>
                    setState(() => _selectedRole = TekkoDeviceRole.shared),
              ),
              const SizedBox(height: 18),
              TekkoTactileButton(
                label: _isSaving ? 'Guardando…' : 'Confirmar y activar avisos',
                icon: Icons.notifications_active_rounded,
                variant: TekkoButtonVariant.coral,
                loading: _isSaving,
                onPressed: _confirmSelection,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _isSaving ? null : _skipForNow,
                child: const Text(
                  'Decidir más tarde en Ajustes',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleOptionTile extends StatelessWidget {
  final TekkoDeviceRole role;
  final IconData icon;
  final String badgeText;
  final bool selected;
  final VoidCallback onTap;

  const _RoleOptionTile({
    required this.role,
    required this.icon,
    required this.badgeText,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: '${role.title}. ${role.description}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFFFF1D6) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected
                    ? const Color(0xFFF5A623)
                    : const Color(0xFFE7C294),
                width: selected ? 2.2 : 1.4,
              ),
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: Color(0xFFD59B43),
                        offset: Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.brandChocolate
                        : const Color(0xFFFFF1D6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    icon,
                    color: selected
                        ? AppColors.brandOrange
                        : AppColors.brandChocolate,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              role.title,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.brandChocolate
                                  : const Color(0xFFFFEBC2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              badgeText,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: selected
                                    ? Colors.white
                                    : AppColors.brandChocolate,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        role.description,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected
                      ? AppColors.brandChocolate
                      : AppColors.borderSoft,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
