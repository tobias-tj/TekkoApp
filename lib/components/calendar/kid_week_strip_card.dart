import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

class KidWeekStripCard extends StatefulWidget {
  final ValueChanged<DateTime> onDateSelected;
  final DateTime initialDate;

  const KidWeekStripCard({
    super.key,
    required this.onDateSelected,
    required this.initialDate,
  });

  @override
  State<KidWeekStripCard> createState() => _KidWeekStripCardState();
}

class _KidWeekStripCardState extends State<KidWeekStripCard> {
  late final List<DateTime> _weekDates;
  late DateTime _selectedDate;

  static const List<String> _shortWeekdays = [
    'Dom',
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
    final today = DateTime.now();
    final startOfWeek = today.subtract(Duration(days: today.weekday % 7));
    _weekDates = List.generate(7, (i) => startOfWeek.add(Duration(days: i)));
  }

  bool _isSameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Esta semana',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: _weekDates.map((date) {
              final isToday = _isSameDate(date, today);
              final isSelected = _isSameDate(date, _selectedDate);
              final dayLabel = _shortWeekdays[date.weekday % 7];

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      setState(() {
                        _selectedDate = date;
                      });
                      widget.onDateSelected(date);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.brandChocolate
                            : (isToday
                                ? AppColors.brandOrange.withValues(alpha: 0.3)
                                : Colors.transparent),
                        borderRadius: BorderRadius.circular(14),
                        border: isToday && !isSelected
                            ? Border.all(
                                color: AppColors.brandChocolateSoft,
                                width: 1.4,
                              )
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            dayLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppColors.brandOrange
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${date.day}',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
