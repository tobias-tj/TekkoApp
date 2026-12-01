import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/common/tekko_kid_scenery_background.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/components/home/kid_avatar_picker_sheet.dart';
import 'package:tekko/components/profile_icon_manager.dart';
import 'package:tekko/components/settings/settings_group_card.dart';
import 'package:tekko/components/settings/settings_profile_header_card.dart';
import 'package:tekko/features/api/data/bloc/setting/setting_bloc.dart';
import 'package:tekko/features/api/data/models/details_profile_dto.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  String _selectedIcon = 'assets/images/iconProfile.png';
  DetailsProfileDto? _cachedProfile;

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
      TekkoTopNotice.error(context, 'No pudimos cargar tus datos.');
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
              _cachedProfile = state.detailsProfileDto;
            });
          } else if (state is SettingError) {
            TekkoTopNotice.warning(context, state.message);
          }
        },
        child: TekkoKidSceneryBackground(
          child: Column(
            children: [
              const TekkoHeaderBar(
                title: 'Mis Ajustes',
                subtitle: 'Personaliza tu compañero y modo familiar',
                showMascotBadge: true,
              ),
              Expanded(
                child: BlocBuilder<SettingBloc, SettingState>(
                  builder: (context, state) {
                    final profile = state is SettingProfileSuccess
                        ? state.detailsProfileDto
                        : _cachedProfile;

                    final childName = profile?.childName ?? 'Mi Perfil';
                    final subtitle = profile != null
                        ? '${profile.age} años · Explorador Tekko'
                        : 'Toca tu foto para elegir compañero';
                    final parentEmail = profile?.email;

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
                      children: [
                        SettingsProfileHeaderCard(
                          avatarAsset: _selectedIcon,
                          primaryName: childName,
                          secondaryLine: subtitle,
                          onChangeAvatar: _changeAvatar,
                          isLoading: state is SettingLoading && profile == null,
                        ),
                        SettingsGroupCard(
                          title: 'Personalización',
                          children: [
                            SettingsActionTile(
                              icon: Icons.face_retouching_natural_rounded,
                              title: 'Cambiar compañero',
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
                              subtitle: parentEmail == null
                                  ? 'Toca para reintentar cargar el acceso con PIN'
                                  : 'Requiere el PIN de mamá, papá o tutor',
                              onTap: parentEmail == null
                                  ? _getSettingData
                                  : () => context.pushNamed(
                                        'parentModePin',
                                        extra: parentEmail,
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
      ),
    );
  }
}
