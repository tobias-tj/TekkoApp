import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/features/api/data/models/get_book_kid_dto.dart';
import 'package:tekko/styles/app_colors.dart';
import 'package:tekko/utils/kid_read_lok.dart';

class BookCard extends StatefulWidget {
  final BooksKid book;
  const BookCard({super.key, required this.book});

  @override
  State<BookCard> createState() => _BookCardState();
}

class _BookCardState extends State<BookCard> {
  bool isLoading = false;

  void _openBook() {
    if (isLoading || KidReadLock.isOpeningBook) return;

    setState(() => isLoading = true);
    KidReadLock.isOpeningBook = true;

    context.push('/bookRender', extra: widget.book.libroId).whenComplete(() {
      KidReadLock.isOpeningBook = false;
      if (mounted) {
        setState(() => isLoading = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF5),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFFE7C294), width: 1.8),
        boxShadow: [
          const BoxShadow(
            color: Color(0xFFE0B27B),
            offset: Offset(0, 5),
          ),
          BoxShadow(
            color: AppColors.brandChocolate.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE6BA82), width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.brandChocolate.withValues(alpha: 0.14),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                book.portada,
                width: 108,
                height: 154,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 108,
                  height: 154,
                  color: const Color(0xFFFFE8BD),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.auto_stories_rounded,
                    size: 42,
                    color: AppColors.brandChocolate,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBC2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 13,
                        color: Color(0xFFD98711),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Cuento ilustrado',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandChocolate,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  book.titulo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18.5,
                    fontWeight: FontWeight.w900,
                    height: 1.18,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  book.descripcion,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.32,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                TekkoTactileButton(
                  label: isLoading ? 'Abriendo…' : 'Leer cuento',
                  icon: Icons.menu_book_rounded,
                  variant: TekkoButtonVariant.gold,
                  loading: isLoading,
                  onPressed: _openBook,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
