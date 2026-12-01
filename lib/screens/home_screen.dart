import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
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
import 'package:tekko/features/core/utils/storage_utils.dart';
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
  int _pendingTasks = 0;
  int _pendingActivities = 0;
  int _lastCheckedLevel = 0;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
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
    if (_lastCheckedLevel == currentLevel) return;
    _lastCheckedLevel = currentLevel;

    final savedLevelStr = await StorageUtils.getString('levelCurrent');
    final savedLevel = int.tryParse(savedLevelStr ?? '0') ?? 0;

    if (!mounted) return;
    if (currentLevel > savedLevel && currentLevel >= 2) {
      context.pushNamed('levelUp', extra: currentLevel);
    }

    await StorageUtils.setString('levelCurrent', currentLevel.toString());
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
                final pending = state.tasks.pendingTasks;
                setState(() {
                  _pendingTasks = pending;
                });
                if (pending > 0) {
                  FirebaseMessageService.showLocalNotification(
                    title: 'Hora de jugar y aprender! 🎉',
                    body:
                        '¡Desbloquea tu siguiente nivel resolviendo las operaciones matemáticas!',
                    payload: 'tasks',
                  );
                }
              }
            },
          ),
          BlocListener<ActivityBloc, ActivityState>(
            listener: (context, state) {
              if (state is ActivitiesKidLoadSuccess) {
                final pendingActivities = state.activities
                    .where((activity) => activity.status == 'PENDING')
                    .toList();
                setState(() {
                  _pendingActivities = pendingActivities.length;
                });

                if (pendingActivities.isNotEmpty) {
                  FirebaseMessageService.showLocalNotification(
                    title:
                        'Tienes ${pendingActivities.length} actividades pendientes 🎯',
                    body: '¡No te olvides de completarlas hoy!',
                    payload: 'calendar',
                  );
                }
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
