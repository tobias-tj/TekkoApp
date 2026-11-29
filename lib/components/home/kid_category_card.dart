import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

class KidCategoryCard extends StatelessWidget {
  final int id;
  final String imagePath;
  final String title;
  final int requiredLevel;
  final bool isLocked;
  final VoidCallback onTap;

  const KidCategoryCard({
    super.key,
    required this.id,
    required this.imagePath,
    required this.title,
    required this.requiredLevel,
    required this.isLocked,
    required this.onTap,
  });

  String get _cleanTitle => title.replaceAll('\n', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: isLocked
          ? '$_cleanTitle. Bloqueado hasta alcanzar el nivel $requiredLevel'
          : 'Categoría $_cleanTitle',
      child: Material(
        color: isLocked ? AppColors.surfaceMuted : AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isLocked
                    ? AppColors.borderSoft.withValues(alpha: 0.7)
                    : AppColors.borderSoft,
                width: 1.4,
              ),
              boxShadow: isLocked
                  ? null
                  : [
                      BoxShadow(
                        color: AppColors.brandChocolate.withValues(alpha: 0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: Stack(
              children: [
                Center(
                  child: Opacity(
                    opacity: isLocked ? 0.52 : 1.0,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          imagePath,
                          height: 62,
                          width: 62,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _cleanTitle,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (isLocked)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandChocolate,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.lock_rounded,
                            size: 13,
                            color: AppColors.brandOrange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Niv. $requiredLevel',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
