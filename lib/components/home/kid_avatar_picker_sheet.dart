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
    backgroundColor: const Color(0xFFFFFBF5),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5C090),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 14),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.pets_rounded,
                    color: AppColors.brandChocolate,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    '¡Elige tu compañero!',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Toca el personaje que más te guste para tu perfil',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: kKidAvatarOptions.map((option) {
                  final isSelected = option.assetPath == currentAvatar;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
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
                                ? const Color(0xFFFFEFCA)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFFF5A623)
                                  : const Color(0xFFE7C294),
                              width: isSelected ? 2.4 : 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isSelected
                                    ? const Color(0xFFD28714)
                                    : const Color(0xFFE2BA87),
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? const Color(0xFFFFDF96)
                                      : const Color(0xFFFFF4E0),
                                  shape: BoxShape.circle,
                                ),
                                child: Image.asset(
                                  option.assetPath,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                option.label,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: isSelected
                                      ? FontWeight.w900
                                      : FontWeight.w700,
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
