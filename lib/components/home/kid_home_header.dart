import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/home/kid_avatar_picker_sheet.dart';
import 'package:tekko/components/profile_icon_manager.dart';
import 'package:tekko/features/api/data/bloc/experience/experience_bloc.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class KidHomeHeader extends StatefulWidget {
  const KidHomeHeader({super.key});

  @override
  State<KidHomeHeader> createState() => _KidHomeHeaderState();
}

class _KidHomeHeaderState extends State<KidHomeHeader> {
  String _selectedIcon = 'assets/images/iconProfile.png';

  @override
  void initState() {
    super.initState();
    _loadProfileIcon();
    _getExperienceData();
  }

  Future<void> _loadProfileIcon() async {
    final icon = await ProfileIconManager.getSelectedIcon();
    if (!mounted) return;
    setState(() {
      _selectedIcon = icon;
    });
  }

  Future<void> _openAvatarSelector() async {
    final chosen = await showKidAvatarPickerSheet(
      context: context,
      currentAvatar: _selectedIcon,
    );
    if (chosen == null || !mounted) return;
    await ProfileIconManager.saveSelectedIcon(chosen);
    if (!mounted) return;
    setState(() {
      _selectedIcon = chosen;
    });
  }

  Future<void> _getExperienceData() async {
    final token = await StorageUtils.getString('token');
    if (!mounted || token == null) return;
    context.read<ExperienceBloc>().add(FetchExperienceEvent(token));
  }

  double _calculateProgressFactor(int exp, int expNextLevel) {
    if (expNextLevel <= 0) return 1.0;
    final total = exp + expNextLevel;
    if (total <= 0) return 0.0;
    return (exp / total).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExperienceBloc, ExperienceState>(
      builder: (context, state) {
        int currentLevel = 1;
        int currentExp = 0;
        int expNextLevel = 40;
        double progressFactor = 0.0;

        if (state is ExperienceLoaded) {
          currentLevel = state.experience.level;
          currentExp = state.experience.exp;
          expNextLevel = state.experience.expNextlevel;
          progressFactor = _calculateProgressFactor(currentExp, expNextLevel);
        }

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.brandChocolate,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.brandChocolate.withValues(alpha: 0.14),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: 'Cambiar avatar',
                    child: Tooltip(
                      message: 'Cambiar avatar',
                      child: InkWell(
                        onTap: _openAvatarSelector,
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceWarm,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.brandOrange,
                                  width: 2,
                                ),
                              ),
                              child: Image.asset(
                                _selectedIcon,
                                fit: BoxFit.contain,
                              ),
                            ),
                            Positioned(
                              right: -4,
                              bottom: -4,
                              child: Container(
                                width: 20,
                                height: 20,
                                decoration: const BoxDecoration(
                                  color: AppColors.brandOrange,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.edit_rounded,
                                  size: 12,
                                  color: AppColors.brandChocolate,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Nivel $currentLevel',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.brandOrange.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'assets/images/iconStar.png',
                                    width: 15,
                                    height: 15,
                                    fit: BoxFit.contain,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '$currentExp XP',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brandOrange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: progressFactor,
                            minHeight: 9,
                            backgroundColor: Colors.white.withValues(alpha: 0.22),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.brandOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Semantics(
                    button: true,
                    label: 'Ir a Favoritos',
                    child: Tooltip(
                      message: 'Favoritos',
                      child: IconButton(
                        onPressed: () => context.go('/favorites'),
                        style: IconButton.styleFrom(
                          backgroundColor:
                              AppColors.brandOrange.withValues(alpha: 0.2),
                          minimumSize: const Size(48, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(
                          Icons.favorite_rounded,
                          color: AppColors.brandOrange,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
