import 'package:flutter/material.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/features/api/data/models/activity_kid_dto.dart';
import 'package:tekko/features/core/utils/format_date.dart';
import 'package:tekko/styles/app_colors.dart';

Future<void> showDialogAction(
  BuildContext context,
  ActivityKidDto activity, {
  VoidCallback? onComplete,
}) {
  final isCompleted = activity.status == 'COMPLETED';

  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final accentBorder =
          isCompleted ? const Color(0xFF9AC8A5) : const Color(0xFFE7C294);
      final lipShadow =
          isCompleted ? const Color(0xFF7CB489) : const Color(0xFFD9A86F);
      final headerBg =
          isCompleted ? const Color(0xFFE4F6E9) : const Color(0xFFFFF0D4);
      final headerBorder =
          isCompleted ? const Color(0xFFB5DFC0) : const Color(0xFFF2CC93);

      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 390),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF5),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: accentBorder, width: 2),
            boxShadow: [
              BoxShadow(
                color: lipShadow,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 20,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Cabecera tierna con medallón de Tekko, estado y recompensa XP
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: headerBg,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: headerBorder, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBF5),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isCompleted
                                    ? AppColors.successGreen
                                    : AppColors.brandOrange,
                                width: 2,
                              ),
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/tekko_agenda.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isCompleted
                                        ? AppColors.successBg
                                        : const Color(0xFFFFFBF5),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: isCompleted
                                          ? AppColors.successGreen
                                              .withValues(alpha: 0.4)
                                          : const Color(0xFFE7BA6B),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isCompleted
                                            ? Icons.verified_rounded
                                            : Icons.schedule_rounded,
                                        size: 14,
                                        color: isCompleted
                                            ? AppColors.successGreen
                                            : AppColors.brandChocolate,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        isCompleted
                                            ? '¡Completada!'
                                            : 'Para hoy',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w900,
                                          color: isCompleted
                                              ? AppColors.successGreen
                                              : AppColors.brandChocolate,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFFFE492),
                                        Color(0xFFF7B441),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(999),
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
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.brandChocolate,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        activity.titleActivity,
                        style: const TextStyle(
                          fontSize: 20,
                          height: 1.2,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Tarjeta de nota con la descripción familiar
                if (activity.descriptionActivity.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4E1),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFF0CB99),
                        width: 1.4,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.chat_bubble_rounded,
                              size: 15,
                              color: AppColors.brandChocolateSoft,
                            ),
                            SizedBox(width: 6),
                            Text(
                              '¿Qué hay que hacer?',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                                color: AppColors.brandChocolate,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          activity.descriptionActivity.trim(),
                          style: const TextStyle(
                            fontSize: 14.5,
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Horarios en tarjetas limpias y legibles
                const SizedBox(height: 14),
                _DetailScheduleTile(
                  icon: Icons.play_arrow_rounded,
                  iconBg: const Color(0xFFFFEAC4),
                  iconColor: const Color(0xFFCC7A10),
                  label: 'INICIA',
                  value: formatDatePretty(activity.startActivityTime),
                ),
                const SizedBox(height: 8),
                _DetailScheduleTile(
                  icon: Icons.flag_rounded,
                  iconBg: const Color(0xFFFFE1DA),
                  iconColor: const Color(0xFFD64B34),
                  label: 'TIEMPO LÍMITE',
                  value: formatDatePretty(activity.expirationActivityTime),
                ),

                const SizedBox(height: 18),
                if (!isCompleted && onComplete != null)
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TekkoTactileButton(
                          label: 'Cerrar',
                          variant: TekkoButtonVariant.cream,
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 3,
                        child: TekkoTactileButton(
                          label: '¡Completar!',
                          icon: Icons.check_circle_rounded,
                          variant: TekkoButtonVariant.coral,
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            onComplete();
                          },
                        ),
                      ),
                    ],
                  )
                else
                  TekkoTactileButton(
                    label: '¡Entendido!',
                    icon: Icons.check_rounded,
                    variant: TekkoButtonVariant.gold,
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _DetailScheduleTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;

  const _DetailScheduleTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDD2AA), width: 1.3),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 0.4,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
