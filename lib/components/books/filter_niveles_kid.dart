import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

class FilterNivelesKid extends StatelessWidget {
  final String label;
  final int nivelFiltro;
  final int currentLevel;
  final int selectedLevel;
  final VoidCallback? onLockedTap;
  final VoidCallback onSelected;

  const FilterNivelesKid({
    super.key,
    required this.label,
    required this.nivelFiltro,
    required this.currentLevel,
    required this.selectedLevel,
    required this.onSelected,
    this.onLockedTap,
  });

  @override
  Widget build(BuildContext context) {
    final isUnlocked = currentLevel >= nivelFiltro;
    final isSelected = selectedLevel == nivelFiltro;

    final Color borderColor = !isUnlocked
        ? const Color(0xFFD8C5AC)
        : (isSelected ? const Color(0xFF421E06) : const Color(0xFFE7BA6B));

    final Color lipColor = !isUnlocked
        ? const Color(0xFFC4AF95)
        : (isSelected ? const Color(0xFF391904) : const Color(0xFFD19A3E));

    return Padding(
      padding: const EdgeInsets.only(right: 10, bottom: 8),
      child: Semantics(
        button: true,
        selected: isSelected,
        label: isUnlocked ? label : '$label bloqueado',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: isUnlocked ? onSelected : onLockedTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF6E3711), AppColors.brandChocolate],
                      )
                    : null,
                color: isSelected
                    ? null
                    : (!isUnlocked
                        ? const Color(0xFFF3E7D5)
                        : const Color(0xFFFFFBF5)),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor, width: 1.6),
                boxShadow: [
                  BoxShadow(
                    color: lipColor,
                    offset: const Offset(0, 3.5),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isUnlocked)
                    Image.asset(
                      'assets/images/iconStar.png',
                      width: 17,
                      height: 17,
                    )
                  else
                    const Icon(
                      Icons.lock_rounded,
                      size: 16,
                      color: AppColors.brandChocolateSoft,
                    ),
                  const SizedBox(width: 7),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      color: isSelected
                          ? Colors.white
                          : (!isUnlocked
                              ? AppColors.textSecondary
                              : AppColors.brandChocolate),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
