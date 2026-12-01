import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/styles/app_colors.dart';

class TekkoEmptyState extends StatelessWidget {
  final String title;
  final String? message;
  final String? lottieAsset;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const TekkoEmptyState({
    super.key,
    required this.title,
    this.message,
    this.lottieAsset,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 380),
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF5),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: const Color(0xFFE7C294),
              width: 1.8,
            ),
            boxShadow: [
              const BoxShadow(
                color: Color(0xFFE2B47D),
                offset: Offset(0, 5),
              ),
              BoxShadow(
                color: AppColors.brandChocolate.withValues(alpha: 0.10),
                blurRadius: 16,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (lottieAsset != null)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.brandOrange.withValues(alpha: 0.35),
                        AppColors.brandOrange.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                  child: Lottie.asset(
                    lottieAsset!,
                    width: 136,
                    height: 136,
                    repeat: true,
                  ),
                )
              else if (icon != null)
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFF0D4),
                        Color(0xFFFFD599),
                      ],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFE6AD65),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 34,
                    color: AppColors.brandChocolate,
                  ),
                ),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              if (message != null && message!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 20),
                TekkoTactileButton(
                  label: actionLabel!,
                  variant: TekkoButtonVariant.gold,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
