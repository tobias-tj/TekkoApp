import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:tekko/components/common/tekko_empty_state.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/common/tekko_kid_scenery_background.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/components/games/kid_activity_option_card.dart';
import 'package:tekko/features/api/data/bloc/activity/activity_bloc.dart';
import 'package:tekko/features/api/data/bloc/task/task_bloc.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/features/services/firebase_message.dart';
import 'package:tekko/styles/app_colors.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  int? _cachedPendingTasks;
  int _cachedPendingActivities = 0;
  String? _nextPendingActivityTitle;
  StreamSubscription<TekkoPushEvent>? _pushSubscription;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _pushSubscription = FirebaseMessageService.pushEvents.listen((event) {
      if (!mounted) return;
      if (event.type == 'TASK_CREATED') {
        _getTaskData();
      } else if (event.type == 'ACTIVITY_CREATED') {
        _getTodayActivities();
      }
    });
  }

  @override
  void dispose() {
    _pushSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    await _getTaskData();
    await _getTodayActivities();
  }

  Future<void> _getTaskData() async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      context.read<TaskBloc>().add(TaskGetRequested(token: token));
    } catch (_) {
      if (!mounted) return;
      TekkoTopNotice.warning(
        context,
        'No pudimos actualizar las tareas pendientes.',
      );
    }
  }

  Future<void> _getTodayActivities() async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      final todayFilter = DateFormat('yyyy-MM-dd').format(DateTime.now());
      context.read<ActivityBloc>().add(
            ActivityLoadKidRequested(dateFilter: todayFilter, token: token),
          );
    } catch (_) {}
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: MultiBlocListener(
        listeners: [
          BlocListener<ActivityBloc, ActivityState>(
            listener: (context, state) {
              if (state is ActivitySuccess) {
                _loadInitialData();
              } else if (state is ActivitiesKidLoadSuccess) {
                final pending = state.activities
                    .where((item) => item.status == 'PENDING')
                    .toList();
                setState(() {
                  _cachedPendingActivities = pending.length;
                  _nextPendingActivityTitle =
                      pending.isNotEmpty ? pending.first.titleActivity : null;
                });
              } else if (state is ActivityUpdateSuccess) {
                _getTodayActivities();
              }
            },
          ),
          BlocListener<TaskBloc, TaskState>(
            listener: (context, state) {
              if (state is TaskGetSuccess) {
                setState(() => _cachedPendingTasks = state.tasks.pendingTasks);
              } else if (state is TaskError && _cachedPendingTasks != null) {
                TekkoTopNotice.warning(context, state.message);
              }
            },
          ),
        ],
        child: TekkoKidSceneryBackground(
          child: Column(
            children: [
              TekkoHeaderBar(
                title: 'Rincón de Juegos',
                subtitle: 'Aprende, pinta y gana estrellitas',
                showBack: true,
                onBack: _handleBack,
              ),
              Expanded(
                child: BlocBuilder<TaskBloc, TaskState>(
                  builder: (context, state) {
                    if (state is TaskLoading && _cachedPendingTasks == null) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.brandChocolate,
                        ),
                      );
                    }

                    if (state is TaskError && _cachedPendingTasks == null) {
                      return TekkoEmptyState(
                        lottieAsset: 'assets/animations/dogChill.json',
                        title: 'No pudimos cargar tus tareas',
                        message: state.message,
                        actionLabel: 'Reintentar',
                        onAction: _getTaskData,
                      );
                    }

                    final pendingTasks = state is TaskGetSuccess
                        ? state.tasks.pendingTasks
                        : (_cachedPendingTasks ?? 0);

                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 26),
                      children: [
                        // Banner tierno con Tekko animando a jugar
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFFBF5),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: const Color(0xFFE7C294),
                              width: 1.8,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xFFE0B27B),
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Lottie.asset(
                                'assets/animations/happyDogIntro.json',
                                width: 68,
                                height: 68,
                                repeat: true,
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '¡Elige tu aventura favorita!',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 3),
                                    Text(
                                      'Cada reto suma estrellitas para abrir nuevos cuentos y palabras.',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        height: 1.25,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        KidActivityOptionCard(
                          title: 'Agenda de Hoy',
                          subtitle: _cachedPendingActivities > 0 &&
                                  _nextPendingActivityTitle != null
                              ? 'Pendiente hoy: $_nextPendingActivityTitle · Toca para abrir tu calendario'
                              : 'Revisa las actividades de hoy en tu calendario familiar',
                          imageAsset: 'assets/images/tekko_agenda.png',
                          badgeCount: _cachedPendingActivities,
                          haloColor: const Color(0xFFDCEFFF),
                          borderColor: const Color(0xFF93C4EC),
                          lipColor: const Color(0xFF66A3D9),
                          onTap: () => context.go('/calendar'),
                        ),
                        KidActivityOptionCard(
                          title: 'Tareas Matemáticas',
                          subtitle:
                              'Resuelve números divertidos para sumar +XP',
                          imageAsset: 'assets/images/activities/numberIcon.png',
                          badgeCount: pendingTasks,
                          haloColor: const Color(0xFFFFEAC0),
                          borderColor: const Color(0xFFE7BA6B),
                          lipColor: const Color(0xFFD29B40),
                          onTap: () => context.push('/tasks'),
                        ),
                        KidActivityOptionCard(
                          title: 'Dibujo Libre',
                          subtitle:
                              'Pinta con tus colores favoritos y guarda tu obra',
                          imageAsset: 'assets/images/activities/paintIcon.png',
                          haloColor: const Color(0xFFFFDFD6),
                          borderColor: const Color(0xFFEEA996),
                          lipColor: const Color(0xFFD9826B),
                          onTap: () => context.push('/drawing'),
                        ),
                        KidActivityOptionCard(
                          title: 'Juego de Memoria',
                          subtitle: 'Encuentra las parejas iguales con Tekko',
                          imageAsset: 'assets/images/activities/readIcon.png',
                          haloColor: const Color(0xFFDFF4E4),
                          borderColor: const Color(0xFF9CD1AA),
                          lipColor: const Color(0xFF73B485),
                          onTap: () => context.push('/memory'),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
