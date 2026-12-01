import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/common/tekko_empty_state.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/common/tekko_kid_scenery_background.dart';
import 'package:tekko/components/words/pictogram_word_card.dart';
import 'package:tekko/data/list_item_word.dart';
import 'package:tekko/features/services/favorites_services.dart';
import 'package:tekko/styles/app_colors.dart';

class WordScreen extends StatefulWidget {
  final int id;
  final String textTitle;

  const WordScreen({
    super.key,
    required this.id,
    required this.textTitle,
  });

  @override
  State<WordScreen> createState() => _WordScreenState();
}

class _WordScreenState extends State<WordScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  late final List<ItemWord> _filteredItems;
  Set<int> _favoriteWordIds = {};

  @override
  void initState() {
    super.initState();
    _filteredItems = ItemWordData.getWordsByType(widget.id);
    _loadFavorites();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    final favorites = await FavoritesService.getFavorites();
    if (!mounted) return;
    setState(() {
      _favoriteWordIds = favorites.toSet();
    });
  }

  Future<void> _playWordSound(String soundPath) async {
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource(soundPath));
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount = screenWidth >= 600 ? 3 : 2;

    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: TekkoKidSceneryBackground(
        child: Column(
          children: [
            TekkoHeaderBar(
              title: widget.textTitle,
              subtitle: 'Toca una tarjeta para escuchar su voz',
              showBack: true,
              trailing: Tooltip(
                message: 'Ver favoritos',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () async {
                      await context.push('/favorites');
                      if (mounted) {
                        await _loadFavorites();
                      }
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFF866E), Color(0xFFEC5A42)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xFFB53724),
                            offset: Offset(0, 2.5),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.favorite_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _filteredItems.isEmpty
                  ? TekkoEmptyState(
                      lottieAsset: 'assets/animations/dogChill.json',
                      title: 'Sin pictogramas en esta categoría',
                      message:
                          'Vuelve al inicio para explorar otras palabras divertidas.',
                      actionLabel: 'Volver al Inicio',
                      onAction: () => context.go('/home'),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        childAspectRatio: 0.94,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                      ),
                    itemCount: _filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = _filteredItems[index];
                      final isFavorite =
                          _favoriteWordIds.contains(item.idWord);

                      return PictogramWordCard(
                        key: ValueKey('word_${item.idWord}'),
                        wordId: item.idWord,
                        imagePath: item.imagePath,
                        title: item.title,
                        soundPath: item.soundPath,
                        isFavorite: isFavorite,
                        onPlaySound: _playWordSound,
                        onFavoriteChanged: (nowFavorite) {
                          setState(() {
                            if (nowFavorite) {
                              _favoriteWordIds.add(item.idWord);
                            } else {
                              _favoriteWordIds.remove(item.idWord);
                            }
                          });
                        },
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
