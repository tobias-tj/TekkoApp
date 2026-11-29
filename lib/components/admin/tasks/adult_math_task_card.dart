import 'package:flutter/material.dart';
import 'package:tekko/features/api/data/models/get_task_dto.dart';
import 'package:tekko/styles/app_colors.dart';
import 'package:tekko/utils/get_operation_symbol.dart';

class AdultMathTaskCard extends StatelessWidget {
  final Tasks task;

  const AdultMathTaskCard({
    super.key,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = task.iscompleted;
    final isCorrect = isCompleted && task.childanswer == task.correctanswer;
    final symbol = getOperationSymbol(task.operation);

    final Color badgeColor;
    final Color badgeBg;
    final IconData badgeIcon;
    final String badgeText;

    if (!isCompleted) {
      badgeColor = AppColors.warningAmber;
      badgeBg = AppColors.warningBg;
      badgeIcon = Icons.schedule_rounded;
      badgeText = 'Pendiente';
    } else if (isCorrect) {
      badgeColor = AppColors.successGreen;
      badgeBg = AppColors.successBg;
      badgeIcon = Icons.check_circle_rounded;
      badgeText = 'Correcta';
    } else {
      badgeColor = AppColors.dangerRed;
      badgeBg = AppColors.dangerBg;
      badgeIcon = Icons.info_outline_rounded;
      badgeText = 'Por reforzar';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSoft, width: 1.3),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandChocolate.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tarea #${task.taskid}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badgeIcon, size: 14, color: badgeColor),
                    const SizedBox(width: 4),
                    Text(
                      badgeText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: badgeColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.brandOrange.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${task.number1} $symbol ${task.number2}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Esperada: ${task.correctanswer}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (task.childanswer != null) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.edit_note_rounded,
                  size: 18,
                  color: AppColors.brandChocolateSoft,
                ),
                const SizedBox(width: 6),
                Text(
                  'Respuesta del niño: ${task.childanswer}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
