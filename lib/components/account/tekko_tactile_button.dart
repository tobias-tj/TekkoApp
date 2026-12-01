import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tekko/styles/app_colors.dart';

enum TekkoButtonVariant {
  /// Dorado miel brillante inspirado en `buttonWelcome.png`
  gold,

  /// Coral cálido inspirado en `buttonParent.png` y el pañuelo de Tekko
  coral,

  /// Crema cálido con borde chocolate suave para acciones secundarias
  cream,
}

/// Botón táctil con relieve 3D y brillo ilustrado propio de Tekko,
/// renderizado en vectorial para mantenerse nítido en cualquier ancho.
class TekkoTactileButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final TekkoButtonVariant variant;
  final IconData? icon;
  final bool loading;

  const TekkoTactileButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = TekkoButtonVariant.coral,
    this.icon,
    this.loading = false,
  });

  @override
  State<TekkoTactileButton> createState() => _TekkoTactileButtonState();
}

class _TekkoTactileButtonState extends State<TekkoTactileButton> {
  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null && !widget.loading;

  ({
    List<Color> faceGradient,
    Color lipColor,
    Color borderColor,
    Color textColor,
    bool showShine,
  }) _resolvePalette() {
    switch (widget.variant) {
      case TekkoButtonVariant.gold:
        return (
          faceGradient: const [Color(0xFFFFCF33), Color(0xFFE6A100)],
          lipColor: const Color(0xFFB37400),
          borderColor: const Color(0xFFFFDF70),
          textColor: AppColors.brandChocolate,
          showShine: true,
        );
      case TekkoButtonVariant.coral:
        return (
          faceGradient: const [Color(0xFFF46659), Color(0xFFDF4639)],
          lipColor: const Color(0xFFA3291E),
          borderColor: const Color(0xFFFF8E83),
          textColor: Colors.white,
          showShine: true,
        );
      case TekkoButtonVariant.cream:
        return (
          faceGradient: const [Color(0xFFFFFDF9), Color(0xFFFCEFD9)],
          lipColor: const Color(0xFFD2A370),
          borderColor: const Color(0xFFE5BC8A),
          textColor: AppColors.brandChocolate,
          showShine: false,
        );
    }
  }

  void _handleTap() {
    if (!_isEnabled) return;
    HapticFeedback.lightImpact();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final palette = _resolvePalette();
    final lipDepth = _isEnabled ? (_isPressed ? 1.5 : 5.0) : 2.0;
    final topOffset = _isEnabled ? (_isPressed ? 3.5 : 0.0) : 2.0;

    return Semantics(
      button: true,
      enabled: _isEnabled,
      label: widget.label,
      child: Opacity(
        opacity: widget.onPressed == null && !widget.loading ? 0.58 : 1.0,
        child: GestureDetector(
          onTapDown: _isEnabled ? (_) => setState(() => _isPressed = true) : null,
          onTapUp: _isEnabled
              ? (_) {
                  setState(() => _isPressed = false);
                  _handleTap();
                }
              : null,
          onTapCancel:
              _isEnabled ? () => setState(() => _isPressed = false) : null,
          child: SizedBox(
            height: 60,
            width: double.infinity,
            child: Stack(
              children: [
                // Base 3D inferior (labio táctil)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  top: topOffset + lipDepth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.lipColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                ),
                // Cara frontal del botón
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 70),
                  curve: Curves.easeOut,
                  left: 0,
                  right: 0,
                  top: topOffset,
                  bottom: lipDepth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: palette.faceGradient,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: palette.borderColor,
                        width: 1.6,
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Brillo superior ilustrado tipo `buttonWelcome.png`
                        if (palette.showShine)
                          Positioned(
                            top: 6,
                            left: 16,
                            child: Container(
                              width: 24,
                              height: 7,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.42),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: widget.loading
                                ? SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: palette.textColor,
                                    ),
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (widget.icon != null) ...[
                                        Icon(
                                          widget.icon,
                                          size: 21,
                                          color: palette.textColor,
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                      Flexible(
                                        child: Text(
                                          widget.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 0.4,
                                            color: palette.textColor,
                                            shadows: palette.showShine &&
                                                    palette.textColor ==
                                                        Colors.white
                                                ? const [
                                                    Shadow(
                                                      color: Colors.black26,
                                                      offset: Offset(0, 1.5),
                                                      blurRadius: 2,
                                                    ),
                                                  ]
                                                : null,
                                          ),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
