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

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  List<ItemWord> _favoriteWords = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);

    final favoriteIds = await FavoritesService.getFavorites();
    final favoriteSet = favoriteIds.toSet();
    final allWords =
        ItemWordData.getAll().expand((type) => type.listItemWord).toList();

    if (!mounted) return;
    setState(() {
      _favoriteWords =
          allWords.where((word) => favoriteSet.contains(word.idWord)).toList();
      _isLoading = false;
    });
  }

  Future<void> _playWordSound(String soundPath) async {
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource(soundPath));
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  void _handleFavoriteChanged(int wordId, bool isNowFavorite) {
    if (!isNowFavorite) {
      setState(() {
        _favoriteWords.removeWhere((word) => word.idWord == wordId);
      });
    }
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
              title: 'Mis Favoritos',
              subtitle: 'Tus palabras y frases más queridas',
              showBack: true,
              onBack: _handleBack,
            ),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.brandChocolate,
                      ),
                    )
                  : _favoriteWords.isEmpty
                      ? TekkoEmptyState(
                          lottieAsset: 'assets/animations/dogChill.json',
                          title: 'Aún no tienes palabras favoritas',
                          message:
                              'Toca el corazoncito en cualquier pictograma para guardarlo siempre aquí.',
                          actionLabel: 'Volver a Pictogramas',
                          onAction: _handleBack,
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 26),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            childAspectRatio: 0.94,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                          ),
                          itemCount: _favoriteWords.length,
                          itemBuilder: (context, index) {
                            final item = _favoriteWords[index];
                            return PictogramWordCard(
                              key: ValueKey('fav_${item.idWord}'),
                              wordId: item.idWord,
                              imagePath: item.imagePath,
                              title: item.title,
                              soundPath: item.soundPath,
                              isFavorite: true,
                              onPlaySound: _playWordSound,
                              onFavoriteChanged: (nowFav) =>
                                  _handleFavoriteChanged(item.idWord, nowFav),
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
