import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/styles/app_colors.dart';

/// Barra superior ilustrada de Tekko con curva orgánica inferior, cinta cálida
/// dorada/coral y medallón opcional de la mascota, alineada con las pantallas
/// de bienvenida y cuentas.
class TekkoHeaderBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool showMascotBadge;
  final String mascotAsset;

  const TekkoHeaderBar({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = false,
    this.onBack,
    this.trailing,
    this.showMascotBadge = false,
    this.mascotAsset = 'assets/images/tekko_wink.png',
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _HeaderWavePainter(),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 22),
          child: Row(
            children: [
              if (showBack) ...[
                _HeaderBackButton(
                  onPressed: onBack ??
                      () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          Navigator.of(context).maybePop();
                        }
                      },
                ),
                const SizedBox(width: 12),
              ] else if (showMascotBadge) ...[
                Container(
                  width: 44,
                  height: 44,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBF5),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.brandOrange,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      mascotAsset,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.2,
                        color: Colors.white,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFFFD8A6),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 12),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderBackButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _HeaderBackButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Volver',
      child: Material(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(15),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: AppColors.brandOrange.withValues(alpha: 0.45),
                width: 1.2,
              ),
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: AppColors.brandOrange,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Sombra cálida bajo la curva
    final shadowPath = _buildWavePath(w, h, yOffset: 5);
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = AppColors.brandChocolate.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // 2. Cinta dorada/coral que bordea la curva igual que en Cuentas
    final ribbonPath = _buildWavePath(w, h, yOffset: 4.5);
    canvas.drawPath(
      ribbonPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFF5A623),
            Color(0xFFFFBF78),
            Color(0xFFF06449),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // 3. Cuerpo chocolate cálido con gradiente suave
    final mainPath = _buildWavePath(w, h);
    canvas.drawPath(
      mainPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF6E3711),
            AppColors.brandChocolate,
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // 4. Destellos circulares sutiles para dar acabado ilustrado
    canvas.save();
    canvas.clipPath(mainPath);
    final glowPaint = Paint()
      ..color = AppColors.brandOrange.withValues(alpha: 0.10);
    canvas.drawCircle(Offset(w * 0.90, h * 0.18), w * 0.22, glowPaint);
    canvas.drawCircle(Offset(w * 0.10, h * 0.26), w * 0.14, glowPaint);
    canvas.restore();
  }

  Path _buildWavePath(double w, double h, {double yOffset = 0}) {
    final curveTop = h - 14 + yOffset;
    final path = Path()..lineTo(0, curveTop);
    path.cubicTo(
      w * 0.28,
      h + 4 + yOffset,
      w * 0.68,
      h - 22 + yOffset,
      w,
      curveTop + 2,
    );
    path.lineTo(w, 0);
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
