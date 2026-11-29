import 'package:flutter/material.dart';
import 'package:tekko/features/api/data/models/activity_kid_dto.dart';
import 'package:tekko/features/core/utils/format_date.dart';
import 'package:tekko/styles/app_colors.dart';

class KidAgendaItemCard extends StatelessWidget {
  final ActivityKidDto activity;
  final VoidCallback onComplete;
  final VoidCallback onViewDetails;

  const KidAgendaItemCard({
    super.key,
    required this.activity,
    required this.onComplete,
    required this.onViewDetails,
  });

  bool get _isCompleted => activity.status == 'COMPLETED';

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isCompleted ? AppColors.surfaceMuted : AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _isCompleted
              ? AppColors.borderSoft.withValues(alpha: 0.7)
              : AppColors.borderSoft,
          width: 1.3,
        ),
        boxShadow: _isCompleted
            ? null
            : [
                BoxShadow(
                  color: AppColors.brandChocolate.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  activity.titleActivity,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _isCompleted
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                    decoration: _isCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _isCompleted
                      ? AppColors.successBg
                      : AppColors.brandOrange.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isCompleted
                          ? Icons.check_circle_rounded
                          : Icons.emoji_events_rounded,
                      size: 16,
                      color: _isCompleted
                          ? AppColors.successGreen
                          : AppColors.brandChocolate,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+${activity.experienceActivity} XP',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: _isCompleted
                            ? AppColors.successGreen
                            : AppColors.brandChocolate,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 17,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${formatDatePretty(activity.startActivityTime)} · Hasta ${formatDatePretty(activity.expirationActivityTime)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _isCompleted
                    ? Container(
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.successBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 18,
                              color: AppColors.successGreen,
                            ),
                            SizedBox(width: 6),
                            Text(
                              '¡Completada!',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.successGreen,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ElevatedButton.icon(
                        onPressed: onComplete,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandChocolate,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text('Completar actividad'),
                      ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: onViewDetails,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Detalle'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
