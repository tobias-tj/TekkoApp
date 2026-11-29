import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

class AdultProgressSummaryCard extends StatelessWidget {
  final int level;
  final int currentExp;
  final int nextLevelExp;
  final int pendingToday;
  final int completedToday;
  final VoidCallback onAssignTap;

  const AdultProgressSummaryCard({
    super.key,
    required this.level,
    required this.currentExp,
    required this.nextLevelExp,
    required this.pendingToday,
    required this.completedToday,
    required this.onAssignTap,
  });

  double get _progress {
    if (nextLevelExp <= 0) return 1.0;
    final total = currentExp + nextLevelExp;
    if (total <= 0) return 0.0;
    return (currentExp / total).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderSoft, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandChocolate.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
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
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '$currentExp XP acumulados',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _progress,
                        minHeight: 8,
                        backgroundColor: AppColors.surfaceMuted,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.brandChocolate,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              ElevatedButton.icon(
                onPressed: onAssignTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandChocolate,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text('Asignar'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniStatPill(
                  icon: Icons.pending_actions_rounded,
                  label: 'Pendientes',
                  value: pendingToday,
                  accent: AppColors.warningAmber,
                  bg: AppColors.warningBg,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStatPill(
                  icon: Icons.check_circle_rounded,
                  label: 'Completadas',
                  value: completedToday,
                  accent: AppColors.successGreen,
                  bg: AppColors.successBg,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final Color accent;
  final Color bg;

  const _MiniStatPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            '$value',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}
