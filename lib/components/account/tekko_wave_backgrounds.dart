import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

/// Cabecera orgánica superior en chocolate con cinta dorada/coral,
/// inspirada en el estilo original de Tekko pero renderizada en vectorial nítido.
class TekkoTopWaveBackground extends StatelessWidget {
  final double height;

  const TekkoTopWaveBackground({
    super.key,
    this.height = 290,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _TopWavePainter(),
      ),
    );
  }
}

class _TopWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Sombra cálida suave debajo de la onda
    final shadowPath = _buildMainWavePath(w, h, yOffset: 10);
    canvas.drawPath(
      shadowPath,
      Paint()
        ..color = AppColors.brandChocolate.withValues(alpha: 0.14)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // 2. Cinta acento cálida (naranja/dorado Tekko) que bordea la curva
    final ribbonPath = _buildMainWavePath(w, h, yOffset: 7);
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

    // 3. Cuerpo principal chocolate con gradiente cálido
    final mainPath = _buildMainWavePath(w, h);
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

    // 4. Destellos circulares sutiles para dar calidez ilustrada
    canvas.save();
    canvas.clipPath(mainPath);
    final glowPaint = Paint()
      ..color = AppColors.brandOrange.withValues(alpha: 0.09);
    canvas.drawCircle(Offset(w * 0.88, h * 0.18), w * 0.28, glowPaint);
    canvas.drawCircle(Offset(w * 0.12, h * 0.32), w * 0.20, glowPaint);
    canvas.restore();
  }

  Path _buildMainWavePath(double w, double h, {double yOffset = 0}) {
    final path = Path()..lineTo(0, h * 0.68 + yOffset);
    path.cubicTo(
      w * 0.24,
      h * 0.96 + yOffset,
      w * 0.62,
      h * 1.02 + yOffset,
      w,
      h * 0.72 + yOffset,
    );
    path.lineTo(w, 0);
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Colina inferior orgánica en chocolate sobre cielo crema para WelcomeScreen,
/// recreando `bottomBackground.png` sin bordes negros pixelados.
class TekkoWelcomeHillBackground extends StatelessWidget {
  final Widget child;

  const TekkoWelcomeHillBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WelcomeHillPainter(),
      child: child,
    );
  }
}

class _WelcomeHillPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Cielo crema cálido con resplandor solar suave detrás del título
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = AppColors.brandCream,
    );

    canvas.drawCircle(
      Offset(w * 0.5, h * 0.22),
      w * 0.52,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.55),
            AppColors.brandCream.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(center: Offset(w * 0.5, h * 0.22), radius: w * 0.52),
        ),
    );

    // 2. Cinta dorada/coral que abraza la colina
    final ribbonHill = _buildHillPath(w, h, yOffset: -7);
    canvas.drawPath(
      ribbonHill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Color(0xFFFFBF78),
            Color(0xFFF5A623),
            Color(0xFFF06449),
          ],
        ).createShader(Rect.fromLTWH(0, h * 0.25, w, h * 0.75)),
    );

    // 3. Colina chocolate principal donde vive Tekko
    final mainHill = _buildHillPath(w, h);
    canvas.drawPath(
      mainHill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF6B3510),
            AppColors.brandChocolate,
            Color(0xFF3E1D06),
          ],
          stops: [0.0, 0.45, 1.0],
        ).createShader(Rect.fromLTWH(0, h * 0.28, w, h * 0.72)),
    );

    // 4. Halo suave detrás de la mascota en la cima de la colina
    canvas.save();
    canvas.clipPath(mainHill);
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.46),
      w * 0.42,
      Paint()..color = AppColors.brandOrange.withValues(alpha: 0.08),
    );
    canvas.restore();
  }

  Path _buildHillPath(double w, double h, {double yOffset = 0}) {
    final path = Path()..moveTo(0, h * 0.43 + yOffset);
    path.quadraticBezierTo(
      w * 0.5,
      h * 0.26 + yOffset,
      w,
      h * 0.43 + yOffset,
    );
    path.lineTo(w, h);
    path.lineTo(0, h);
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
