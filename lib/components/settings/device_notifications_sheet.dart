import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/features/api/data/models/device_registration_models.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';
import 'package:tekko/features/core/network/dio_client.dart';
import 'package:tekko/features/services/device_session_service.dart';
import 'package:tekko/styles/app_colors.dart';

/// Hoja de configuración adulta para cambiar el rol de este dispositivo y
/// ajustar qué notificaciones push recibe (`PUT /api/devices/preferences`).
Future<DeviceNotificationPreferences?> showDeviceNotificationsSheet(
  BuildContext context,
) async {
  final current = await DeviceSessionService.getSavedPreferences();
  if (!context.mounted) return null;

  return showModalBottomSheet<DeviceNotificationPreferences>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _DeviceNotificationsSheetBody(initial: current),
  );
}

class _DeviceNotificationsSheetBody extends StatefulWidget {
  final DeviceNotificationPreferences initial;

  const _DeviceNotificationsSheetBody({required this.initial});

  @override
  State<_DeviceNotificationsSheetBody> createState() =>
      _DeviceNotificationsSheetBodyState();
}

class _DeviceNotificationsSheetBodyState
    extends State<_DeviceNotificationsSheetBody> {
  late DeviceNotificationPreferences _prefs;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _prefs = widget.initial;
  }

  void _selectRole(TekkoDeviceRole role) {
    setState(() {
      _prefs = DeviceNotificationPreferences.defaultsForRole(role);
    });
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final dio = context.read<DioClient>().dio;
      await DeviceSessionService.updatePreferences(
        dio: dio,
        preferences: _prefs,
        ensurePermission: true,
      );
      if (!mounted) return;
      TekkoTopNotice.success(
        context,
        'Preferencias de avisos guardadas para este dispositivo.',
      );
      Navigator.of(context).pop(_prefs);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      TekkoTopNotice.error(
        context,
        AppErrorMapper.messageFrom(
          e,
          fallback: 'No pudimos guardar las preferencias de aviso.',
        ),
      );
    }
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
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5C090),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Avisos en este dispositivo',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Elige quién usa este teléfono/tablet y qué avisos push deseas recibir.',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Uso del dispositivo',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandChocolateSoft,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: TekkoDeviceRole.values.map((role) {
                  final selected = _prefs.deviceRole == role;
                  final shortLabel = switch (role) {
                    TekkoDeviceRole.child => 'Niño / niña',
                    TekkoDeviceRole.parent => 'Mamá / papá',
                    TekkoDeviceRole.shared => 'Compartido',
                  };
                  return ChoiceChip(
                    label: Text(shortLabel),
                    selected: selected,
                    onSelected: _isSaving ? null : (_) => _selectRole(role),
                    selectedColor: AppColors.brandChocolate,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                    showCheckmark: false,
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: AppColors.brandChocolate,
                title: const Text(
                  'Nuevas actividades',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: const Text(
                  'Avisar al crear actividades para hoy.',
                  style: TextStyle(fontSize: 12.5),
                ),
                value: _prefs.notifyActivities,
                onChanged: _isSaving
                    ? null
                    : (val) => setState(
                          () => _prefs = _prefs.copyWith(notifyActivities: val),
                        ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: AppColors.brandChocolate,
                title: const Text(
                  'Nuevas tareas matemáticas',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: const Text(
                  'Avisar cuando se asigne un nuevo reto numérico.',
                  style: TextStyle(fontSize: 12.5),
                ),
                value: _prefs.notifyTasks,
                onChanged: _isSaving
                    ? null
                    : (val) => setState(
                          () => _prefs = _prefs.copyWith(notifyTasks: val),
                        ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: AppColors.brandChocolate,
                title: const Text(
                  'Logros y tareas completadas',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: const Text(
                  'Avisar al adulto cuando se complete una actividad o nivel.',
                  style: TextStyle(fontSize: 12.5),
                ),
                value: _prefs.notifyCompletions,
                onChanged: _isSaving
                    ? null
                    : (val) => setState(
                          () => _prefs =
                              _prefs.copyWith(notifyCompletions: val),
                        ),
              ),
              const SizedBox(height: 16),
              TekkoTactileButton(
                label: _isSaving ? 'Guardando…' : 'Guardar configuración',
                icon: Icons.check_circle_rounded,
                variant: TekkoButtonVariant.coral,
                loading: _isSaving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
