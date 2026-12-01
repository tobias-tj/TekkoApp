import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/home/kid_avatar_picker_sheet.dart';
import 'package:tekko/components/home/kid_experience_capsule.dart';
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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExperienceBloc, ExperienceState>(
      builder: (context, state) {
        int currentLevel = 1;
        int currentExp = 0;
        int expNextLevel = 40;

        if (state is ExperienceLoaded) {
          currentLevel = state.experience.level;
          currentExp = state.experience.exp;
          expNextLevel = state.experience.expNextlevel;
        }

        return CustomPaint(
          painter: _KidHomeWavePainter(),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Medallón táctil de avatar infantil
                  Semantics(
                    button: true,
                    label: 'Cambiar avatar',
                    child: Tooltip(
                      message: 'Cambiar avatar',
                      child: InkWell(
                        onTap: _openAvatarSelector,
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFBF5),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFFFCA7A),
                                  width: 2.5,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0xFF3A1A05),
                                    offset: Offset(0, 3),
                                  ),
                                ],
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
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFFDF85),
                                      Color(0xFFF5A623),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.brandChocolate,
                                    width: 1.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.auto_awesome_rounded,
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
                  const SizedBox(width: 10),
                  // Cápsula tierna de nivel y estrellitas XP
                  Expanded(
                    child: KidExperienceCapsule(
                      level: currentLevel,
                      currentExp: currentExp,
                      expNextLevel: expNextLevel,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Botón coral acolchado a Favoritos
                  Semantics(
                    button: true,
                    label: 'Ir a Favoritos',
                    child: Tooltip(
                      message: 'Favoritos',
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => context.push('/favorites'),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xFFFF866E),
                                  Color(0xFFEC5A42),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0xFFB53724),
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.favorite_rounded,
                              color: Colors.white,
                              size: 25,
                            ),
                          ),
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

class _KidHomeWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shadowPath = _buildWavePath(w, h, yOffset: 5);
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = AppColors.brandChocolate.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    final ribbonPath = _buildWavePath(w, h, yOffset: 5);
    canvas.drawPath(
      ribbonPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0xFFF5A623),
            Color(0xFFFFBF78),
            Color(0xFFF06449),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    final mainPath = _buildWavePath(w, h);
    canvas.drawPath(
      mainPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF6E3711),
            AppColors.brandChocolate,
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    canvas.save();
    canvas.clipPath(mainPath);
    final glowPaint = Paint()
      ..color = AppColors.brandOrange.withValues(alpha: 0.10);
    canvas.drawCircle(Offset(w * 0.86, h * 0.16), w * 0.24, glowPaint);
    canvas.drawCircle(Offset(w * 0.12, h * 0.28), w * 0.16, glowPaint);
    canvas.restore();
  }

  Path _buildWavePath(double w, double h, {double yOffset = 0}) {
    final curveTop = h - 15 + yOffset;
    final path = Path()..lineTo(0, curveTop);
    path.cubicTo(
      w * 0.28,
      h + 5 + yOffset,
      w * 0.68,
      h - 22 + yOffset,
      w,
      curveTop + 2,
    );
    path.lineTo(w, 0);
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
