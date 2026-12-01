import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/components/books/book_card.dart';
import 'package:tekko/components/books/filter_niveles_kid.dart';
import 'package:tekko/components/books/level_info_button.dart';
import 'package:tekko/components/common/tekko_confirm_dialog.dart';
import 'package:tekko/components/common/tekko_empty_state.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/common/tekko_kid_scenery_background.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/components/home/kid_experience_capsule.dart';
import 'package:tekko/features/api/data/bloc/book/book_bloc.dart';
import 'package:tekko/features/api/data/bloc/experience/experience_bloc.dart';
import 'package:tekko/features/api/data/models/get_book_kid_dto.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class BooksKidScreen extends StatefulWidget {
  const BooksKidScreen({super.key});

  @override
  State<BooksKidScreen> createState() => _BooksKidScreenState();
}

class _BooksKidScreenState extends State<BooksKidScreen> {
  int selectedLevel = 1;
  int currentPage = 1;
  bool isLoadingMore = false;
  bool _pendingReset = false;
  String? _loadErrorMessage;

  List<BooksKid> paginatedBooks = [];
  bool hasMore = true;

  @override
  void initState() {
    super.initState();
    _getExperienceData();
    _fetchPaginatedBooks(reset: true);
  }

  Future<void> _fetchPaginatedBooks({
    bool reset = false,
    bool clearCurrent = false,
  }) async {
    final token = await StorageUtils.getString('token');
    if (!mounted || token == null) return;

    if (reset) {
      currentPage = 1;
      _pendingReset = true;
      hasMore = true;
      if (clearCurrent) {
        paginatedBooks.clear();
      }
    }

    if (!hasMore) return;

    setState(() {
      isLoadingMore = true;
      _loadErrorMessage = null;
    });

    context.read<BookBloc>().add(
          BookKidRequested(
            token: token,
            limit: 3,
            page: currentPage,
            level: selectedLevel,
          ),
        );
  }

  Future<void> _getExperienceData() async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      context.read<ExperienceBloc>().add(FetchExperienceEvent(token));
    } catch (_) {}
  }

  Future<void> _showLockedLevelDialog(int requiredLevel) async {
    final goActivities = await showTekkoConfirmDialog(
      context: context,
      title: 'Cuentos de Nivel $requiredLevel',
      message:
          'Suma más estrellitas XP completando actividades y juegos para abrir los cuentos de Nivel $requiredLevel.',
      confirmLabel: 'Ir a Juegos',
      cancelLabel: 'Seguir aquí',
      icon: Icons.lock_open_rounded,
    );

    if (goActivities && mounted) {
      context.push('/activity');
    }
  }

  @override
  Widget build(BuildContext context) {
    final expState = context.watch<ExperienceBloc>().state;
    final level = expState is ExperienceLoaded ? expState.experience.level : 1;
    final currentExp =
        expState is ExperienceLoaded ? expState.experience.exp : 0;
    final expNextLevel =
        expState is ExperienceLoaded ? expState.experience.expNextlevel : 40;

    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: MultiBlocListener(
        listeners: [
          BlocListener<BookBloc, BookState>(
            listener: (context, state) {
              if (state is BookKidGetSuccess) {
                setState(() {
                  hasMore = state.booksList.hasMore;
                  if (_pendingReset) {
                    paginatedBooks = List.of(state.booksList.booksListData);
                    _pendingReset = false;
                  } else {
                    paginatedBooks.addAll(state.booksList.booksListData);
                  }
                  isLoadingMore = false;
                  _loadErrorMessage = null;
                });
              }

              if (state is BookError) {
                setState(() {
                  if (!isLoadingMore) return;
                  if (!_pendingReset && currentPage > 1) {
                    currentPage--;
                  }
                  _pendingReset = false;
                  isLoadingMore = false;
                  _loadErrorMessage = state.message;
                });
                if (paginatedBooks.isNotEmpty) {
                  TekkoTopNotice.warning(context, state.message);
                } else {
                  TekkoTopNotice.error(context, state.message);
                }
              }
            },
          ),
          BlocListener<ExperienceBloc, ExperienceState>(
            listener: (context, state) {
              if (state is ExperienceError) {
                TekkoTopNotice.warning(context, state.message);
              }
            },
          ),
        ],
        child: TekkoKidSceneryBackground(
          child: Column(
            children: [
              TekkoHeaderBar(
                title: 'Mis Cuentos',
                subtitle: 'Historias mágicas para leer juntos',
                showMascotBadge: true,
                trailing: LevelInfoButton(btnTitle: 'Nivel $level'),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tarjeta tierna de progreso de lectura con estrellitas XP
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF6A340F),
                              AppColors.brandChocolate,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFF391904),
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: KidExperienceCapsule(
                          level: level,
                          currentExp: currentExp,
                          expNextLevel: expNextLevel,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(5, (i) {
                            final nivel = i + 1;
                            return FilterNivelesKid(
                              label: 'Nivel $nivel',
                              nivelFiltro: nivel,
                              currentLevel: level,
                              selectedLevel: selectedLevel,
                              onSelected: () {
                                if (selectedLevel == nivel) return;
                                setState(() {
                                  selectedLevel = nivel;
                                });
                                _fetchPaginatedBooks(
                                  reset: true,
                                  clearCurrent: true,
                                );
                              },
                              onLockedTap: () => _showLockedLevelDialog(nivel),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (paginatedBooks.isEmpty && isLoadingMore)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.brandChocolate,
                            ),
                          ),
                        )
                      else if (paginatedBooks.isEmpty &&
                          _loadErrorMessage != null)
                        TekkoEmptyState(
                          lottieAsset: 'assets/animations/dogChill.json',
                          title: 'No pudimos cargar los cuentos',
                          message: _loadErrorMessage!,
                          actionLabel: 'Reintentar',
                          onAction: () => _fetchPaginatedBooks(reset: true),
                        )
                      else if (paginatedBooks.isEmpty)
                        TekkoEmptyState(
                          lottieAsset: 'assets/animations/dogChill.json',
                          title: 'Aún no hay cuentos en este nivel',
                          message:
                              'Prueba eligiendo otro nivel o vuelve a revisar muy pronto.',
                          actionLabel:
                              selectedLevel != 1 ? 'Ver Nivel 1' : null,
                          onAction: selectedLevel != 1
                              ? () {
                                  setState(() => selectedLevel = 1);
                                  _fetchPaginatedBooks(
                                    reset: true,
                                    clearCurrent: true,
                                  );
                                }
                              : null,
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: paginatedBooks.length,
                          itemBuilder: (context, index) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: BookCard(book: paginatedBooks[index]),
                          ),
                        ),
                      if (hasMore && paginatedBooks.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: TekkoTactileButton(
                            label: isLoadingMore
                                ? 'Cargando cuentos…'
                                : 'Ver más cuentos',
                            icon: Icons.auto_stories_rounded,
                            variant: TekkoButtonVariant.coral,
                            loading: isLoadingMore,
                            onPressed: () {
                              currentPage++;
                              _fetchPaginatedBooks();
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
