import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tekko/styles/app_colors.dart';

class GoogleButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String text;
  final bool loading;

  const GoogleButton({
    super.key,
    required this.onPressed,
    this.text = 'Continuar con Google',
    this.loading = false,
  });

  @override
  State<GoogleButton> createState() => _GoogleButtonState();
}

class _GoogleButtonState extends State<GoogleButton> {
  bool _isPressed = false;

  void _handleTap() {
    if (widget.loading) return;
    HapticFeedback.selectionClick();
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final lipDepth = !widget.loading ? (_isPressed ? 1.5 : 4.0) : 2.0;
    final topOffset = !widget.loading ? (_isPressed ? 2.5 : 0.0) : 2.0;

    return Semantics(
      button: true,
      enabled: !widget.loading,
      label: widget.text,
      child: GestureDetector(
        onTapDown:
            !widget.loading ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: !widget.loading
            ? (_) {
                setState(() => _isPressed = false);
                _handleTap();
              }
            : null,
        onTapCancel:
            !widget.loading ? () => setState(() => _isPressed = false) : null,
        child: SizedBox(
          height: 56,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                top: topOffset + lipDepth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFFD3A574),
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 70),
                left: 0,
                right: 0,
                top: topOffset,
                bottom: lipDepth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFFE5BC8A),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: widget.loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppColors.brandChocolate,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/googleIcon.png',
                                height: 22,
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  widget.text,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.brandChocolate,
                                  ),
                                ),
                              ),
                            ],
                          ),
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
