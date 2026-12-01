import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:tekko/features/api/data/bloc/experience/experience_bloc.dart';
import 'package:tekko/features/api/data/models/device_registration_models.dart';
import 'package:tekko/features/core/network/dio_client.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/features/services/device_session_service.dart';
import 'package:tekko/features/services/firebase_message.dart';
import 'package:tekko/styles/app_colors.dart';

class SplashScreen extends StatefulWidget {
  final String? mode;

  const SplashScreen({super.key, this.mode});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 3500), _navigateFromSplash);
  }

  Future<void> _navigateFromSplash() async {
    if (!mounted) return;

    if (widget.mode == 'parent') {
      context.pushReplacement('/adminHome');
      return;
    }

    if (widget.mode == 'homeUser') {
      context.pushReplacement('/home');
      return;
    }

    await _checkSession();
  }

  Future<void> _checkSession() async {
    final token = await StorageUtils.getString('token');
    if (!mounted) return;

    if (token != null && token.isNotEmpty) {
      final dio = context.read<DioClient>().dio;
      DeviceSessionService.ensureTokenRefreshListener(dio);
      DeviceSessionService.syncSilentlyIfAuthorized(dio);

      context.read<ExperienceBloc>().add(HydrateExperienceCacheEvent(token));

      final role = await DeviceSessionService.getSavedRole();
      if (!mounted) return;

      // Si el usuario abrió la app tocando una notificación push, respetar su destino.
      final pendingRoute =
          FirebaseMessageService.consumePendingRoute(deviceRole: role);
      if (pendingRoute != null) {
        context.go(pendingRoute);
        return;
      }

      if (role == TekkoDeviceRole.parent) {
        context.pushReplacement('/adminHome');
      } else {
        context.pushReplacement('/home');
      }
    } else {
      // Limpia rutas pendientes si cerró sesión o no está autenticado.
      FirebaseMessageService.consumePendingRoute();
      context.pushReplacement('/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final waveHeight = size.height * 0.4;

    return Stack(
      children: [
        Container(
          width: size.width,
          height: size.height,
          color: AppColors.softCream,
        ),
        const CustomBackground(),
        Positioned(
          top: waveHeight,
          left: 0,
          right: 0,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Lottie.asset(
                'assets/animations/dogsplash.json',
                repeat: false,
                width: 250,
                height: 250,
              ),
              const SizedBox(height: 20),
              const Text(
                'TEKKO',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  color: AppColors.softCreamDark,
                  letterSpacing: 2,
                  decoration: TextDecoration.none,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CustomBackground extends StatelessWidget {
  const CustomBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Image.asset(
      'assets/images/bgsplash.png',
      width: size.width,
      height: size.height,
      fit: BoxFit.cover,
    );
  }
}
