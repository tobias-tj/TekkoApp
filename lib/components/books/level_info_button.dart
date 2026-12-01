import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/styles/app_colors.dart';

class LevelInfoButton extends StatelessWidget {
  final String btnTitle;

  const LevelInfoButton({
    super.key,
    required this.btnTitle,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Cómo subir de nivel. Actual: $btnTitle',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showLevelInfoModal(context),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFE188), Color(0xFFF5A623)],
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xFFBF740B),
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/iconStar.png',
                  width: 18,
                  height: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  btnTitle,
                  style: const TextStyle(
                    color: AppColors.brandChocolate,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.help_rounded,
                  size: 15,
                  color: AppColors.brandChocolate,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLevelInfoModal(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380),
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF5),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFE7C294), width: 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xFFD9A86F),
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Lottie.asset(
                  'assets/animations/starWining.json',
                  width: 110,
                  height: 110,
                  repeat: true,
                ),
                const SizedBox(height: 6),
                const Text(
                  '¿Cómo consigo más cuentos?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Completa tus actividades del día y retos matemáticos junto a tu familia para ganar estrellitas XP y abrir niveles nuevos.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                TekkoTactileButton(
                  label: '¡Super, entendido!',
                  icon: Icons.thumb_up_alt_rounded,
                  variant: TekkoButtonVariant.coral,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
