import 'dart:io';

import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tekko/components/common/tekko_confirm_dialog.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/games/drawing_toolbar.dart';
import 'package:tekko/screens/games/drawing_game.dart';
import 'package:tekko/styles/app_colors.dart';

class DrawingScreen extends StatefulWidget {
  const DrawingScreen({super.key});

  @override
  State<DrawingScreen> createState() => _DrawingScreenState();
}

class _DrawingScreenState extends State<DrawingScreen> {
  final DrawingGame _game = DrawingGame();
  Color _selectedColor = DrawingToolbar.palette.first;

  @override
  void initState() {
    super.initState();
    _game.changeColor(_selectedColor);
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/activity');
    }
  }

  Future<void> _confirmClear() async {
    final confirmed = await showTekkoConfirmDialog(
      context: context,
      title: '¿Limpiar lienzo?',
      message: 'Se borrará tu dibujo actual para empezar uno nuevo.',
      confirmLabel: 'Limpiar',
      icon: Icons.cleaning_services_rounded,
      isDestructive: true,
    );
    if (confirmed && mounted) {
      setState(() => _game.clearCanvas());
    }
  }

  Future<void> _saveDrawing() async {
    final imageBytes = await _game.exportImage();
    if (imageBytes == null) return;

    try {
      final tempDir = await getTemporaryDirectory();
      final file = File(
        '${tempDir.path}/dibujo_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(imageBytes);
      await Gal.putImage(file.path);
      if (await file.exists()) {
        await file.delete();
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dibujo guardado en la galería')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el dibujo')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          TekkoHeaderBar(
            title: 'Dibujo Libre',
            subtitle: 'Expresa tus ideas con colores',
            showBack: true,
            onBack: _handleBack,
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: GameWidget(game: _game),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeArea(
                    top: false,
                    child: DrawingToolbar(
                      selectedColor: _selectedColor,
                      onColorSelected: (color) {
                        setState(() {
                          _selectedColor = color;
                          _game.changeColor(color);
                        });
                      },
                      onClear: _confirmClear,
                      onSave: _saveDrawing,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
