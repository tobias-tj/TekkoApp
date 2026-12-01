import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

class KidCategoryCard extends StatefulWidget {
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

  @override
  State<KidCategoryCard> createState() => _KidCategoryCardState();
}

class _KidCategoryCardState extends State<KidCategoryCard> {
  bool _pressed = false;

  static const List<(Color haloBg, Color borderColor, Color lipColor)>
      _palettes = [
    (Color(0xFFFFEBC2), Color(0xFFE8B86B), Color(0xFFD59B43)), // Miel solar
    (Color(0xFFFFDFD6), Color(0xFFEEA996), Color(0xFFD9826B)), // Coral durazno
    (Color(0xFFDFF4E4), Color(0xFF9CD1AA), Color(0xFF73B485)), // Menta tierna
    (Color(0xFFDCEEFF), Color(0xFF96C2EB), Color(0xFF6BA1D4)), // Cielo suave
    (Color(0xFFF3E2FF), Color(0xFFC8A3E6), Color(0xFFA77BC9)), // Lavanda dulce
    (Color(0xFFFFE5B8), Color(0xFFE6AD5C), Color(0xFFCC8D37)), // Naranja crema
  ];

  String get _cleanTitle =>
      widget.title.replaceAll('\n', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

  @override
  Widget build(BuildContext context) {
    final (haloColor, borderColor, lipColor) =
        _palettes[(widget.id - 1).abs() % _palettes.length];

    final effectiveBorder =
        widget.isLocked ? const Color(0xFFD8C5AC) : borderColor;
    final effectiveLip = widget.isLocked ? const Color(0xFFC4AF95) : lipColor;
    final yOffset = _pressed ? 2.5 : 0.0;
    final lipHeight = _pressed ? 2.0 : 4.5;

    return Semantics(
      button: true,
      label: widget.isLocked
          ? '$_cleanTitle. Bloqueado hasta alcanzar el nivel ${widget.requiredLevel}'
          : 'Categoría $_cleanTitle',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, yOffset, 0),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: widget.isLocked
                ? const Color(0xFFF5E9D8)
                : const Color(0xFFFFFBF5),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: effectiveBorder, width: 1.8),
            boxShadow: [
              BoxShadow(
                color: effectiveLip,
                offset: Offset(0, lipHeight),
              ),
              if (!widget.isLocked)
                BoxShadow(
                  color: AppColors.brandChocolate.withValues(alpha: 0.07),
                  blurRadius: 8,
                  offset: const Offset(0, 6),
                ),
            ],
          ),
          child: Stack(
            children: [
              Center(
                child: Opacity(
                  opacity: widget.isLocked ? 0.52 : 1.0,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: widget.isLocked
                              ? const Color(0xFFEADBC6)
                              : haloColor,
                          shape: BoxShape.circle,
                        ),
                        child: Image.asset(
                          widget.imagePath,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _cleanTitle,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          height: 1.12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.isLocked)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6E3711), AppColors.brandChocolate],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFF391904),
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.lock_rounded,
                          size: 12,
                          color: Color(0xFFFFD678),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'Niv. ${widget.requiredLevel}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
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
    );
  }
}
