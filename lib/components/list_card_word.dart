import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:tekko/components/words/pictogram_word_card.dart';

class ListCardWord extends StatefulWidget {
  final int wordId;
  final String imagePath;
  final String title;
  final String soundPath;
  final bool isFavorite;

  const ListCardWord({
    super.key,
    required this.wordId,
    required this.imagePath,
    required this.title,
    required this.soundPath,
    required this.isFavorite,
  });

  @override
  State<ListCardWord> createState() => _ListCardWordState();
}

class _ListCardWordState extends State<ListCardWord> {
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
      wordId: widget.wordId,
      imagePath: widget.imagePath,
      title: widget.title,
      soundPath: widget.soundPath,
      isFavorite: widget.isFavorite,
      onPlaySound: _play,
    );
  }
}
