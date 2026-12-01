import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tekko/components/account/tekko_mascot_hero_header.dart';
import 'package:tekko/components/account/tekko_wave_backgrounds.dart';
import 'package:tekko/styles/app_colors.dart';

class TekkoAccountPage extends StatelessWidget {
  const TekkoAccountPage({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.onBack,
    this.badge,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final VoidCallback? onBack;
  final Widget? badge;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Stack(
          children: [
            // Fondo inferior con huellitas/círculos cálidos muy sutiles sobre el crema
            Positioned(
              right: -36,
              bottom: -28,
              child: IgnorePointer(
                child: Icon(
                  Icons.pets_rounded,
                  size: 150,
                  color: AppColors.brandChocolate.withValues(alpha: 0.05),
                ),
              ),
            ),
            Positioned(
              left: -24,
              bottom: 90,
              child: IgnorePointer(
                child: Icon(
                  Icons.pets_rounded,
                  size: 96,
                  color: AppColors.brandChocolate.withValues(alpha: 0.04),
                ),
              ),
            ),

            // Onda superior chocolate con cinta dorada/coral
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: TekkoTopWaveBackground(height: 276),
            ),

            // Contenido desplazable con Tekko coronando la tarjeta
            SafeArea(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.topCenter,
                          children: [
                            // Tarjeta ilustrada cálida que nace debajo del medallón de Tekko
                            Padding(
                              padding: const EdgeInsets.only(top: 94),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFFBF5),
                                  borderRadius: BorderRadius.circular(28),
                                  border: Border.all(
                                    color: const Color(0xFFE7BC8B),
                                    width: 1.8,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.brandChocolate
                                          .withValues(alpha: 0.12),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    22,
                                    44,
                                    22,
                                    22,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (badge != null) ...[
                                        Center(child: badge!),
                                        const SizedBox(height: 10),
                                      ],
                                      Semantics(
                                        header: true,
                                        child: Text(
                                          title,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 26,
                                            fontWeight: FontWeight.w900,
                                            height: 1.15,
                                            color: AppColors.brandChocolate,
                                          ),
                                        ),
                                      ),
                                      if (subtitle != null) ...[
                                        const SizedBox(height: 5),
                                        Text(
                                          subtitle!,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            height: 1.35,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 14),
                                      ...children,
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Cabecera superior con botón atrás + palabra TEKKO + medallón de mascota
                            TekkoMascotHeroHeader(onBack: onBack),
                          ],
                        ),
                        if (footer != null) ...[
                          const SizedBox(height: 16),
                          footer!,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
