import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

class KidActivityOptionCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String imageAsset;
  final int badgeCount;
  final Color haloColor;
  final Color borderColor;
  final Color lipColor;
  final VoidCallback onTap;

  const KidActivityOptionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    this.badgeCount = 0,
    this.haloColor = const Color(0xFFFFEAC0),
    this.borderColor = const Color(0xFFE7BA6B),
    this.lipColor = const Color(0xFFD29B40),
    required this.onTap,
  });

  @override
  State<KidActivityOptionCard> createState() => _KidActivityOptionCardState();
}

class _KidActivityOptionCardState extends State<KidActivityOptionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final yOffset = _pressed ? 2.5 : 0.0;
    final lip = _pressed ? 2.0 : 4.5;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          transform: Matrix4.translationValues(0, yOffset, 0),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF5),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: widget.borderColor, width: 1.8),
            boxShadow: [
              BoxShadow(
                color: widget.lipColor,
                offset: Offset(0, lip),
              ),
              BoxShadow(
                color: AppColors.brandChocolate.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 68,
                height: 68,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: widget.haloColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Image.asset(
                  widget.imageAsset,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            widget.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (widget.badgeCount > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF866E), Color(0xFFEC5A42)],
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${widget.badgeCount} nuevas',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFFDE82), Color(0xFFF6A935)],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFFC97B12),
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: AppColors.brandChocolate,
                  size: 28,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
