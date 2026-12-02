import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/common/tekko_empty_state.dart';
import 'package:tekko/features/api/data/bloc/book/book_bloc.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class BookRenderScreen extends StatefulWidget {
  final int idBook;
  const BookRenderScreen({super.key, required this.idBook});

  @override
  State<BookRenderScreen> createState() => _BookRenderScreenState();
}

class _BookRenderScreenState extends State<BookRenderScreen> {
  int _currentPage = 0;
  int _totalPages = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _getBookPdf();
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  Future<void> _getBookPdf() async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      context.read<BookBloc>().add(
            BookPdfRequested(token: token, bookId: widget.idBook),
          );
    } catch (_) {}
  }

  void _handleClose() {
    if (context.canPop()) {
      context.pop();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: Stack(
        children: [
          Positioned.fill(
            child: BlocBuilder<BookBloc, BookState>(
              builder: (context, state) {
                if (state is BookGetPdfSuccess) {
                  return SafeArea(
                    child: PDFView(
                      filePath: state.file.path,
                      enableSwipe: true,
                      swipeHorizontal: true,
                      autoSpacing: true,
                      pageFling: true,
                      pageSnap: true,
                      fitEachPage: true,
                      fitPolicy: FitPolicy.BOTH,
                      minZoom: 0.85,
                      maxZoom: 3.5,
                      backgroundColor: AppColors.brandCream,
                      onRender: (pages) {
                        if (!mounted || pages == null) return;
                        setState(() => _totalPages = pages);
                      },
                      onPageChanged: (page, total) {
                        if (!mounted) return;
                        setState(() {
                          _currentPage = page ?? 0;
                          if (total != null) _totalPages = total;
                        });
                      },
                    ),
                  );
                }

                if (state is BookError) {
                  return TekkoEmptyState(
                    icon: Icons.menu_book_rounded,
                    title: 'No se pudo abrir el libro',
                    message: state.message,
                    actionLabel: 'Reintentar',
                    onAction: _getBookPdf,
                  );
                }

                return const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        color: AppColors.brandChocolate,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Abriendo cuento...',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 8,
            left: 12,
            child: SafeArea(
              child: ElevatedButton.icon(
                onPressed: _handleClose,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      AppColors.brandChocolate.withValues(alpha: 0.9),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 42),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Volver'),
              ),
            ),
          ),
          if (_totalPages > 0)
            Positioned(
              top: 8,
              right: 12,
              child: SafeArea(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brandChocolate.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Pág. ${_currentPage + 1} / $_totalPages',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
