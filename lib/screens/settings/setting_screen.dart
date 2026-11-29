import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/home/kid_avatar_picker_sheet.dart';
import 'package:tekko/components/profile_icon_manager.dart';
import 'package:tekko/components/settings/settings_group_card.dart';
import 'package:tekko/components/settings/settings_profile_header_card.dart';
import 'package:tekko/features/api/data/bloc/setting/setting_bloc.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  String _selectedIcon = 'assets/images/iconProfile.png';
  String? _parentEmail;

  @override
  void initState() {
    super.initState();
    _loadAvatar();
    _getSettingData();
  }

  Future<void> _loadAvatar() async {
    final icon = await ProfileIconManager.getSelectedIcon();
    if (!mounted) return;
    setState(() => _selectedIcon = icon);
  }

  Future<void> _changeAvatar() async {
    final chosen = await showKidAvatarPickerSheet(
      context: context,
      currentAvatar: _selectedIcon,
    );
    if (chosen == null || !mounted) return;
    await ProfileIconManager.saveSelectedIcon(chosen);
    if (!mounted) return;
    setState(() => _selectedIcon = chosen);
  }

  Future<void> _getSettingData() async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      context.read<SettingBloc>().add(SettingProfileRequested(token: token));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudieron cargar tus datos')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: BlocListener<SettingBloc, SettingState>(
        listener: (context, state) {
          if (state is SettingProfileSuccess) {
            setState(() {
              _parentEmail = state.detailsProfileDto.email;
            });
          }
        },
        child: Column(
          children: [
            const TekkoHeaderBar(
              title: 'Mis Ajustes',
              subtitle: 'Personaliza tu avatar y modo familiar',
            ),
            Expanded(
              child: BlocBuilder<SettingBloc, SettingState>(
                builder: (context, state) {
                  String childName = 'Mi Perfil';
                  String subtitle = 'Toca tu foto para cambiar avatar';

                  if (state is SettingProfileSuccess) {
                    childName = state.detailsProfileDto.childName;
                    subtitle = '${state.detailsProfileDto.age} años';
                    _parentEmail = state.detailsProfileDto.email;
                  }

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    children: [
                      SettingsProfileHeaderCard(
                        avatarAsset: _selectedIcon,
                        primaryName: childName,
                        secondaryLine: subtitle,
                        onChangeAvatar: _changeAvatar,
                        isLoading: state is SettingLoading,
                      ),
                      SettingsGroupCard(
                        title: 'Personalización',
                        children: [
                          SettingsActionTile(
                            icon: Icons.face_retouching_natural_rounded,
                            title: 'Cambiar avatar',
                            subtitle: 'Elige el personaje que te acompaña',
                            onTap: _changeAvatar,
                          ),
                        ],
                      ),
                      SettingsGroupCard(
                        title: 'Familia',
                        children: [
                          SettingsActionTile(
                            icon: Icons.lock_person_rounded,
                            title: 'Entrar a Modo Adulto',
                            subtitle: _parentEmail == null
                                ? 'Cargando acceso con PIN...'
                                : 'Requiere el PIN de mamá, papá o tutor',
                            onTap: _parentEmail == null
                                ? null
                                : () => context.pushNamed(
                                      'parentModePin',
                                      extra: _parentEmail,
                                    ),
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
