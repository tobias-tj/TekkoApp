import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/books/parent/adult_book_progress_banner.dart';
import 'package:tekko/components/books/parent/book_card_parent.dart';
import 'package:tekko/components/books/parent/filter_niveles_parent.dart';
import 'package:tekko/components/common/tekko_confirm_dialog.dart';
import 'package:tekko/components/common/tekko_empty_state.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/features/api/data/bloc/book/book_bloc.dart';
import 'package:tekko/features/api/data/bloc/experience/experience_bloc.dart';
import 'package:tekko/features/api/data/models/get_book_dto.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class AdminBooksScreen extends StatefulWidget {
  const AdminBooksScreen({super.key});

  @override
  State<AdminBooksScreen> createState() => _AdminBooksScreenState();
}

class _AdminBooksScreenState extends State<AdminBooksScreen> {
  int selectedLevel = 1;
  int currentPage = 1;
  bool isLoadingMore = false;
  bool _pendingReset = false;
  String? _loadErrorMessage;

  List<Books> paginatedBooks = [];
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
          BookGetRequested(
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

  Future<void> _showLevelInfoModal() async {
    final goAssign = await showTekkoConfirmDialog(
      context: context,
      title: '¿Cómo se desbloquean libros?',
      message:
          'Al completar actividades diarias y tareas matemáticas, tu hijo suma experiencia y abre cuentos de niveles superiores.',
      confirmLabel: 'Asignar actividad',
      cancelLabel: 'Cerrar',
      icon: Icons.emoji_events_rounded,
    );
    if (goAssign && mounted) {
      context.pushNamed('createActivity');
    }
  }

  Future<void> _showLockedLevelDialog(int requiredLevel) async {
    final goAssign = await showTekkoConfirmDialog(
      context: context,
      title: 'Sección de Nivel $requiredLevel',
      message:
          'Esta colección se habilitará cuando alcancen el Nivel $requiredLevel.',
      confirmLabel: 'Asignar tarea',
      cancelLabel: 'Entendido',
      icon: Icons.lock_outline_rounded,
    );
    if (goAssign && mounted) {
      context.pushNamed('createTask');
    }
  }

  @override
  Widget build(BuildContext context) {
    final expState = context.watch<ExperienceBloc>().state;
    final level = expState is ExperienceLoaded ? expState.experience.level : 1;
    final exp = expState is ExperienceLoaded ? expState.experience.exp : 0;
    final nextExp =
        expState is ExperienceLoaded ? expState.experience.expNextlevel : 40;

    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: MultiBlocListener(
        listeners: [
          BlocListener<BookBloc, BookState>(
            listener: (context, state) {
              if (state is BookGetSuccess) {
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

              if (state is BlockBookSuccess) {
                TekkoTopNotice.success(
                  context,
                  'El cuento ahora está oculto en Modo Niño.',
                );
                _fetchPaginatedBooks(reset: true);
              } else if (state is DeleteBlockBookSuccess) {
                TekkoTopNotice.success(
                  context,
                  'El cuento vuelve a estar visible en Modo Niño.',
                );
                _fetchPaginatedBooks(reset: true);
              }

              if (state is BookBlockError) {
                TekkoTopNotice.error(context, state.message);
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
        child: Column(
          children: [
            const TekkoHeaderBar(
              title: 'Gestión de Libros',
              subtitle: 'Elige qué cuentos están visibles en Modo Niño',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AdultBookProgressBanner(
                      level: level,
                      exp: exp,
                      missingExp: nextExp,
                      onInfoTap: _showLevelInfoModal,
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(5, (i) {
                          final nivel = i + 1;
                          return FilterNivelesParent(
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
                    const SizedBox(height: 12),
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
                        icon: Icons.cloud_off_rounded,
                        title: 'No pudimos cargar los libros',
                        message: _loadErrorMessage!,
                        actionLabel: 'Reintentar',
                        onAction: () => _fetchPaginatedBooks(reset: true),
                      )
                    else if (paginatedBooks.isEmpty)
                      TekkoEmptyState(
                        icon: Icons.menu_book_rounded,
                        title: 'Sin libros en este nivel',
                        message:
                            'No se encontraron cuentos cargados para esta sección.',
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
                          child: BookCardParent(book: paginatedBooks[index]),
                        ),
                      ),
                    if (hasMore && paginatedBooks.isNotEmpty)
                      Center(
                        child: ElevatedButton(
                          onPressed: isLoadingMore
                              ? null
                              : () {
                                  currentPage++;
                                  _fetchPaginatedBooks();
                                },
                          child: isLoadingMore
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Cargar más libros'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
