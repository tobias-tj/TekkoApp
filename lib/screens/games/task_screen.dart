import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/common/tekko_empty_state.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/common/tekko_kid_scenery_background.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/components/games/kid_math_task_card.dart';
import 'package:tekko/features/api/data/bloc/task/task_bloc.dart';
import 'package:tekko/features/api/data/models/get_task_dto.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/features/services/firebase_message.dart';
import 'package:tekko/styles/app_colors.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  StreamSubscription<TekkoPushEvent>? _pushSub;
  List<Tasks>? _cachedTasks;

  @override
  void initState() {
    super.initState();
    _getTaskData();
    _pushSub = FirebaseMessageService.pushEvents.listen((event) {
      if (mounted && event.type == 'TASK_CREATED') {
        _getTaskData();
      }
    });
  }

  @override
  void dispose() {
    _pushSub?.cancel();
    super.dispose();
  }

  Future<void> _getTaskData() async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      context.read<TaskBloc>().add(TaskGetRequested(token: token));
    } catch (_) {
      if (!mounted) return;
      TekkoTopNotice.error(context, 'No pudimos obtener tus tareas.');
    }
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/activity');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskGetSuccess) {
            setState(() {
              _cachedTasks = state.tasks.taskList
                  .where((task) => task.iscompleted == false)
                  .toList();
            });
          } else if (state is TaskUpdateSuccess) {
            _getTaskData();
          } else if (state is TaskError && _cachedTasks != null) {
            TekkoTopNotice.warning(context, state.message);
          }
        },
        child: TekkoKidSceneryBackground(
          child: Column(
            children: [
              TekkoHeaderBar(
                title: 'Retos Matemáticos',
                subtitle: 'Resuelve y suma estrellitas XP',
                showBack: true,
                onBack: _handleBack,
              ),
              Expanded(
                child: BlocBuilder<TaskBloc, TaskState>(
                  builder: (context, state) {
                    if (state is TaskLoading && _cachedTasks == null) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.brandChocolate,
                        ),
                      );
                    }

                    if (state is TaskError && _cachedTasks == null) {
                      return TekkoEmptyState(
                        lottieAsset: 'assets/animations/dogChill.json',
                        title: 'No pudimos cargar tus tareas',
                        message: state.message,
                        actionLabel: 'Reintentar',
                        onAction: _getTaskData,
                      );
                    }

                    final tasks = state is TaskGetSuccess
                        ? state.tasks.taskList
                            .where((task) => task.iscompleted == false)
                            .toList()
                        : _cachedTasks;

                    if (tasks != null) {
                      if (tasks.isEmpty) {
                        return TekkoEmptyState(
                          lottieAsset: 'assets/animations/dogChill.json',
                          title: '¡Completaste todas tus tareas!',
                          message:
                              '¡Muy bien hecho! Puedes elegir otro juego o explorar tus cuentos.',
                          actionLabel: 'Volver a Juegos',
                          onAction: _handleBack,
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          return KidMathTaskCard(
                            task: task,
                            onTap: () async {
                              final updated = await context.pushNamed<bool>(
                                'answerTask',
                                extra: task,
                              );
                              if (updated == true && mounted) {
                                setState(() {
                                  _cachedTasks?.removeWhere(
                                    (item) => item.taskid == task.taskid,
                                  );
                                });
                                await _getTaskData();
                              }
                            },
                          );
                        },
                      );
                    }

                    return const SizedBox.shrink();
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
