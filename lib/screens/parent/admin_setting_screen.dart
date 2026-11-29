import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/common/tekko_confirm_dialog.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/profile_icon_manager.dart';
import 'package:tekko/components/settings/settings_group_card.dart';
import 'package:tekko/components/settings/settings_profile_header_card.dart';
import 'package:tekko/features/api/data/bloc/setting/setting_bloc.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class AdminSettingScreen extends StatefulWidget {
  const AdminSettingScreen({super.key});

  @override
  State<AdminSettingScreen> createState() => _AdminSettingScreenState();
}

class _AdminSettingScreenState extends State<AdminSettingScreen> {
  String _selectedIcon = 'assets/images/iconProfile.png';

  @override
  void initState() {
    super.initState();
    _loadProfileIcon();
    _getSettingData();
  }

  Future<void> _loadProfileIcon() async {
    final icon = await ProfileIconManager.getSelectedIcon();
    if (!mounted) return;
    setState(() => _selectedIcon = icon);
  }

  Future<void> _getSettingData() async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      context.read<SettingBloc>().add(SettingProfileRequested(token: token));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo cargar el perfil')),
      );
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showTekkoConfirmDialog(
      context: context,
      title: '¿Cerrar sesión?',
      message: 'Saldrás de tu cuenta en este dispositivo.',
      confirmLabel: 'Cerrar sesión',
      icon: Icons.logout_rounded,
      isDestructive: true,
    );

    if (!confirmed || !mounted) return;
    await StorageUtils.clearStorage();
    if (!mounted) return;
    context.go('/welcome');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: BlocListener<SettingBloc, SettingState>(
        listener: (context, state) {
          if (state is SettingUpdateProfileSuccess ||
              state is SettingUpdatePinTokenSuccess) {
            _getSettingData();
          }
        },
        child: Column(
          children: [
            const TekkoHeaderBar(
              title: 'Ajustes Adultos',
              subtitle: 'Cuenta, familia e información',
            ),
            Expanded(
              child: BlocBuilder<SettingBloc, SettingState>(
                builder: (context, state) {
                  String parentName = 'Cuenta Familiar';
                  String email = '';

                  if (state is SettingProfileSuccess) {
                    parentName = state.detailsProfileDto.parentName;
                    email = state.detailsProfileDto.email;
                  }

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                    children: [
                      SettingsProfileHeaderCard(
                        avatarAsset: _selectedIcon,
                        primaryName: parentName,
                        secondaryLine: email,
                        isLoading: state is SettingLoading,
                      ),
                      SettingsGroupCard(
                        title: 'Cuenta',
                        children: [
                          SettingsActionTile(
                            icon: Icons.person_outline_rounded,
                            title: 'Editar perfil familiar',
                            subtitle: 'Nombres, edad y resumen de actividad',
                            onTap: () {
                              if (state is SettingProfileSuccess) {
                                context.pushNamed(
                                  'profileDetails',
                                  extra: state.detailsProfileDto,
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Cargando perfil...'),
                                  ),
                                );
                              }
                            },
                          ),
                          SettingsActionTile(
                            icon: Icons.pin_outlined,
                            title: 'Cambiar PIN de acceso',
                            subtitle: 'Actualiza la clave del Modo Adulto',
                            onTap: () => context.pushNamed('updatePin'),
                          ),
                          SettingsActionTile(
                            icon: Icons.logout_rounded,
                            title: 'Cerrar sesión',
                            isDestructive: true,
                            onTap: _confirmLogout,
                          ),
                        ],
                      ),
                      SettingsGroupCard(
                        title: 'Familia',
                        children: [
                          SettingsActionTile(
                            icon: Icons.child_care_rounded,
                            title: 'Volver a Modo Niño',
                            subtitle: 'Regresar al espacio infantil seguro',
                            onTap: () =>
                                context.pushReplacement('/splash?mode=homeUser'),
                          ),
                        ],
                      ),
                      SettingsGroupCard(
                        title: 'Acerca de',
                        children: [
                          SettingsActionTile(
                            icon: Icons.info_outline_rounded,
                            title: 'Sobre Tekko',
                            subtitle: 'Nuestro enfoque y cómo acompañamos',
                            onTap: () => context.pushNamed('moreInformation'),
                          ),
                          SettingsActionTile(
                            icon: Icons.auto_awesome_outlined,
                            title: 'Créditos y recursos',
                            subtitle: 'Reconocimientos y licencias abiertas',
                            onTap: () => context.pushNamed('creditInformation'),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
