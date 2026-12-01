import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

/// Píldora inferior cálida para alternar entre Iniciar sesión y Crear cuenta,
/// rescatando el detalle clásico de las pantallas originales de Tekko.
class TekkoAccountSwitchPill extends StatelessWidget {
  final String prompt;
  final String actionLabel;
  final VoidCallback? onTap;

  const TekkoAccountSwitchPill({
    super.key,
    required this.prompt,
    required this.actionLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: AppColors.brandChocolate.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                Text(
                  prompt,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  actionLabel,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.brandChocolate,
                    color: AppColors.brandChocolate,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
