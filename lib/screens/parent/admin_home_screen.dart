import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tekko/components/admin/custom_calendar.dart';
import 'package:tekko/components/admin/home/adult_date_and_filter_bar.dart';
import 'package:tekko/components/admin/home/adult_progress_summary_card.dart';
import 'package:tekko/components/admin/task_card.dart';
import 'package:tekko/components/common/tekko_empty_state.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/features/api/data/bloc/activity/activity_bloc.dart';
import 'package:tekko/features/api/data/bloc/experience/experience_bloc.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  late DateTime _selectedDate;
  String _filter = 'All';
  bool _showMonthlyCalendar = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await _getExperienceData();
    await _getActivityData();
  }

  Future<void> _getExperienceData() async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      context.read<ExperienceBloc>().add(FetchExperienceEvent(token));
    } catch (_) {}
  }

  Future<void> _getActivityData() async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      final dateFilter = DateFormat('yyyy-MM-dd').format(_selectedDate);

      context.read<ActivityBloc>().add(
            ActivitiesLoadRequested(
              dateFilter: dateFilter,
              token: token,
              statusFilter: _filter == 'All' ? null : _filter,
            ),
          );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudieron cargar las actividades')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final expState = context.watch<ExperienceBloc>().state;
    final level = expState is ExperienceLoaded ? expState.experience.level : 1;
    final currentExp =
        expState is ExperienceLoaded ? expState.experience.exp : 0;
    final nextExp =
        expState is ExperienceLoaded ? expState.experience.expNextlevel : 40;

    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: BlocListener<ActivityBloc, ActivityState>(
        listener: (context, state) {
          if (state is ActivitySuccess) {
            _getActivityData();
          }
        },
        child: Column(
          children: [
            const TekkoHeaderBar(
              title: 'Panel Familiar',
              subtitle: 'Actividades y progreso del día',
            ),
            Expanded(
              child: BlocBuilder<ActivityBloc, ActivityState>(
                builder: (context, state) {
                  int pendingCount = 0;
                  int completedCount = 0;
                  if (state is ActivitiesLoadSuccess) {
                    for (final a in state.activities) {
                      if (a.status == 'COMPLETED') {
                        completedCount++;
                      } else {
                        pendingCount++;
                      }
                    }
                  }

                  return CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: AdultProgressSummaryCard(
                          level: level,
                          currentExp: currentExp,
                          nextLevelExp: nextExp,
                          pendingToday: pendingCount,
                          completedToday: completedCount,
                          onAssignTap: () =>
                              context.pushNamed('createActivity'),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: AdultDateAndFilterBar(
                          selectedDate: _selectedDate,
                          selectedFilter: _filter,
                          isCalendarExpanded: _showMonthlyCalendar,
                          onToggleCalendar: () {
                            setState(() {
                              _showMonthlyCalendar = !_showMonthlyCalendar;
                            });
                          },
                          onSelectToday: () {
                            setState(() {
                              _selectedDate = DateTime.now();
                              _showMonthlyCalendar = false;
                            });
                            _getActivityData();
                          },
                          onFilterChanged: (newFilter) {
                            setState(() => _filter = newFilter);
                            _getActivityData();
                          },
                        ),
                      ),
                      if (_showMonthlyCalendar)
                        SliverToBoxAdapter(
                          child: CustomCalendar(
                            initialSelectedDate: _selectedDate,
                            onDateSelected: (date) {
                              setState(() {
                                _selectedDate = date;
                                _showMonthlyCalendar = false;
                              });
                              _getActivityData();
                            },
                          ),
                        ),
                      if (state is ActivityLoading)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.brandChocolate,
                            ),
                          ),
                        )
                      else if (state is ActivityError)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: TekkoEmptyState(
                            icon: Icons.cloud_off_rounded,
                            title: 'Error al cargar actividades',
                            message: state.message,
                            actionLabel: 'Reintentar',
                            onAction: _getActivityData,
                          ),
                        )
                      else if (state is ActivitiesLoadSuccess &&
                          state.activities.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: TekkoEmptyState(
                            icon: Icons.event_available_rounded,
                            title: 'Sin actividades para esta vista',
                            message:
                                'Prepara una actividad guiada para compartir hoy en familia.',
                            actionLabel: 'Asignar actividad',
                            onAction: () =>
                                context.pushNamed('createActivity'),
                          ),
                        )
                      else if (state is ActivitiesLoadSuccess)
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final activity = state.activities[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: TaskCard(
                                    title: activity.titleActivity,
                                    description: activity.descriptionActivity,
                                    xp: activity.experienceActivity,
                                    startTime: activity.startActivityTime,
                                    endTime: activity.expirationActivityTime,
                                    completed: activity.status == 'COMPLETED',
                                  ),
                                );
                              },
                              childCount: state.activities.length,
                            ),
                          ),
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
