import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/screens/games/emoji_memory_state.dart';
import 'package:tekko/styles/app_colors.dart';

class EmojiMemoryGame extends HookWidget {
  const EmojiMemoryGame({super.key});

  @override
  Widget build(BuildContext context) {
    final state = useState(EmojiMemoryState.initial);
    final allCompleted = state.value.cardLayout.isNotEmpty &&
        state.value.completedCards.length == state.value.cardLayout.length;

    void handleBack() {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/activity');
      }
    }

    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: Column(
        children: [
          TekkoHeaderBar(
            title: 'Juego de Memoria',
            subtitle: 'Encuentra las parejas iguales',
            showBack: true,
            onBack: handleBack,
            trailing: IconButton(
              tooltip: 'Reiniciar partida',
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.14),
                minimumSize: const Size(44, 44),
              ),
              icon: const Icon(
                Icons.refresh_rounded,
                color: AppColors.brandOrange,
              ),
              onPressed: () => state.value = EmojiMemoryState.initial,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surfaceWarm,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderSoft),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.stars_rounded,
                        color: AppColors.brandChocolate,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Puntos: ${state.value.score}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Parejas: ${state.value.completedCards.length ~/ 2}/${state.value.cardLayout.length ~/ 2}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (allCompleted)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.successBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.successGreen.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.celebration_rounded,
                      color: AppColors.successGreen,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        '¡Excelente! Encontraste todas las parejas.',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.successGreen,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => state.value = EmojiMemoryState.initial,
                      child: const Text('Otra vez'),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: state.value.cardLayout.length,
              itemBuilder: (context, index) {
                final card = state.value.cardLayout[index];
                final isMatched = state.value.completedCards.contains(card);
                final isFlipped =
                    state.value.selectedCards.contains(card) || isMatched;

                return Semantics(
                  button: true,
                  label: isFlipped
                      ? 'Carta descubierta ${card.emoji}'
                      : 'Carta oculta ${index + 1}',
                  child: GestureDetector(
                    onTap: () async {
                      if (!isFlipped && state.value.canSelect) {
                        state.value = state.value.selectCard(card);

                        if (state.value.selectedCards.length == 2) {
                          await Future.delayed(
                            const Duration(milliseconds: 750),
                          );
                          if (context.mounted) {
                            state.value =
                                state.value.clearSelectionAndCheckMatch();
                          }
                        }
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      decoration: BoxDecoration(
                        color: isFlipped
                            ? AppColors.surfaceWarm
                            : AppColors.brandChocolateSoft,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isMatched
                              ? AppColors.successGreen
                              : (isFlipped
                                  ? AppColors.brandOrange
                                  : AppColors.brandChocolate),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.brandChocolate.withValues(alpha: 0.1),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: isFlipped
                          ? Text(
                              card.emoji,
                              style: const TextStyle(fontSize: 32),
                            )
                          : const Icon(
                              Icons.pets_rounded,
                              color: AppColors.brandOrange,
                              size: 28,
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
