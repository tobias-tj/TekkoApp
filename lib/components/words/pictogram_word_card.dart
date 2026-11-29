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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: _isPlaying ? AppColors.brandChocolate : AppColors.borderSoft,
          width: _isPlaying ? 2.2 : 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandChocolate
                .withValues(alpha: _isPlaying ? 0.14 : 0.06),
            blurRadius: _isPlaying ? 12 : 8,
            offset: const Offset(0, 3),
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
                  borderRadius: BorderRadius.circular(22),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 22, 12, 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Center(
                            child: Image.asset(
                              widget.imagePath,
                              width: 72,
                              height: 72,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                widget.title,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  height: 1.15,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: _isPlaying
                                    ? AppColors.brandChocolate
                                    : AppColors.brandOrange
                                        .withValues(alpha: 0.32),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.volume_up_rounded,
                                size: 16,
                                color: _isPlaying
                                    ? Colors.white
                                    : AppColors.brandChocolate,
                              ),
                            ),
                          ],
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
                icon: Icon(
                  _isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: _isFavorite
                      ? AppColors.dangerRed
                      : AppColors.brandChocolateSoft,
                  size: 26,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
