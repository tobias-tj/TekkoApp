import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/styles/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

class MoreInfoScreen extends StatelessWidget {
  const MoreInfoScreen({super.key});

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: Column(
        children: [
          const TekkoHeaderBar(
            title: 'Sobre Tekko',
            subtitle: 'Acompañamiento familiar y comunicación',
            showBack: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWarm,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/images/iconAppTekko.png',
                          height: 68,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Nuestro Enfoque',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tekko ayuda a niños y niñas con dificultades de comunicación y fortalece el vínculo con sus cuidadores mediante pictogramas con voz y actividades guiadas.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.45,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'No sustituye el acompañamiento terapéutico profesional; es una herramienta cotidiana validada con especialistas.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            height: 1.4,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWarm,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '¿Cómo ayuda Tekko en casa?',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 12),
                        _BenefitRow(
                          icon: HugeIcons.strokeRoundedComment01,
                          text: 'Facilita la comunicación visual y auditiva',
                        ),
                        _BenefitRow(
                          icon: HugeIcons.strokeRoundedCheckList,
                          text: 'Establece rutinas claras y predecibles',
                        ),
                        _BenefitRow(
                          icon: HugeIcons.strokeRoundedStarCircle,
                          text: 'Celebra avances y refuerza logros juntos',
                        ),
                        _BenefitRow(
                          icon: HugeIcons.strokeRoundedUserLove01,
                          text: 'Crea momentos cálidos de conexión familiar',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWarm,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Desarrollado por YvagaCore',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Creamos tecnología cercana y accesible pensada para acompañar el bienestar familiar.',
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.4,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () =>
                              _launchURL('https://www.yvagacore.com/'),
                          icon: const Icon(Icons.open_in_new_rounded, size: 18),
                          label: const Text('Visitar www.yvagacore.com'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _BenefitRow({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.brandChocolate),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
