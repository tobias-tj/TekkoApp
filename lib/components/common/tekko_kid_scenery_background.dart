import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

/// Fondo ilustrado suave para las pantallas infantiles y familiares de Tekko.
/// Combina el cielo crema cálido de la marca con un resplandor solar, nubecitas,
/// huellitas sutiles y colinas orgánicas en la base para dar calidez de cuento
/// sin recargar ni distraer la lectura de pictogramas.
class TekkoKidSceneryBackground extends StatelessWidget {
  final Widget child;
  final bool showBottomHills;

  const TekkoKidSceneryBackground({
    super.key,
    required this.child,
    this.showBottomHills = true,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _KidSceneryPainter(showBottomHills: showBottomHills),
      child: child,
    );
  }
}

class _KidSceneryPainter extends CustomPainter {
  final bool showBottomHills;

  const _KidSceneryPainter({required this.showBottomHills});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Base crema cálida con gradiente luminoso arriba
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFFDF0DA),
          AppColors.brandCream,
          Color(0xFFF7CA93),
        ],
        stops: [0.0, 0.58, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), skyPaint);

    // 2. Resplandor solar suave en la parte superior derecha
    final sunCenter = Offset(w * 0.85, h * 0.14);
    canvas.drawCircle(
      sunCenter,
      w * 0.42,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.52),
            const Color(0xFFFFDFAA).withValues(alpha: 0.20),
            AppColors.brandCream.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: sunCenter, radius: w * 0.42)),
    );

    // 3. Nubecitas acolchadas suaves
    _drawSoftCloud(
      canvas,
      center: Offset(w * 0.16, h * 0.18),
      scale: w * 0.0022,
      opacity: 0.36,
    );
    _drawSoftCloud(
      canvas,
      center: Offset(w * 0.84, h * 0.34),
      scale: w * 0.0019,
      opacity: 0.30,
    );

    // 4. Huellitas y estrellitas sutiles de Tekko
    _drawPawPrint(
      canvas,
      center: Offset(w * 0.11, h * 0.46),
      radius: 10,
      angle: -0.35,
      color: AppColors.brandChocolate.withValues(alpha: 0.055),
    );
    _drawPawPrint(
      canvas,
      center: Offset(w * 0.90, h * 0.58),
      radius: 11,
      angle: 0.30,
      color: AppColors.brandChocolate.withValues(alpha: 0.055),
    );
    _drawPawPrint(
      canvas,
      center: Offset(w * 0.15, h * 0.76),
      radius: 9,
      angle: 0.22,
      color: AppColors.brandChocolate.withValues(alpha: 0.05),
    );

    _drawSparkle(
      canvas,
      center: Offset(w * 0.88, h * 0.22),
      size: 7,
      color: const Color(0xFFF5A623).withValues(alpha: 0.28),
    );
    _drawSparkle(
      canvas,
      center: Offset(w * 0.09, h * 0.30),
      size: 6,
      color: const Color(0xFFF06449).withValues(alpha: 0.20),
    );

    // 5. Colinas suaves en la base para asentar visualmente la pantalla
    if (showBottomHills) {
      final backHill = Path()
        ..moveTo(0, h * 0.89)
        ..quadraticBezierTo(w * 0.30, h * 0.83, w * 0.65, h * 0.88)
        ..quadraticBezierTo(w * 0.85, h * 0.91, w, h * 0.86)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();

      canvas.drawPath(
        backHill,
        Paint()..color = const Color(0xFFEFBD82).withValues(alpha: 0.55),
      );

      final frontHill = Path()
        ..moveTo(0, h * 0.93)
        ..quadraticBezierTo(w * 0.48, h * 0.87, w, h * 0.94)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close();

      canvas.drawPath(
        frontHill,
        Paint()..color = const Color(0xFFE7AE6B).withValues(alpha: 0.45),
      );
    }
  }

  void _drawSoftCloud(
    Canvas canvas, {
    required Offset center,
    required double scale,
    required double opacity,
  }) {
    final paint = Paint()..color = Colors.white.withValues(alpha: opacity);
    canvas.drawCircle(center, 18 * scale, paint);
    canvas.drawCircle(
      center.translate(-16 * scale, 4 * scale),
      13 * scale,
      paint,
    );
    canvas.drawCircle(
      center.translate(16 * scale, 5 * scale),
      14 * scale,
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center.translate(0, 10 * scale),
          width: 48 * scale,
          height: 16 * scale,
        ),
        Radius.circular(10 * scale),
      ),
      paint,
    );
  }

  void _drawPawPrint(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required double angle,
    required Color color,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final paint = Paint()..color = color;
    // Almohadilla central
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, radius * 0.25),
        width: radius * 1.45,
        height: radius * 1.15,
      ),
      paint,
    );
    // 4 deditos superiores
    final toeOffsets = [
      Offset(-radius * 0.82, -radius * 0.42),
      Offset(-radius * 0.30, -radius * 0.82),
      Offset(radius * 0.30, -radius * 0.82),
      Offset(radius * 0.82, -radius * 0.42),
    ];
    for (final offset in toeOffsets) {
      canvas.drawOval(
        Rect.fromCenter(
          center: offset,
          width: radius * 0.48,
          height: radius * 0.62,
        ),
        paint,
      );
    }
    canvas.restore();
  }

  void _drawSparkle(
    Canvas canvas, {
    required Offset center,
    required double size,
    required Color color,
  }) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final r = i.isEven ? size : size * 0.38;
      final theta = (i * math.pi) / 4;
      final x = center.dx + r * math.cos(theta);
      final y = center.dy + r * math.sin(theta);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _KidSceneryPainter oldDelegate) =>
      oldDelegate.showBottomHills != showBottomHills;
}
