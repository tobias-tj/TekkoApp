import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

class KidAvatarOption {
  final String assetPath;
  final String label;

  const KidAvatarOption({
    required this.assetPath,
    required this.label,
  });
}

const List<KidAvatarOption> kKidAvatarOptions = [
  KidAvatarOption(
    assetPath: 'assets/images/iconProfile.png',
    label: 'Tekko Clásico',
  ),
  KidAvatarOption(
    assetPath: 'assets/images/animals-hd.png',
    label: 'Amigos Animales',
  ),
  KidAvatarOption(
    assetPath: 'assets/images/dogJake.png',
    label: 'Perrito Alegre',
  ),
];

Future<String?> showKidAvatarPickerSheet({
  required BuildContext context,
  required String currentAvatar,
}) {
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.surfaceWarm,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderSoft,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Cambiar avatar',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Elige el icono que más te guste',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: kKidAvatarOptions.map((option) {
                  final isSelected = option.assetPath == currentAvatar;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () =>
                            Navigator.of(sheetContext).pop(option.assetPath),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.brandOrange.withValues(alpha: 0.3)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.brandChocolate
                                  : AppColors.borderSoft,
                              width: isSelected ? 2.2 : 1.2,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                option.assetPath,
                                width: 56,
                                height: 56,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                option.label,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      );
    },
  );
}
