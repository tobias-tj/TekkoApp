import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/styles/app_colors.dart';
import 'package:url_launcher/url_launcher.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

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
            title: 'Créditos y Recursos',
            subtitle: 'Reconocimientos de diseño y contenido abierto',
            showBack: true,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CreditCard(
                    icon: HugeIcons.strokeRoundedSmile,
                    title: 'Paquete de Iconos',
                    description:
                        'Los iconos e ilustraciones visuales provienen en parte de Icons8 bajo sus respectivas licencias.',
                    linkTitle: 'Icons8',
                    linkUrl: 'https://icons8.com',
                    onTapLink: () => _launchURL('https://icons8.com'),
                  ),
                  _CreditCard(
                    icon: HugeIcons.strokeRoundedMagicWand01,
                    title: 'Animaciones Interactivas',
                    description:
                        'Las animaciones vectoriales son cortesía de creadores en LottieFiles bajo licencias abiertas.',
                    linkTitle: 'LottieFiles',
                    linkUrl: 'https://lottiefiles.com',
                    onTapLink: () => _launchURL('https://lottiefiles.com'),
                  ),
                  _CreditCard(
                    icon: HugeIcons.strokeRoundedBookOpen01,
                    title: 'Cuentos Infantiles',
                    description:
                        'Parte de los cuentos proviene de StoryWeaver (Pratham Books) bajo licencias Creative Commons con fines educativos y sin ánimo de lucro.',
                    linkTitle: 'StoryWeaver – Pratham Books',
                    linkUrl: 'https://storyweaver.org.in/en',
                    onTapLink: () => _launchURL('https://storyweaver.org.in/en'),
                  ),
                  const SizedBox(height: 8),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'YvagaCore reconoce y agradece a todos los autores y comunidades de código y contenido abierto que hacen posible Tekko.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textSecondary,
                      ),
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

class _CreditCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String linkTitle;
  final String linkUrl;
  final VoidCallback onTapLink;

  const _CreditCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.linkTitle,
    required this.linkUrl,
    required this.onTapLink,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.brandChocolate, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: onTapLink,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderSoft),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.link_rounded,
                    size: 18,
                    color: AppColors.brandChocolate,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      linkTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.open_in_new_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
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
