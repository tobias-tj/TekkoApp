import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tekko/styles/app_colors.dart';

class AdultDateAndFilterBar extends StatelessWidget {
  final DateTime selectedDate;
  final String selectedFilter;
  final bool isCalendarExpanded;
  final VoidCallback onToggleCalendar;
  final VoidCallback onSelectToday;
  final ValueChanged<String> onFilterChanged;

  const AdultDateAndFilterBar({
    super.key,
    required this.selectedDate,
    required this.selectedFilter,
    required this.isCalendarExpanded,
    required this.onToggleCalendar,
    required this.onSelectToday,
    required this.onFilterChanged,
  });

  bool get _isToday {
    final now = DateTime.now();
    return now.year == selectedDate.year &&
        now.month == selectedDate.month &&
        now.day == selectedDate.day;
  }

  String _formatDateLabel() {
    final formatted = DateFormat('EEEE d \'de\' MMMM', 'es').format(selectedDate);
    final capitalized = formatted.isEmpty
        ? formatted
        : '${formatted[0].toUpperCase()}${formatted.substring(1)}';
    return _isToday ? 'Hoy · $capitalized' : capitalized;
  }

  @override
  Widget build(BuildContext context) {
    const filters = [
      ('All', 'Todas'),
      ('PENDING', 'Pendientes'),
      ('COMPLETED', 'Completadas'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _formatDateLabel(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (!_isToday)
                TextButton(
                  onPressed: onSelectToday,
                  child: const Text('Ir a hoy'),
                ),
              OutlinedButton.icon(
                onPressed: onToggleCalendar,
                style: OutlinedButton.styleFrom(
                  backgroundColor: isCalendarExpanded
                      ? AppColors.brandChocolate
                      : AppColors.surfaceWarm,
                  foregroundColor:
                      isCalendarExpanded ? Colors.white : AppColors.textPrimary,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: Icon(
                  isCalendarExpanded
                      ? Icons.expand_less_rounded
                      : Icons.calendar_month_rounded,
                  size: 18,
                ),
                label: Text(
                  isCalendarExpanded ? 'Ocultar mes' : 'Calendario',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: filters.map((entry) {
                final value = entry.$1;
                final label = entry.$2;
                final isSelected = selectedFilter == value;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: isSelected,
                    onSelected: (_) => onFilterChanged(value),
                    selectedColor: AppColors.brandChocolate,
                    backgroundColor: AppColors.surfaceWarm,
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.brandChocolate
                          : AppColors.borderSoft,
                    ),
                    labelStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                    showCheckmark: false,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
