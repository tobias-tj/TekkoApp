import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

/// Cabecera protagonista con Tekko guiñando (`tekko_wink.png`),
/// marca `TEKKO` espaciada y medallón cálido sobre la onda chocolate.
class TekkoMascotHeroHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final Widget? trailing;

  const TekkoMascotHeroHeader({
    super.key,
    this.onBack,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 44,
          child: Row(
            children: [
              if (onBack != null)
                Semantics(
                  button: true,
                  label: 'Volver',
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: onBack,
                      borderRadius: BorderRadius.circular(14),
                      child: const SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.brandCream,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(width: 44),
              const Expanded(
                child: Text(
                  'T E K K O',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 3.5,
                    color: AppColors.brandOrange,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        offset: Offset(0, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              if (trailing != null)
                trailing!
              else
                const SizedBox(width: 44),
            ],
          ),
        ),
        const SizedBox(height: 6),
        // Medallón protagonista de Tekko que conecta la onda con la tarjeta
        Container(
          width: 84,
          height: 84,
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [
                Color(0xFFFFFDF9),
                Color(0xFFFDE5C0),
              ],
            ),
            border: Border.all(
              color: AppColors.brandOrange,
              width: 3,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Image.asset(
            'assets/images/tekko_wink.png',
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
        ),
      ],
    );
  }
}
