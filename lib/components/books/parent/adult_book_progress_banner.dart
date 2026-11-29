import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

class AdultBookProgressBanner extends StatelessWidget {
  final int level;
  final int exp;
  final int missingExp;
  final VoidCallback onInfoTap;

  const AdultBookProgressBanner({
    super.key,
    required this.level,
    required this.exp,
    required this.missingExp,
    required this.onInfoTap,
  });

  @override
  Widget build(BuildContext context) {
    final totalNeeded = exp + missingExp;
    final progress = totalNeeded <= 0 ? 1.0 : (exp / totalNeeded).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderSoft, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.brandOrange.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Nivel $level',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  missingExp > 0
                      ? 'Faltan $missingExp XP para Nivel ${level + 1}'
                      : 'Nivel actual completado ($exp XP)',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              IconButton(
                tooltip: '¿Cómo subir de nivel?',
                onPressed: onInfoTap,
                icon: const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.brandChocolate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: AppColors.surfaceMuted,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.brandChocolate,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
