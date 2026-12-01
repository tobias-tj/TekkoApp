import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

/// Cápsula tierna y táctil para mostrar el Nivel y las estrellitas de
/// experiencia (XP) del niño o niña, con barra dorada tipo miel en 3D y
/// estrella animada suave.
class KidExperienceCapsule extends StatefulWidget {
  final int level;
  final int currentExp;
  final int expNextLevel;
  final bool compact;

  const KidExperienceCapsule({
    super.key,
    required this.level,
    required this.currentExp,
    required this.expNextLevel,
    this.compact = false,
  });

  @override
  State<KidExperienceCapsule> createState() => _KidExperienceCapsuleState();
}

class _KidExperienceCapsuleState extends State<KidExperienceCapsule>
    with SingleTickerProviderStateMixin {
  late final AnimationController _starController;
  late final Animation<double> _starScale;

  @override
  void initState() {
    super.initState();
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _starScale = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _starController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _starController.dispose();
    super.dispose();
  }

  double get _progressFactor {
    if (widget.expNextLevel <= 0) return 1.0;
    final total = widget.currentExp + widget.expNextLevel;
    if (total <= 0) return 0.08;
    return (widget.currentExp / total).clamp(0.08, 1.0);
  }

  String get _friendlyProgressHint {
    if (widget.expNextLevel <= 0) {
      return '¡Súper estrella de Tekko!';
    }
    if (widget.expNextLevel == 1) {
      return '¡Falta 1 estrellita para Nivel ${widget.level + 1}!';
    }
    return 'Faltan ${widget.expNextLevel} estrellitas para Nivel ${widget.level + 1}';
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final starIcon = Image.asset(
      'assets/images/iconStar.png',
      width: widget.compact ? 18 : 20,
      height: widget.compact ? 18 : 20,
      fit: BoxFit.contain,
    );

    return Semantics(
      label:
          'Nivel ${widget.level}, ${widget.currentExp} puntos de experiencia. $_friendlyProgressHint',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: widget.compact ? 10 : 12,
          vertical: widget.compact ? 7 : 8,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF421E06).withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.brandOrange.withValues(alpha: 0.45),
            width: 1.3,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // Medallita dorada de nivel
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFDF85), Color(0xFFF5A623)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xFFD08312),
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.workspace_premium_rounded,
                        size: 14,
                        color: AppColors.brandChocolate,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Nivel ${widget.level}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                          color: AppColors.brandChocolate,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                // Contador tierno de estrellitas XP
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    reduceMotion
                        ? starIcon
                        : ScaleTransition(
                            scale: _starScale,
                            child: starIcon,
                          ),
                    const SizedBox(width: 5),
                    Text(
                      '${widget.currentExp} XP',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFFE49E),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 7),
            // Barra de miel 3D con brillo superior
            Container(
              height: 12,
              width: double.infinity,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.28),
                borderRadius: BorderRadius.circular(999),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final fillWidth = constraints.maxWidth * _progressFactor;
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 380),
                      curve: Curves.easeOutCubic,
                      width: fillWidth,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFFFE58F),
                            Color(0xFFFFB948),
                            Color(0xFFF07B3F),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          height: 3,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (!widget.compact) ...[
              const SizedBox(height: 4),
              Text(
                _friendlyProgressHint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFFFDFB3),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
