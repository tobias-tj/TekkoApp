import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tekko/components/common/tekko_confirm_dialog.dart';
import 'package:tekko/features/api/data/bloc/book/book_bloc.dart';
import 'package:tekko/features/api/data/models/get_book_dto.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';
import 'package:tekko/utils/ad_helper.dart';
import 'package:tekko/utils/ad_lock.dart';

class BookCardParent extends StatefulWidget {
  final Books book;
  const BookCardParent({super.key, required this.book});

  @override
  State<BookCardParent> createState() => _BookCardParentState();
}

class _BookCardParentState extends State<BookCardParent> {
  InterstitialAd? _interstitialAd;
  bool isOpening = false;
  bool isToggling = false;

  @override
  void dispose() {
    _interstitialAd?.dispose();
    super.dispose();
  }

  void _onViewBook() {
    if (isOpening || AdLock.isShowingAd) return;

    setState(() => isOpening = true);
    AdLock.isShowingAd = true;

    _loadAndShowInterstitial(() {
      if (!mounted) {
        AdLock.isShowingAd = false;
        return;
      }
      setState(() => isOpening = false);
      AdLock.isShowingAd = false;
      context.push('/bookRender', extra: widget.book.libroId);
    });
  }

  void _loadAndShowInterstitial(VoidCallback afterAd) {
    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialAd!.setImmersiveMode(true);
          _interstitialAd!.fullScreenContentCallback =
              FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              AdLock.isShowingAd = false;
              afterAd();
            },
            onAdFailedToShowFullScreenContent: (ad, _) {
              if (mounted) setState(() => isOpening = false);
              ad.dispose();
              AdLock.isShowingAd = false;
              afterAd();
            },
          );
          _interstitialAd!.show();
        },
        onAdFailedToLoad: (_) {
          if (mounted) setState(() => isOpening = false);
          AdLock.isShowingAd = false;
          afterAd();
        },
      ),
    );
  }

  void _toggleVisibility() {
    if (AdLock.isShowingAd || isToggling) return;

    setState(() => isToggling = true);
    AdLock.isShowingAd = true;

    _loadAndShowInterstitial(() {
      if (!mounted) {
        AdLock.isShowingAd = false;
        return;
      }
      setState(() => isToggling = false);
      AdLock.isShowingAd = false;
      _showVisibilityConfirmDialog(widget.book);
    });
  }

  Future<void> _showVisibilityConfirmDialog(Books book) async {
    final isVisible = book.isVisible;
    final confirmed = await showTekkoConfirmDialog(
      context: context,
      title: isVisible ? '¿Ocultar libro?' : '¿Mostrar libro?',
      message: isVisible
          ? 'Tu hijo dejará de ver «${book.titulo}» en su biblioteca.'
          : 'Tu hijo volverá a ver «${book.titulo}» en su biblioteca.',
      confirmLabel: isVisible ? 'Ocultar' : 'Mostrar',
      icon: isVisible
          ? Icons.visibility_off_rounded
          : Icons.visibility_rounded,
      isDestructive: isVisible,
    );

    if (!confirmed || !mounted) return;

    final token = await StorageUtils.getString('token');
    if (!mounted || token == null) return;

    if (isVisible) {
      context.read<BookBloc>().add(
            CreateBlockBookRequested(token: token, bookId: book.libroId),
          );
    } else {
      context.read<BookBloc>().add(
            DeleteBlockBookRequested(token: token, bookId: book.libroId),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final isVisible = book.isVisible;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderSoft, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandChocolate.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              book.portada,
              width: 96,
              height: 140,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 96,
                height: 140,
                color: AppColors.brandOrange.withValues(alpha: 0.3),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.menu_book_rounded,
                  size: 36,
                  color: AppColors.brandChocolate,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        book.titulo,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Tooltip(
                      message: isVisible
                          ? 'Visible para el niño (toca para ocultar)'
                          : 'Oculto para el niño (toca para mostrar)',
                      child: InkWell(
                        onTap: isToggling ? null : _toggleVisibility,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: isVisible
                                ? AppColors.successBg
                                : AppColors.dangerBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: isToggling
                              ? const SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.brandChocolate,
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isVisible
                                          ? Icons.visibility_rounded
                                          : Icons.visibility_off_rounded,
                                      size: 16,
                                      color: isVisible
                                          ? AppColors.successGreen
                                          : AppColors.dangerRed,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      isVisible ? 'Visible' : 'Oculto',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: isVisible
                                            ? AppColors.successGreen
                                            : AppColors.dangerRed,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  book.descripcion,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: isOpening ? null : _onViewBook,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: isOpening
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const HugeIcon(
                            icon: HugeIcons.strokeRoundedBookOpen02,
                            color: AppColors.brandOrange,
                            size: 18,
                          ),
                    label: Text(isOpening ? 'Abriendo...' : 'Revisar libro'),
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
