import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:tekko/components/common/tekko_top_notice_card.dart';
import 'package:tekko/features/services/firebase_message.dart';

export 'package:tekko/components/common/tekko_top_notice_card.dart'
    show TekkoNoticeType;

/// Presentador común de avisos superiores debajo del status bar (`SafeArea`).
/// - Deduplica mensajes idénticos consecutivos para evitar spam.
/// - Reemplaza limpiamente cualquier aviso previo sin apilar colas molestas.
/// - Usa `AnimationController` (sin `Timer` huérfanos) para ser 100% seguro en tests.
class TekkoTopNotice {
  TekkoTopNotice._();

  static OverlayEntry? _activeEntry;
  static String? _lastMessage;
  static DateTime? _lastShownAt;

  static void show(
    BuildContext context, {
    required String message,
    String? title,
    TekkoNoticeType type = TekkoNoticeType.info,
    Duration duration = const Duration(milliseconds: 3400),
  }) {
    final cleanMessage = message.trim();
    if (cleanMessage.isEmpty) return;

    final now = DateTime.now();
    if (_activeEntry != null &&
        _lastMessage == cleanMessage &&
        _lastShownAt != null &&
        now.difference(_lastShownAt!) < const Duration(milliseconds: 1800)) {
      return;
    }

    dismiss();

    final overlay = _resolveOverlay(context);
    if (overlay == null) return;

    _lastMessage = cleanMessage;
    _lastShownAt = now;

    // Anuncio accesible para lectores de pantalla
    final view = View.maybeOf(context);
    if (view != null) {
      SemanticsService.sendAnnouncement(
        view,
        cleanMessage,
        Directionality.maybeOf(context) ?? TextDirection.ltr,
      );
    }

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) {
        return _TopNoticeOverlayHost(
          message: cleanMessage,
          title: title,
          type: type,
          totalDuration: duration,
          onFinished: () {
            if (_activeEntry == entry) {
              entry.remove();
              _activeEntry = null;
            }
          },
        );
      },
    );

    _activeEntry = entry;
    overlay.insert(entry);
  }

  static void success(
    BuildContext context,
    String message, {
    String? title,
  }) {
    show(
      context,
      message: message,
      title: title,
      type: TekkoNoticeType.success,
    );
  }

  static void warning(
    BuildContext context,
    String message, {
    String? title,
  }) {
    show(
      context,
      message: message,
      title: title,
      type: TekkoNoticeType.warning,
    );
  }

  static void error(
    BuildContext context,
    String message, {
    String? title,
  }) {
    show(
      context,
      message: message,
      title: title,
      type: TekkoNoticeType.error,
      duration: const Duration(milliseconds: 4000),
    );
  }

  static void info(
    BuildContext context,
    String message, {
    String? title,
  }) {
    show(
      context,
      message: message,
      title: title,
      type: TekkoNoticeType.info,
    );
  }

  static void dismiss() {
    final current = _activeEntry;
    if (current != null) {
      current.remove();
      _activeEntry = null;
    }
  }

  static OverlayState? _resolveOverlay(BuildContext context) {
    if (context.mounted) {
      final localOverlay = Overlay.maybeOf(context, rootOverlay: true);
      if (localOverlay != null) return localOverlay;
    }
    return navigatorKey.currentState?.overlay;
  }
}

class _TopNoticeOverlayHost extends StatefulWidget {
  final String message;
  final String? title;
  final TekkoNoticeType type;
  final Duration totalDuration;
  final VoidCallback onFinished;

  const _TopNoticeOverlayHost({
    required this.message,
    this.title,
    required this.type,
    required this.totalDuration,
    required this.onFinished,
  });

  @override
  State<_TopNoticeOverlayHost> createState() => _TopNoticeOverlayHostState();
}

class _TopNoticeOverlayHostState extends State<_TopNoticeOverlayHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.totalDuration,
    );

    _opacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 8,
      ),
      TweenSequenceItem(tween: ConstantTween(1.0), weight: 82),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 10,
      ),
    ]).animate(_controller);

    _slide = TweenSequence<Offset>([
      TweenSequenceItem(
        tween: Tween(begin: const Offset(0, -0.35), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 10,
      ),
      TweenSequenceItem(tween: ConstantTween(Offset.zero), weight: 80),
      TweenSequenceItem(
        tween: Tween(begin: Offset.zero, end: const Offset(0, -0.35))
            .chain(CurveTween(curve: Curves.easeInCubic)),
        weight: 10,
      ),
    ]).animate(_controller);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onFinished();
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _dismissNow() {
    _controller.stop();
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Align(
            alignment: Alignment.topCenter,
            child: GestureDetector(
              onVerticalDragEnd: (details) {
                if ((details.primaryVelocity ?? 0) < -80) {
                  _dismissNow();
                }
              },
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  if (reduceMotion) {
                    return child!;
                  }
                  return FractionalTranslation(
                    translation: _slide.value,
                    child: Opacity(
                      opacity: _opacity.value,
                      child: child,
                    ),
                  );
                },
                child: TekkoTopNoticeCard(
                  message: widget.message,
                  title: widget.title,
                  type: widget.type,
                  onDismiss: _dismissNow,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
