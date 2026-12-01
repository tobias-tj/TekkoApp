import 'package:flutter/material.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/features/api/data/models/activity_kid_dto.dart';
import 'package:tekko/features/core/utils/format_date.dart';
import 'package:tekko/styles/app_colors.dart';

class KidAgendaItemCard extends StatelessWidget {
  final ActivityKidDto activity;
  final VoidCallback onComplete;
  final VoidCallback onViewDetails;
  final bool isUpdating;
  final bool isBusy;

  const KidAgendaItemCard({
    super.key,
    required this.activity,
    required this.onComplete,
    required this.onViewDetails,
    this.isUpdating = false,
    this.isBusy = false,
  });

  bool get _isCompleted => activity.status == 'COMPLETED';

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isCompleted
            ? const Color(0xFFF5ECD9)
            : const Color(0xFFFFFBF5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _isCompleted
              ? const Color(0xFFB7DDBF)
              : const Color(0xFFE7C294),
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: _isCompleted
                ? const Color(0xFF9AC8A5)
                : const Color(0xFFE0B27B),
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _isCompleted
                      ? AppColors.successBg
                      : const Color(0xFFFFECC4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _isCompleted
                      ? Icons.celebration_rounded
                      : Icons.star_rounded,
                  color: _isCompleted
                      ? AppColors.successGreen
                      : const Color(0xFFE08C14),
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity.titleActivity,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: _isCompleted
                            ? AppColors.textSecondary
                            : AppColors.textPrimary,
                        decoration: _isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 15,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${formatDatePretty(activity.startActivityTime)} · Hasta ${formatDatePretty(activity.expirationActivityTime)}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Insignia tierna de estrellitas XP
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  gradient: _isCompleted
                      ? null
                      : const LinearGradient(
                          colors: [Color(0xFFFFE492), Color(0xFFF7B441)],
                        ),
                  color: _isCompleted ? AppColors.successBg : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/images/iconStar.png',
                      width: 14,
                      height: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+${activity.experienceActivity} XP',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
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
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: _isCompleted
                    ? Container(
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.successBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.successGreen.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 20,
                              color: AppColors.successGreen,
                            ),
                            SizedBox(width: 6),
                            Text(
                              '¡Misión cumplida!',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: AppColors.successGreen,
                              ),
                            ),
                          ],
                        ),
                      )
                    : TekkoTactileButton(
                        label: isUpdating ? 'Guardando…' : '¡Completar!',
                        icon: Icons.check_circle_rounded,
                        variant: TekkoButtonVariant.coral,
                        loading: isUpdating,
                        onPressed:
                            (isUpdating || isBusy) ? null : onComplete,
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: TekkoTactileButton(
                  label: 'Detalle',
                  variant: TekkoButtonVariant.cream,
                  onPressed: onViewDetails,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
