import 'package:flutter/material.dart';
import 'package:tekko/components/home/kid_experience_capsule.dart';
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

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF5),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE7C294), width: 1.8),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFE0B27B),
            offset: Offset(0, 4.5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF6A340F), AppColors.brandChocolate],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Expanded(
                  child: KidExperienceCapsule(
                    level: level,
                    currentExp: currentExp,
                    expNextLevel: nextLevelExp,
                  ),
                ),
                const SizedBox(width: 10),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onAssignTap,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFF866E), Color(0xFFEC5A42)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xFFB53724),
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_circle_rounded,
                            size: 19,
                            color: Colors.white,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Asignar',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MiniStatPill(
                  icon: Icons.pending_actions_rounded,
                  label: 'Pendientes hoy',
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
        borderRadius: BorderRadius.circular(16),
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
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            '$value',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}
