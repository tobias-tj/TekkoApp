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
import 'package:tekko/features/api/data/models/activity_kid_dto.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class AgendList extends StatefulWidget {
  final DateTime? selectedDate;

  const AgendList({super.key, required this.selectedDate});

  @override
  State<AgendList> createState() => _AgendListState();
}

class _AgendListState extends State<AgendList> {
  final AudioPlayer _player = AudioPlayer();
  List<ActivityKidDto> _cachedActivities = const [];
  bool _hasLoadedOnce = false;
  int? _updatingActivityId;

  @override
  void initState() {
    super.initState();
    if (widget.selectedDate != null) {
      _getActivityData(widget.selectedDate!);
    }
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
    if (_updatingActivityId == activityId) return;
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
            setState(() {
              _cachedActivities = state.activities;
              _hasLoadedOnce = true;
              _updatingActivityId = null;
            });
          } else if (state is ActivityUpdateSuccess) {
            setState(() => _updatingActivityId = null);
            TekkoTopNotice.success(
              context,
              '¡Actividad completada! Muy buen trabajo.',
            );
            try {
              await _player.stop();
              await _player.play(AssetSource('sounds/nivel/completed.mp3'));
            } catch (_) {}
            if (widget.selectedDate != null && mounted) {
              await _getActivityData(widget.selectedDate!);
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
                    final activities = state is ActivitiesKidLoadSuccess
                        ? state.activities
                        : _cachedActivities;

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
                          return KidAgendaItemCard(
                            activity: activity,
                            onComplete: () =>
                                _completeActivity(activity.activityId),
                            onViewDetails: () =>
                                showDialogAction(context, activity),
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
