import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/books/book_card.dart';
import 'package:tekko/components/books/book_kid_header.dart';
import 'package:tekko/components/books/filter_niveles_kid.dart';
import 'package:tekko/components/common/tekko_confirm_dialog.dart';
import 'package:tekko/components/common/tekko_empty_state.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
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

class _BooksKidScreenState extends State<BooksKidScreen>
    with TickerProviderStateMixin {
  int selectedLevel = 1;
  int currentPage = 1;
  bool isLoadingMore = false;
  bool _pendingReset = false;
  String? _loadErrorMessage;

  List<BooksKid> paginatedBooks = [];
  bool hasMore = true;

  late final AnimationController sparkleController;

  @override
  void initState() {
    super.initState();
    sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _getExperienceData();
    _fetchPaginatedBooks(reset: true);
  }

  @override
  void dispose() {
    sparkleController.dispose();
    super.dispose();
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
          'Completa actividades del día y tareas matemáticas para subir al Nivel $requiredLevel y desbloquear estos cuentos.',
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
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final expState = context.watch<ExperienceBloc>().state;
    final level =
        expState is ExperienceLoaded ? expState.experience.level : 1;

    return Stack(
      children: [
        Positioned(
          top: 0,
          child: FadeInDown(
            duration: const Duration(milliseconds: 600),
            child: Image.asset(
              'assets/images/topTitleAccount.png',
              width: size.width,
              fit: BoxFit.cover,
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BookKidHeader(
                  level: level,
                  sparkleController: sparkleController,
                ),
                const SizedBox(height: 22),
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
                          _fetchPaginatedBooks(reset: true, clearCurrent: true);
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
                else if (paginatedBooks.isEmpty && _loadErrorMessage != null)
                  TekkoEmptyState(
                    icon: Icons.cloud_off_rounded,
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
                        'Prueba eligiendo otro nivel o vuelve a revisar pronto.',
                    actionLabel: selectedLevel != 1 ? 'Ver Nivel 1' : null,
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
                          : const Text('Cargar más cuentos'),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
