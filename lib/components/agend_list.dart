import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tekko/components/calendar/kid_agenda_item_card.dart';
import 'package:tekko/components/common/tekko_empty_state.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/components/show_dialog_action.dart';
import 'package:tekko/features/api/data/bloc/activity/activity_bloc.dart';
import 'package:tekko/features/api/data/bloc/experience/experience_bloc.dart';
import 'package:tekko/features/api/data/models/activity_kid_dto.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/features/services/firebase_message.dart';
import 'package:tekko/styles/app_colors.dart';

class AgendList extends StatefulWidget {
  final DateTime? selectedDate;

  const AgendList({super.key, required this.selectedDate});

  @override
  State<AgendList> createState() => _AgendListState();
}

class _AgendListState extends State<AgendList> {
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<TekkoPushEvent>? _pushSub;
  List<ActivityKidDto> _cachedActivities = const [];
  bool _hasLoadedOnce = false;
  int? _updatingActivityId;
  final Set<int> _completedIds = <int>{};

  List<ActivityKidDto> _sortPendingFirst(List<ActivityKidDto> items) {
    final pending = <ActivityKidDto>[];
    final completed = <ActivityKidDto>[];
    for (final item in items) {
      if (item.status == 'COMPLETED') {
        completed.add(item);
      } else {
        pending.add(item);
      }
    }
    return [...pending, ...completed];
  }

  @override
  void initState() {
    super.initState();
    if (widget.selectedDate != null) {
      _getActivityData(widget.selectedDate!);
    }
    _pushSub = FirebaseMessageService.pushEvents.listen((event) {
      if (mounted &&
          event.type == 'ACTIVITY_CREATED' &&
          widget.selectedDate != null) {
        _getActivityData(widget.selectedDate!);
      }
    });
  }

  @override
  void didUpdateWidget(covariant AgendList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate &&
        widget.selectedDate != null) {
      _cachedActivities = const [];
      _hasLoadedOnce = false;
      _getActivityData(widget.selectedDate!);
    }
  }

  @override
  void dispose() {
    _pushSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _getActivityData(DateTime selectedDate) async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      final dateFilter = DateFormat('yyyy-MM-dd').format(selectedDate);
      context
          .read<ActivityBloc>()
          .add(ActivityLoadKidRequested(dateFilter: dateFilter, token: token));
    } catch (_) {
      if (!mounted) return;
      TekkoTopNotice.error(context, 'No pudimos cargar las actividades.');
    }
  }

  Future<void> _completeActivity(int activityId) async {
    if (_updatingActivityId != null || _completedIds.contains(activityId)) {
      return;
    }
    final alreadyCompleted = _cachedActivities.any(
      (item) => item.activityId == activityId && item.status == 'COMPLETED',
    );
    if (alreadyCompleted) return;

    setState(() => _updatingActivityId = activityId);
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) {
        if (mounted) setState(() => _updatingActivityId = null);
        return;
      }
      context.read<ActivityBloc>().add(
            ActivityUpdateLoadRequested(activityId: activityId, token: token),
          );
    } catch (_) {
      if (!mounted) return;
      setState(() => _updatingActivityId = null);
      TekkoTopNotice.error(context, 'No se pudo actualizar la actividad.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: BlocListener<ActivityBloc, ActivityState>(
        listener: (context, state) async {
          if (state is ActivitiesKidLoadSuccess) {
            final sorted = _sortPendingFirst(state.activities);
            setState(() {
              _cachedActivities = sorted;
              _hasLoadedOnce = true;
              _updatingActivityId = null;
              _completedIds
                ..clear()
                ..addAll(
                  sorted
                      .where((item) => item.status == 'COMPLETED')
                      .map((item) => item.activityId),
                );
            });
          } else if (state is ActivityUpdateSuccess) {
            final completedId = _updatingActivityId;
            setState(() {
              _updatingActivityId = null;
              if (completedId != null) {
                _completedIds.add(completedId);
                _cachedActivities = _sortPendingFirst(
                  _cachedActivities
                      .map(
                        (item) => item.activityId == completedId
                            ? item.copyWith(status: 'COMPLETED')
                            : item,
                      )
                      .toList(),
                );
              }
            });
            TekkoTopNotice.success(context, state.message);
            final experienceBloc = context.read<ExperienceBloc>();
            final router = GoRouter.of(context);
            final shouldCelebrateLevelUp =
                state.leveledUp && state.experience != null;
            final celebratedLevel = state.experience?.level;

            final token = await StorageUtils.getString('token');
            if (mounted) {
              if (state.experience != null) {
                experienceBloc.add(
                  ApplyExperienceSnapshotEvent(
                    state.experience!,
                    token: token,
                  ),
                );
              } else if (token != null) {
                experienceBloc.add(
                  FetchExperienceEvent(token, forceRefresh: true),
                );
              }
            }

            try {
              await _player.stop();
              await _player.play(AssetSource('sounds/nivel/completed.mp3'));
            } catch (_) {}
            if (widget.selectedDate != null && mounted) {
              await _getActivityData(widget.selectedDate!);
            }
            if (shouldCelebrateLevelUp && celebratedLevel != null && mounted) {
              router.pushNamed('levelUp', extra: celebratedLevel);
            }
          } else if (state is ActivitySuccess && widget.selectedDate != null) {
            _getActivityData(widget.selectedDate!);
          } else if (state is ActivityError) {
            setState(() => _updatingActivityId = null);
            if (_cachedActivities.isNotEmpty) {
              TekkoTopNotice.warning(context, state.message);
            } else {
              TekkoTopNotice.error(context, state.message);
            }
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 4, top: 4, bottom: 8),
                child: Text(
                  'Actividades del día',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Expanded(
                child: BlocBuilder<ActivityBloc, ActivityState>(
                  builder: (context, state) {
                    final rawActivities = state is ActivitiesKidLoadSuccess
                        ? state.activities
                        : _cachedActivities;
                    final activities = _sortPendingFirst(rawActivities);

                    if (state is ActivityError && activities.isEmpty) {
                      return TekkoEmptyState(
                        icon: Icons.cloud_off_rounded,
                        title: 'No pudimos cargar tu agenda',
                        message: state.message,
                        actionLabel: 'Reintentar',
                        onAction: () {
                          if (widget.selectedDate != null) {
                            _getActivityData(widget.selectedDate!);
                          }
                        },
                      );
                    }

                    if (state is ActivitiesKidLoadSuccess ||
                        _hasLoadedOnce ||
                        activities.isNotEmpty) {
                      if (activities.isEmpty) {
                        return TekkoEmptyState(
                          lottieAsset: 'assets/animations/dogChill.json',
                          title: 'Sin actividades para este día',
                          message:
                              'Puedes practicar con juegos o explorar tus pictogramas mientras tanto.',
                          actionLabel: 'Ir a Juegos y Tareas',
                          onAction: () => context.push('/activity'),
                        );
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: activities.length,
                        itemBuilder: (context, index) {
                          final activity = activities[index];
                          final isCompleted = activity.status == 'COMPLETED' ||
                              _completedIds.contains(activity.activityId);
                          return KidAgendaItemCard(
                            activity: activity,
                            isUpdating:
                                _updatingActivityId == activity.activityId,
                            isBusy: _updatingActivityId != null,
                            onComplete: () =>
                                _completeActivity(activity.activityId),
                            onViewDetails: () => showDialogAction(
                              context,
                              activity,
                              onComplete: isCompleted ||
                                      _updatingActivityId != null
                                  ? null
                                  : () =>
                                      _completeActivity(activity.activityId),
                            ),
                          );
                        },
                      );
                    }

                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.brandChocolate,
                      ),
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
