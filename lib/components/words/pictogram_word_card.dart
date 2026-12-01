import 'package:flutter/material.dart';
import 'package:tekko/features/services/favorites_services.dart';
import 'package:tekko/styles/app_colors.dart';

class PictogramWordCard extends StatefulWidget {
  final int wordId;
  final String imagePath;
  final String title;
  final String soundPath;
  final bool isFavorite;
  final ValueChanged<String> onPlaySound;
  final ValueChanged<bool>? onFavoriteChanged;

  const PictogramWordCard({
    super.key,
    required this.wordId,
    required this.imagePath,
    required this.title,
    required this.soundPath,
    required this.isFavorite,
    required this.onPlaySound,
    this.onFavoriteChanged,
  });

  @override
  State<PictogramWordCard> createState() => _PictogramWordCardState();
}

class _PictogramWordCardState extends State<PictogramWordCard> {
  late bool _isFavorite;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
  }

  @override
  void didUpdateWidget(covariant PictogramWordCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFavorite != widget.isFavorite) {
      _isFavorite = widget.isFavorite;
    }
  }

  Future<void> _toggleFavorite() async {
    final nextValue = !_isFavorite;
    setState(() {
      _isFavorite = nextValue;
    });

    if (nextValue) {
      await FavoritesService.addFavorite(widget.wordId);
    } else {
      await FavoritesService.removeFavorite(widget.wordId);
    }

    widget.onFavoriteChanged?.call(nextValue);
  }

  Future<void> _handleCardTap() async {
    widget.onPlaySound(widget.soundPath);
    if (!mounted) return;
    setState(() => _isPlaying = true);
    await Future.delayed(const Duration(milliseconds: 450));
    if (mounted) {
      setState(() => _isPlaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPlaying ? 1.03 : 1.0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: _isPlaying
              ? const Color(0xFFFFF4DC)
              : const Color(0xFFFFFBF5),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _isPlaying
                ? const Color(0xFFF5A623)
                : const Color(0xFFE7C294),
            width: _isPlaying ? 2.4 : 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: _isPlaying
                  ? const Color(0xFFD28714)
                  : const Color(0xFFE0B27B),
              offset: const Offset(0, 4.5),
            ),
            BoxShadow(
              color: AppColors.brandChocolate
                  .withValues(alpha: _isPlaying ? 0.14 : 0.06),
              blurRadius: _isPlaying ? 12 : 8,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Semantics(
                button: true,
                label: 'Escuchar ${widget.title}',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _handleCardTap,
                    borderRadius: BorderRadius.circular(24),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Center(
                              child: Container(
                                width: 84,
                                height: 84,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: _isPlaying
                                      ? const Color(0xFFFFE4A3)
                                      : const Color(0xFFFFF0D4),
                                  shape: BoxShape.circle,
                                ),
                                child: Image.asset(
                                  widget.imagePath,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _isPlaying
                                  ? AppColors.brandChocolate
                                  : const Color(0xFFFFECC7),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.volume_up_rounded,
                                  size: 16,
                                  color: _isPlaying
                                      ? const Color(0xFFFFD88A)
                                      : AppColors.brandChocolate,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    widget.title,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w900,
                                      height: 1.12,
                                      color: _isPlaying
                                          ? Colors.white
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 2,
              right: 2,
              child: Semantics(
                button: true,
                toggled: _isFavorite,
                label: _isFavorite
                    ? 'Quitar ${widget.title} de favoritos'
                    : 'Agregar ${widget.title} a favoritos',
                child: IconButton(
                  onPressed: _toggleFavorite,
                  tooltip: _isFavorite
                      ? 'Quitar de favoritos'
                      : 'Guardar en favoritos',
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  icon: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _isFavorite
                          ? const Color(0xFFFFE4E1)
                          : const Color(0xFFFFF4E3),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _isFavorite
                            ? const Color(0xFFF08A7E)
                            : const Color(0xFFE7C294),
                      ),
                    ),
                    child: Icon(
                      _isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: _isFavorite
                          ? const Color(0xFFE64A3B)
                          : AppColors.brandChocolateSoft,
                      size: 20,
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
