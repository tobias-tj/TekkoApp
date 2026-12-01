import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:tekko/components/admin/tasks/adult_math_task_card.dart';
import 'package:tekko/components/admin/tasks/adult_task_summary_bar.dart';
import 'package:tekko/components/common/tekko_confirm_dialog.dart';
import 'package:tekko/components/common/tekko_empty_state.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/features/api/data/bloc/task/task_bloc.dart';
import 'package:tekko/features/api/data/models/get_task_dto.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/features/services/firebase_message.dart';
import 'package:tekko/styles/app_colors.dart';
import 'package:tekko/utils/ad_helper.dart';

class ManageTaskScreen extends StatefulWidget {
  const ManageTaskScreen({super.key});

  @override
  State<ManageTaskScreen> createState() => _ManageTaskScreenState();
}

class _ManageTaskScreenState extends State<ManageTaskScreen> {
  StreamSubscription<TekkoPushEvent>? _pushSub;
  InterstitialAd? _interstitialAd;
  String _filter = 'todas';
  GetTaskDto? _cachedTaskData;

  @override
  void initState() {
    super.initState();
    _getTaskData();
    _pushSub = FirebaseMessageService.pushEvents.listen((event) {
      if (mounted &&
          (event.type == 'TASK_COMPLETED' || event.type == 'LEVEL_UP')) {
        _getTaskData();
      }
    });
  }

  @override
  void dispose() {
    _pushSub?.cancel();
    _interstitialAd?.dispose();
    super.dispose();
  }

  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialAd?.setImmersiveMode(true);
          _interstitialAd?.fullScreenContentCallback =
              FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) => ad.dispose(),
            onAdFailedToShowFullScreenContent: (ad, _) => ad.dispose(),
          );
          _interstitialAd?.show();
        },
        onAdFailedToLoad: (_) {},
      ),
    );
  }

  Future<void> _getTaskData() async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      context.read<TaskBloc>().add(TaskGetRequested(token: token));
    } catch (_) {
      if (!mounted) return;
      TekkoTopNotice.error(context, 'No pudimos obtener las tareas.');
    }
  }

  Future<void> _confirmAndDeleteAll() async {
    final confirmed = await showTekkoConfirmDialog(
      context: context,
      title: '¿Borrar todas las tareas?',
      message:
          'Esta acción eliminará todas las tareas matemáticas registradas y no se puede deshacer.',
      confirmLabel: 'Borrar todo',
      icon: Icons.delete_forever_rounded,
      isDestructive: true,
    );

    if (!confirmed || !mounted) return;

    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      context.read<TaskBloc>().add(TaskDeleteRequested(token: token));
      _loadInterstitial();
    } catch (_) {
      if (!mounted) return;
      TekkoTopNotice.error(context, 'No se pudieron eliminar las tareas.');
    }
  }

  String _getEmptyMessage() {
    switch (_filter) {
      case 'completadas':
        return 'Todavía no hay tareas completadas en esta lista.';
      case 'pendientes':
        return 'No hay tareas pendientes en este momento.';
      default:
        return 'Crea una operación matemática sencilla para practicar juntos.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskGetSuccess) {
            setState(() => _cachedTaskData = state.tasks);
          } else if (state is TaskSuccess) {
            _getTaskData();
          } else if (state is TaskDeleteSuccess) {
            TekkoTopNotice.success(context, 'Todas las tareas fueron eliminadas.');
            _getTaskData();
          } else if (state is TaskError) {
            if (_cachedTaskData != null) {
              TekkoTopNotice.warning(context, state.message);
            } else {
              TekkoTopNotice.error(context, state.message);
            }
          }
        },
        child: Column(
          children: [
            TekkoHeaderBar(
              title: 'Gestión de Tareas',
              subtitle: 'Operaciones y desafíos matemáticos',
              trailing: PopupMenuButton<String>(
                tooltip: 'Más opciones',
                color: AppColors.surfaceWarm,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppColors.brandOrange,
                ),
                onSelected: (value) {
                  if (value == 'delete_all') {
                    _confirmAndDeleteAll();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem<String>(
                    value: 'delete_all',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.dangerRed,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Borrar todo',
                          style: TextStyle(
                            color: AppColors.dangerRed,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<TaskBloc, TaskState>(
                builder: (context, state) {
                  if (state is TaskLoading && _cachedTaskData == null) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.brandChocolate,
                      ),
                    );
                  }

                  if (state is TaskError && _cachedTaskData == null) {
                    return TekkoEmptyState(
                      icon: Icons.cloud_off_rounded,
                      title: 'No pudimos cargar las tareas',
                      message: state.message,
                      actionLabel: 'Reintentar',
                      onAction: _getTaskData,
                    );
                  }

                  final taskData = state is TaskGetSuccess
                      ? state.tasks
                      : _cachedTaskData;

                  if (taskData != null) {
                    final pendingTasks = taskData.pendingTasks;
                    final totalTasks = taskData.taskList.length;
                    final completedTasks = totalTasks - pendingTasks;

                    final filteredTasks = taskData.taskList.where((task) {
                      if (_filter == 'completadas') {
                        return task.iscompleted == true;
                      }
                      if (_filter == 'pendientes') {
                        return task.iscompleted == false;
                      }
                      return true;
                    }).toList();

                    return CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: AdultTaskSummaryBar(
                            pendingCount: pendingTasks,
                            completedCount: completedTasks,
                            selectedFilter: _filter,
                            onFilterChanged: (next) =>
                                setState(() => _filter = next),
                            onCreateTask: () =>
                                context.pushNamed('createTask'),
                          ),
                        ),
                        if (filteredTasks.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: TekkoEmptyState(
                              lottieAsset: 'assets/animations/dogChill.json',
                              title: 'Sin tareas en esta vista',
                              message: _getEmptyMessage(),
                              actionLabel: 'Asignar tarea',
                              onAction: () => context.pushNamed('createTask'),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate(
                                (context, index) => AdultMathTaskCard(
                                  task: filteredTasks[index],
                                ),
                                childCount: filteredTasks.length,
                              ),
                            ),
                          ),
                      ],
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
