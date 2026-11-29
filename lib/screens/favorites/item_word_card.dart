import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:tekko/components/words/pictogram_word_card.dart';
import 'package:tekko/data/list_item_word.dart';

class ItemWordCard extends StatefulWidget {
  final ItemWord item;
  final VoidCallback onFavoriteRemoved;

  const ItemWordCard({
    super.key,
    required this.item,
    required this.onFavoriteRemoved,
  });

  @override
  State<ItemWordCard> createState() => _ItemWordCardState();
}

class _ItemWordCardState extends State<ItemWordCard> {
  final AudioPlayer _player = AudioPlayer();

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _play(String soundPath) async {
    await _player.stop();
    await _player.play(AssetSource(soundPath));
  }

  @override
  Widget build(BuildContext context) {
    return PictogramWordCard(
      wordId: widget.item.idWord,
      imagePath: widget.item.imagePath,
      title: widget.item.title,
      soundPath: widget.item.soundPath,
      isFavorite: true,
      onPlaySound: _play,
      onFavoriteChanged: (isNowFavorite) {
        if (!isNowFavorite) {
          widget.onFavoriteRemoved();
        }
      },
    );
  }
}
