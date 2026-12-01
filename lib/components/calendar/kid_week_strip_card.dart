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
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBF5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE7C294), width: 1.8),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFE0B27B),
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              children: [
                Icon(
                  Icons.wb_sunny_rounded,
                  size: 18,
                  color: Color(0xFFF5A623),
                ),
                SizedBox(width: 6),
                Text(
                  'Días de esta semana',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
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
                    borderRadius: BorderRadius.circular(16),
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
                        gradient: isSelected
                            ? const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xFFFFDE82),
                                  Color(0xFFF6A935),
                                ],
                              )
                            : null,
                        color: isSelected
                            ? null
                            : (isToday
                                ? const Color(0xFFFFF0D4)
                                : Colors.transparent),
                        borderRadius: BorderRadius.circular(16),
                        border: isToday && !isSelected
                            ? Border.all(
                                color: const Color(0xFFE8B065),
                                width: 1.5,
                              )
                            : null,
                        boxShadow: isSelected
                            ? const [
                                BoxShadow(
                                  color: Color(0xFFC97B12),
                                  offset: Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            dayLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? AppColors.brandChocolate
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${date.day}',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w900,
                              color: AppColors.brandChocolate,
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
