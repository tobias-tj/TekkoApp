import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:tekko/styles/app_colors.dart';

class KidQuickActionsBanner extends StatefulWidget {
  final VoidCallback onCommunicateTap;
  final VoidCallback onTodayActivityTap;
  final int pendingCount;

  const KidQuickActionsBanner({
    super.key,
    required this.onCommunicateTap,
    required this.onTodayActivityTap,
    this.pendingCount = 0,
  });

  @override
  State<KidQuickActionsBanner> createState() => _KidQuickActionsBannerState();
}

class _KidQuickActionsBannerState extends State<KidQuickActionsBanner> {
  final AudioPlayer _player = AudioPlayer();

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _playBark() async {
    await _player.stop();
    await _player.play(AssetSource('sounds/nivel/dogSound.mp3'));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderSoft, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandChocolate.withValues(alpha: 0.07),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: _playBark,
                child: Semantics(
                  button: true,
                  label: 'Saludar a Tekko',
                  child: Lottie.asset(
                    'assets/animations/dogHome1.json',
                    repeat: true,
                    width: 72,
                    height: 72,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¡Hola! ¿Qué hacemos hoy?',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Elige comunicar con sonidos o compartir una actividad.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.25,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 6,
                child: ElevatedButton.icon(
                  onPressed: widget.onCommunicateTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandChocolate,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.record_voice_over_rounded, size: 20),
                  label: const Text(
                    'Quiero decir algo',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 5,
                child: OutlinedButton(
                  onPressed: widget.onTodayActivityTap,
                  style: OutlinedButton.styleFrom(
                    backgroundColor:
                        AppColors.brandOrange.withValues(alpha: 0.25),
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(
                      color: AppColors.brandChocolateSoft,
                      width: 1.4,
                    ),
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.extension_rounded, size: 18),
                      const SizedBox(width: 6),
                      const Flexible(
                        child: Text(
                          'Actividad de hoy',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (widget.pendingCount > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.brandChocolate,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${widget.pendingCount}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
