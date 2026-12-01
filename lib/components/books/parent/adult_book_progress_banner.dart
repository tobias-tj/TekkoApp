import 'package:flutter/material.dart';
import 'package:tekko/components/home/kid_experience_capsule.dart';
import 'package:tekko/styles/app_colors.dart';

class AdultBookProgressBanner extends StatelessWidget {
  final int level;
  final int exp;
  final int missingExp;
  final VoidCallback onInfoTap;

  const AdultBookProgressBanner({
    super.key,
    required this.level,
    required this.exp,
    required this.missingExp,
    required this.onInfoTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6A340F), AppColors.brandChocolate],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFF391904),
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: KidExperienceCapsule(
              level: level,
              currentExp: exp,
              expNextLevel: missingExp,
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: '¿Cómo subir de nivel?',
            onPressed: onInfoTap,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.14),
              minimumSize: const Size(44, 44),
            ),
            icon: const Icon(
              Icons.help_outline_rounded,
              color: Color(0xFFFFD88A),
            ),
          ),
        ],
      ),
    );
  }
}
