import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:tekko/components/account/device_role_selector_sheet.dart';
import 'package:tekko/components/common/tekko_confirm_dialog.dart';
import 'package:tekko/components/common/tekko_kid_scenery_background.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/components/home/kid_category_card.dart';
import 'package:tekko/components/home/kid_home_header.dart';
import 'package:tekko/components/home/kid_quick_actions_banner.dart';
import 'package:tekko/data/list_item_home.dart';
import 'package:tekko/features/api/data/bloc/activity/activity_bloc.dart';
import 'package:tekko/features/api/data/bloc/experience/experience_bloc.dart';
import 'package:tekko/features/api/data/bloc/task/task_bloc.dart';
import 'package:tekko/features/api/data/models/device_registration_models.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/features/services/device_session_service.dart';
import 'package:tekko/features/services/firebase_message.dart';
import 'package:tekko/styles/app_colors.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Item> _items = ItemData.getAll();
  final DateTime _selectedDate = DateTime.now();
  StreamSubscription<TekkoPushEvent>? _pushSubscription;
  int _pendingTasks = 0;
  int _pendingActivities = 0;
  int? _knownLevel;

  @override
  void initState() {
    super.initState();
    final currentExpState = context.read<ExperienceBloc>().state;
    if (currentExpState is ExperienceLoaded) {
      _knownLevel = currentExpState.experience.level;
    }
    _loadInitialData();
    _listenPushSync();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybePromptDeviceRole();
    });
  }

  @override
  void dispose() {
    _pushSubscription?.cancel();
    super.dispose();
  }

  void _listenPushSync() {
    _pushSubscription = FirebaseMessageService.pushEvents.listen((event) async {
      if (!mounted) return;
      if (event.type == 'TASK_CREATED') {
        await _getTaskData();
      } else if (event.type == 'ACTIVITY_CREATED') {
        await _getActivityData(_selectedDate);
      } else if (event.type == 'LEVEL_UP') {
        final token = await StorageUtils.getString('token');
        if (mounted && token != null) {
          context
              .read<ExperienceBloc>()
              .add(FetchExperienceEvent(token, forceRefresh: true));
        }
      }
    });
  }

  Future<void> _maybePromptDeviceRole() async {
    if (!mounted) return;
    final alreadyPrompted = await DeviceSessionService.hasPromptedDeviceRole();
    if (alreadyPrompted || !mounted) return;

    final chosenRole = await showTekkoDeviceRoleSheet(context);
    if (!mounted) return;

    if (chosenRole == TekkoDeviceRole.parent) {
      context.go('/adminHome');
    }
  }

  Future<void> _loadInitialData() async {
    await _getTaskData();
    await _getActivityData(_selectedDate);
  }

  Future<void> _getTaskData() async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      context.read<TaskBloc>().add(TaskGetFromHomeRequested(token: token));
    } catch (_) {
      if (!mounted) return;
      TekkoTopNotice.warning(
        context,
        'No pudimos actualizar el resumen de tareas.',
      );
    }
  }

  Future<void> _getActivityData(DateTime date) async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      final dateFilter = DateFormat('yyyy-MM-dd').format(date);
      context
          .read<ActivityBloc>()
          .add(ActivityLoadKidRequested(dateFilter: dateFilter, token: token));
    } catch (_) {
      if (!mounted) return;
      TekkoTopNotice.warning(
        context,
        'No pudimos cargar las actividades de hoy.',
      );
    }
  }

  Future<void> _checkForLevelUp(int currentLevel) async {
    final previousLevel = _knownLevel;
    _knownLevel = currentLevel;
    await StorageUtils.setString('levelCurrent', currentLevel.toString());

    // Solo celebramos subida de nivel si ya conocíamos un nivel previo real en sesión
    // y el usuario está viendo Home activamente (las pantallas hijas celebran por su cuenta).
    if (!mounted) return;
    final isVisibleHome = ModalRoute.of(context)?.isCurrent == true;
    if (isVisibleHome && previousLevel != null && currentLevel > previousLevel) {
      context.pushNamed('levelUp', extra: currentLevel);
    }
  }

  Future<void> _handleLockedCategoryTap(Item item) async {
    final cleanTitle =
        item.title.replaceAll('\n', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    final goActivities = await showTekkoConfirmDialog(
      context: context,
      title: 'Se desbloquea en Nivel ${item.level}',
      message:
          'Completa actividades del día o tareas junto a tu familia para ganar experiencia y abrir «$cleanTitle».',
      confirmLabel: 'Ir a Actividades',
      cancelLabel: 'Seguir aquí',
      icon: Icons.lock_open_rounded,
    );

    if (goActivities && mounted) {
      context.push('/activity');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount = screenWidth >= 600 ? 3 : 2;
    final totalPending = _pendingTasks + _pendingActivities;

    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: MultiBlocListener(
        listeners: [
          BlocListener<TaskBloc, TaskState>(
            listener: (context, state) {
              if (state is TaskGetHomeSuccess) {
                setState(() {
                  _pendingTasks = state.tasks.pendingTasks;
                });
              } else if (state is TaskGetSuccess) {
                setState(() {
                  _pendingTasks = state.tasks.pendingTasks;
                });
              }
            },
          ),
          BlocListener<ActivityBloc, ActivityState>(
            listener: (context, state) {
              if (state is ActivitiesKidLoadSuccess) {
                final pendingCount = state.activities
                    .where((activity) => activity.status == 'PENDING')
                    .length;
                setState(() {
                  _pendingActivities = pendingCount;
                });
              }
            },
          ),
          BlocListener<ExperienceBloc, ExperienceState>(
            listener: (context, state) {
              if (state is ExperienceLoaded) {
                _checkForLevelUp(state.experience.level);
              }
            },
          ),
        ],
        child: TekkoKidSceneryBackground(
          child: Column(
            children: [
              const KidHomeHeader(),
              Expanded(
                child: BlocBuilder<ExperienceBloc, ExperienceState>(
                  builder: (context, state) {
                    final levelCurrent = state is ExperienceLoaded
                        ? state.experience.level
                        : 1;

                    return CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: KidQuickActionsBanner(
                            pendingCount: totalPending,
                            onCommunicateTap: () =>
                                context.push('/word-screen/1/Frases'),
                            onTodayActivityTap: () => context.push('/activity'),
                          ),
                        ),
                        const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(18, 2, 18, 10),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.pets_rounded,
                                  size: 18,
                                  color: AppColors.brandChocolate,
                                ),
                                SizedBox(width: 7),
                                Text(
                                  'Pictogramas para comunicar',
                                  style: TextStyle(
                                    fontSize: 17.5,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (state is ExperienceLoading)
                          const SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.brandChocolate,
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
                            sliver: SliverGrid(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                childAspectRatio: 1.04,
                                mainAxisSpacing: 14,
                                crossAxisSpacing: 14,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (context, index) {
                                  final item = _items[index];
                                  final isLocked = levelCurrent < item.level;
                                  final cleanTitle = item.title
                                      .replaceAll('\n', ' ')
                                      .replaceAll(RegExp(r'\s+'), ' ')
                                      .trim();

                                  return KidCategoryCard(
                                    id: item.id,
                                    imagePath: item.imagePath,
                                    title: item.title,
                                    requiredLevel: item.level,
                                    isLocked: isLocked,
                                    onTap: () {
                                      if (isLocked) {
                                        _handleLockedCategoryTap(item);
                                      } else {
                                        context.push(
                                          '/word-screen/${item.id}/${Uri.encodeComponent(cleanTitle)}',
                                        );
                                      }
                                    },
                                  );
                                },
                                childCount: _items.length,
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
      ),
    );
  }
}
