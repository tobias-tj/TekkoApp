import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:lottie/lottie.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/donation/build_info_item.dart';
import 'package:tekko/features/api/data/bloc/setting/setting_bloc.dart';
import 'package:tekko/styles/app_colors.dart';
import 'package:tekko/utils/ad_helper.dart';

class AdminHelpScreen extends StatefulWidget {
  const AdminHelpScreen({super.key});

  @override
  State<AdminHelpScreen> createState() => _AdminHelpScreenState();
}

class _AdminHelpScreenState extends State<AdminHelpScreen> {
  InterstitialAd? _interstitialAd;
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;
  String? _userName;

  @override
  void initState() {
    super.initState();
    final settingState = context.read<SettingBloc>().state;
    if (settingState is SettingProfileSuccess) {
      _userName = settingState.detailsProfileDto.parentName;
    }

    _loadBannerAd();
    _loadInterstitialAd();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: AdHelper.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) {
            setState(() => _isBannerLoaded = true);
          }
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
        },
      ),
    )..load();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialAd?.setImmersiveMode(true);
          _interstitialAd?.fullScreenContentCallback =
              FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      _userName != null
                          ? '¡Gracias $_userName! Tekko sigue gratuita gracias a ti.'
                          : '¡Gracias! Tekko sigue gratuita gracias a tu apoyo.',
                    ),
                    backgroundColor: AppColors.successGreen,
                  ),
                );
              }
              _loadInterstitialAd();
            },
            onAdFailedToShowFullScreenContent: (ad, _) {
              ad.dispose();
              _loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (_) {},
      ),
    );
  }

  void _showInterstitialAd() {
    if (_interstitialAd != null) {
      _interstitialAd!.show();
      _interstitialAd = null;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Preparando anuncio, intenta en unos segundos...'),
        ),
      );
      _loadInterstitialAd();
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _interstitialAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: Column(
        children: [
          const TekkoHeaderBar(
            title: 'Apoya a Tekko',
            subtitle: 'Mantengamos la app gratuita para cada familia',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              child: Column(
                children: [
                  Lottie.asset(
                    'assets/animations/dogHome1.json',
                    repeat: true,
                    height: 130,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWarm,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.borderSoft, width: 1.4),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _userName != null
                              ? '¡Hola $_userName! Gracias por acompañar a Tekko'
                              : '¡Gracias por acompañar a Tekko!',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Cada anuncio visto desde este espacio adulto nos ayuda a financiar servidores y crear nuevo material gratuito.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.4,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const BuildInfoItem(
                          icon: HugeIcons.strokeRoundedSchool,
                          text: 'Crear herramientas educativas accesibles',
                        ),
                        const BuildInfoItem(
                          icon: HugeIcons.strokeRoundedHealtcare,
                          text: 'Brindar apoyo a niños y niñas con autismo',
                        ),
                        const BuildInfoItem(
                          icon: HugeIcons.strokeRoundedHeartCheck,
                          text: 'Mantener Tekko gratuita para las familias',
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _showInterstitialAd,
                            icon: const Icon(Icons.play_circle_fill_rounded),
                            label: const Text('Apoyar viendo un anuncio'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_isBannerLoaded && _bannerAd != null) ...[
                    const SizedBox(height: 18),
                    SizedBox(
                      width: _bannerAd!.size.width.toDouble(),
                      height: _bannerAd!.size.height.toDouble(),
                      child: AdWidget(ad: _bannerAd!),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
