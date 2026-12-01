import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/common/tekko_empty_state.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/components/games/kid_activity_option_card.dart';
import 'package:tekko/features/api/data/bloc/activity/activity_bloc.dart';
import 'package:tekko/features/api/data/bloc/task/task_bloc.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  int? _cachedPendingTasks;

  @override
  void initState() {
    super.initState();
    _getTaskData();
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
                _getTaskData();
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
        child: Column(
          children: [
            TekkoHeaderBar(
              title: 'Actividades y Juegos',
              subtitle: 'Aprende y diviértete con Tekko',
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
                      icon: Icons.cloud_off_rounded,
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
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                    children: [
                      KidActivityOptionCard(
                        title: 'Tareas Matemáticas',
                        subtitle: 'Resuelve sumas y retos para ganar XP',
                        imageAsset: 'assets/images/activities/numberIcon.png',
                        badgeCount: pendingTasks,
                        onTap: () => context.push('/tasks'),
                      ),
                      KidActivityOptionCard(
                        title: 'Dibujo Libre',
                        subtitle: 'Pinta con tus colores favoritos y guarda tu obra',
                        imageAsset: 'assets/images/activities/paintIcon.png',
                        onTap: () => context.push('/drawing'),
                      ),
                      KidActivityOptionCard(
                        title: 'Juego de Memoria',
                        subtitle: 'Encuentra las parejas de emojis iguales',
                        imageAsset: 'assets/images/activities/readIcon.png',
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
    );
  }
}
