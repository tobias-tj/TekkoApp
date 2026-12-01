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
  bool _barking = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _playBark() async {
    setState(() => _barking = true);
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/adoption/tekko-bark.wav'));
    } catch (_) {}
    await Future.delayed(const Duration(milliseconds: 360));
    if (mounted) {
      setState(() => _barking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF5),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE7C294), width: 1.8),
        boxShadow: [
          const BoxShadow(
            color: Color(0xFFE0B179),
            offset: Offset(0, 4),
          ),
          BoxShadow(
            color: AppColors.brandChocolate.withValues(alpha: 0.09),
            blurRadius: 12,
            offset: const Offset(0, 8),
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
                  child: AnimatedScale(
                    scale: _barking ? 1.10 : 1.0,
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutBack,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const RadialGradient(
                          colors: [
                            Color(0xFFFFF2D6),
                            Color(0xFFFFD89B),
                          ],
                        ),
                        border: Border.all(
                          color: const Color(0xFFEBA958),
                          width: 2,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          Lottie.asset(
                            'assets/animations/dogHome1.json',
                            repeat: true,
                            width: 72,
                            height: 72,
                          ),
                          Positioned(
                            bottom: -4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.brandChocolate,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.pets_rounded,
                                    size: 10,
                                    color: AppColors.brandOrange,
                                  ),
                                  SizedBox(width: 3),
                                  Text(
                                    '¡Guau!',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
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
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3DF),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                      bottomRight: Radius.circular(18),
                      bottomLeft: Radius.circular(6),
                    ),
                    border: Border.all(
                      color: const Color(0xFFF0CB99),
                      width: 1.3,
                    ),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '¡Hola! ¿Qué hacemos hoy?',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Toca para hablar con imágenes o jugar juntos.',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 11,
                child: _MiniTactileActionBtn(
                  label: 'Quiero hablar',
                  icon: Icons.record_voice_over_rounded,
                  topColor: const Color(0xFFFF866E),
                  bottomColor: const Color(0xFFEC5A42),
                  lipColor: const Color(0xFFB53724),
                  textColor: Colors.white,
                  onTap: widget.onCommunicateTap,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 10,
                child: _MiniTactileActionBtn(
                  label: 'Actividades',
                  icon: Icons.extension_rounded,
                  topColor: const Color(0xFFFFDE82),
                  bottomColor: const Color(0xFFF6A935),
                  lipColor: const Color(0xFFC97B12),
                  textColor: AppColors.brandChocolate,
                  badgeCount: widget.pendingCount,
                  onTap: widget.onTodayActivityTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniTactileActionBtn extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color topColor;
  final Color bottomColor;
  final Color lipColor;
  final Color textColor;
  final int badgeCount;
  final VoidCallback onTap;

  const _MiniTactileActionBtn({
    required this.label,
    required this.icon,
    required this.topColor,
    required this.bottomColor,
    required this.lipColor,
    required this.textColor,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  State<_MiniTactileActionBtn> createState() => _MiniTactileActionBtnState();
}

class _MiniTactileActionBtnState extends State<_MiniTactileActionBtn> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final lip = _pressed ? 1.5 : 4.0;
    final yOffset = _pressed ? 2.5 : 0.0;

    return Semantics(
      button: true,
      label: widget.badgeCount > 0
          ? '${widget.label}, ${widget.badgeCount} pendientes'
          : widget.label,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: SizedBox(
          height: 52,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            transform: Matrix4.translationValues(0, yOffset, 0),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [widget.topColor, widget.bottomColor],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: widget.lipColor,
                  offset: Offset(0, lip),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, size: 17, color: widget.textColor),
                const SizedBox(width: 5),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: widget.textColor,
                      ),
                    ),
                  ),
                ),
                if (widget.badgeCount > 0) ...[
                  const SizedBox(width: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandChocolate,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${widget.badgeCount}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
