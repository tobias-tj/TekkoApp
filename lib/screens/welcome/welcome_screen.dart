import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/components/account/tekko_wave_backgrounds.dart';
import 'package:tekko/styles/app_colors.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  // Cue times in milliseconds, taken from the two Lottie compositions.
  static const _boxCues = [
    (480, 'box-rustle.wav'),
    (900, 'tekko-bark.wav'),
    (3540, 'box-rustle.wav'),
    (3940, 'tekko-bark.wav'),
    (4720, 'box-rustle.wav'),
    (5160, 'tekko-bark.wav'),
  ];
  static const _adoptionCues = [(250, 'adoption-sparkle.wav')];

  late final AnimationController _animation;
  final AudioPlayer _effects = AudioPlayer();
  int _nextCue = 0;
  double _previousProgress = 0;
  bool _isMuted = false;

  int currentStep = 0;

  final List<String> animations = [
    'assets/animations/boxDog.json',
    'assets/animations/astronautDog.json',
  ];

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(vsync: this)..addListener(_syncAudio);
  }

  void _startAnimation(int step, LottieComposition composition) {
    if (!mounted || step != currentStep) return;

    _animation.duration = composition.duration;
    if (step == 0) {
      _animation.repeat();
    } else {
      _animation.forward(from: 0);
    }
  }

  void _syncAudio() {
    if (_isMuted) return;
    final duration = _animation.duration;
    if (duration == null) return;

    final progress = _animation.value;
    if (progress < _previousProgress) _nextCue = 0;
    _previousProgress = progress;

    final cues = currentStep == 0 ? _boxCues : _adoptionCues;
    final elapsedMs = progress * duration.inMilliseconds;
    while (_nextCue < cues.length && cues[_nextCue].$1 <= elapsedMs) {
      final (cueMs, asset) = cues[_nextCue++];
      // Skip stale cues when the animation resumes after dropped frames.
      if (elapsedMs - cueMs <= 120) unawaited(_playEffect(asset));
    }
  }

  Future<void> _playEffect(String asset) async {
    if (_isMuted) return;
    try {
      await _effects.play(AssetSource('sounds/adoption/$asset'));
    } catch (error) {
      debugPrint('No se pudo reproducir el efecto de adopción: $error');
    }
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    if (_isMuted) {
      unawaited(_effects.stop());
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    unawaited(_effects.dispose());
    super.dispose();
  }

  void _nextStep(BuildContext context) {
    if (currentStep == 0) {
      _animation.reset();
      _nextCue = 0;
      unawaited(_effects.stop());
      setState(() {
        currentStep++;
      });
    } else {
      context.goNamed('create-account');
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = currentStep;

    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: TekkoWelcomeHillBackground(
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Encabezado sobre el cielo crema con botón de silencio
                              Column(
                                children: [
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Semantics(
                                      button: true,
                                      toggled: !_isMuted,
                                      label: _isMuted
                                          ? 'Activar sonido'
                                          : 'Silenciar sonido',
                                      child: Material(
                                        color: AppColors.brandChocolate
                                            .withValues(alpha: 0.10),
                                        borderRadius: BorderRadius.circular(20),
                                        child: InkWell(
                                          onTap: _toggleMute,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 8,
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  _isMuted
                                                      ? Icons.volume_off_rounded
                                                      : Icons.volume_up_rounded,
                                                  size: 18,
                                                  color:
                                                      AppColors.brandChocolate,
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  _isMuted
                                                      ? 'Silenciado'
                                                      : 'Sonido',
                                                  style: const TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: AppColors
                                                        .brandChocolate,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Bienvenido a',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.brandChocolateSoft,
                                    ),
                                  ),
                                  const Text(
                                    'TEKKO',
                                    style: TextStyle(
                                      fontSize: 48,
                                      fontWeight: FontWeight.w900,
                                      height: 1.0,
                                      letterSpacing: 3.5,
                                      color: AppColors.brandChocolate,
                                      shadows: [
                                        Shadow(
                                          color: Color(0x3354290A),
                                          offset: Offset(0, 3),
                                          blurRadius: 6,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              // Mascota protagonista libre sobre la colina chocolate
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                child: Column(
                                  children: [
                                    ExcludeSemantics(
                                      child: SizedBox(
                                        height: 250,
                                        child: Lottie.asset(
                                          animations[step],
                                          key: ValueKey(step),
                                          controller: _animation,
                                          onLoaded: (composition) =>
                                              _startAnimation(
                                            step,
                                            composition,
                                          ),
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    // Indicador de escena
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: List.generate(2, (index) {
                                        final active = index == step;
                                        return AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 220),
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                          ),
                                          width: active ? 26 : 9,
                                          height: 9,
                                          decoration: BoxDecoration(
                                            color: active
                                                ? const Color(0xFFFFCF33)
                                                : Colors.white
                                                    .withValues(alpha: 0.32),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        );
                                      }),
                                    ),
                                    const SizedBox(height: 14),
                                    AnimatedSwitcher(
                                      duration:
                                          const Duration(milliseconds: 240),
                                      child: Column(
                                        key: ValueKey('welcome_copy_$step'),
                                        children: [
                                          Text(
                                            step == 0
                                                ? '¡Hola! Soy Tekko'
                                                : '¡Qué alegría conocerte!',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 27,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            step == 0
                                                ? 'Estoy aquí para ayudarte a comunicarte y compartir actividades en familia.'
                                                : 'Vamos a preparar tu perfil en un momento junto a un adulto.',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              height: 1.35,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.brandCream,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Botones táctiles 3D con identidad Tekko
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  TekkoTactileButton(
                                    label: step == 0
                                        ? 'Adoptar a Tekko'
                                        : 'Crear cuenta',
                                    icon: step == 0
                                        ? Icons.pets_rounded
                                        : Icons.auto_awesome_rounded,
                                    variant: TekkoButtonVariant.gold,
                                    onPressed: () => _nextStep(context),
                                  ),
                                  const SizedBox(height: 12),
                                  TekkoTactileButton(
                                    label: 'Ya tengo cuenta',
                                    variant: TekkoButtonVariant.cream,
                                    onPressed: () => context.goNamed('login'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
