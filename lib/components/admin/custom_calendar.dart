import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:tekko/styles/app_colors.dart';

class CustomCalendar extends StatefulWidget {
  final ValueChanged<DateTime> onDateSelected;
  final DateTime? initialSelectedDate;

  const CustomCalendar({
    super.key,
    required this.onDateSelected,
    this.initialSelectedDate,
  });

  @override
  State<CustomCalendar> createState() => _CustomCalendarState();
}

class _CustomCalendarState extends State<CustomCalendar> {
  late DateTime _currentDate;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSelectedDate ?? DateTime.now();
    _currentDate = DateTime(initial.year, initial.month);
    _selectedDate = initial;
    initializeDateFormatting('es');
  }

  @override
  void didUpdateWidget(covariant CustomCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSelectedDate != null &&
        widget.initialSelectedDate != oldWidget.initialSelectedDate) {
      _selectedDate = widget.initialSelectedDate!;
      _currentDate = DateTime(_selectedDate.year, _selectedDate.month);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSoft),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandChocolate.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          const SizedBox(height: 8),
          _buildWeekDays(),
          const SizedBox(height: 4),
          _buildDaysGrid(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final monthText = DateFormat('MMMM yyyy', 'es').format(_currentDate);
    final formattedMonth = monthText.isEmpty
        ? monthText
        : '${monthText[0].toUpperCase()}${monthText.substring(1)}';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 24),
          color: AppColors.brandChocolate,
          onPressed: () => setState(() {
            _currentDate = DateTime(_currentDate.year, _currentDate.month - 1);
          }),
        ),
        Text(
          formattedMonth,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.chevron_right_rounded, size: 24),
          color: AppColors.brandChocolate,
          onPressed: () => setState(() {
            _currentDate = DateTime(_currentDate.year, _currentDate.month + 1);
          }),
        ),
      ],
    );
  }

  Widget _buildWeekDays() {
    final weekDays = DateFormat.E('es').dateSymbols.SHORTWEEKDAYS;
    final orderedWeekDays = [...weekDays.sublist(1), weekDays[0]];

    return Row(
      children: orderedWeekDays
          .map(
            (day) => Expanded(
              child: Center(
                child: Text(
                  day,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildDaysGrid() {
    final firstDayOfMonth = DateTime(_currentDate.year, _currentDate.month, 1);
    final daysInMonth =
        DateTime(_currentDate.year, _currentDate.month + 1, 0).day;
    final startingWeekday = firstDayOfMonth.weekday;
    final now = DateTime.now();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.35,
      ),
      itemCount: daysInMonth + startingWeekday - 1,
      itemBuilder: (context, index) {
        if (index < startingWeekday - 1) return const SizedBox.shrink();

        final day = index - startingWeekday + 2;
        final currentDay = DateTime(_currentDate.year, _currentDate.month, day);
        final isSelected = _selectedDate.year == currentDay.year &&
            _selectedDate.month == currentDay.month &&
            _selectedDate.day == currentDay.day;
        final isToday = currentDay.year == now.year &&
            currentDay.month == now.month &&
            currentDay.day == now.day;

        return GestureDetector(
          onTap: () {
            setState(() => _selectedDate = currentDay);
            widget.onDateSelected(currentDay);
          },
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.brandChocolate : Colors.transparent,
              border: isToday && !isSelected
                  ? Border.all(color: AppColors.brandChocolateSoft, width: 1.5)
                  : null,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$day',
                style: TextStyle(
                  fontSize: 13,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: isSelected || isToday
                      ? FontWeight.w800
                      : FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
