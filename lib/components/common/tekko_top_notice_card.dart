import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

enum TekkoNoticeType {
  success,
  warning,
  error,
  info,
}

/// Tarjeta visual superior con identidad cálida de Tekko (crema, borde con labio
/// táctil 3D e insignia redondeada) para avisos breves debajo del status bar.
class TekkoTopNoticeCard extends StatelessWidget {
  final String message;
  final String? title;
  final TekkoNoticeType type;
  final VoidCallback onDismiss;

  const TekkoTopNoticeCard({
    super.key,
    required this.message,
    this.title,
    required this.type,
    required this.onDismiss,
  });

  ({
    IconData icon,
    Color iconColor,
    Color badgeBg,
    Color borderColor,
    Color lipColor,
    String defaultTitle,
  }) _resolveStyle() {
    switch (type) {
      case TekkoNoticeType.success:
        return (
          icon: Icons.check_circle_rounded,
          iconColor: const Color(0xFF236B27),
          badgeBg: const Color(0xFFDDF3E0),
          borderColor: const Color(0xFF7BC67F),
          lipColor: const Color(0xFF4C9E51),
          defaultTitle: '¡Listo!',
        );
      case TekkoNoticeType.warning:
        return (
          icon: Icons.pets_rounded,
          iconColor: const Color(0xFF9E5100),
          badgeBg: const Color(0xFFFFE7B3),
          borderColor: const Color(0xFFF0B43A),
          lipColor: const Color(0xFFC9850C),
          defaultTitle: 'Atención',
        );
      case TekkoNoticeType.error:
        return (
          icon: Icons.error_outline_rounded,
          iconColor: const Color(0xFFC62E24),
          badgeBg: const Color(0xFFFFE0DC),
          borderColor: const Color(0xFFF07B72),
          lipColor: const Color(0xFFC84237),
          defaultTitle: 'Algo salió mal',
        );
      case TekkoNoticeType.info:
        return (
          icon: Icons.auto_awesome_rounded,
          iconColor: AppColors.brandChocolate,
          badgeBg: const Color(0xFFFFE2BD),
          borderColor: const Color(0xFFE3B47F),
          lipColor: const Color(0xFFC18C52),
          defaultTitle: 'Aviso de Tekko',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle();
    final effectiveTitle = title ?? style.defaultTitle;

    return Semantics(
      liveRegion: true,
      container: true,
      label: '$effectiveTitle: $message',
      child: Material(
        color: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          decoration: BoxDecoration(
            color: style.lipColor,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: AppColors.brandChocolate.withValues(alpha: 0.18),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.only(bottom: 3.5),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBF5),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: style.borderColor, width: 1.6),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: style.badgeBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    style.icon,
                    color: style.iconColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        effectiveTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: style.iconColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        message,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Cerrar aviso',
                  onPressed: onDismiss,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 19,
                    color: AppColors.textSecondary,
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
