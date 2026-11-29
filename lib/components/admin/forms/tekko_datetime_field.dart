import 'package:flutter/material.dart';
import 'package:tekko/features/core/utils/format_date.dart';
import 'package:tekko/styles/app_colors.dart';

class TekkoDateTimeField extends StatelessWidget {
  final String placeholder;
  final DateTime? value;
  final VoidCallback onTap;

  const TekkoDateTimeField({
    super.key,
    required this.placeholder,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasValue ? AppColors.brandChocolateSoft : AppColors.borderSoft,
              width: hasValue ? 1.5 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 18,
                color: hasValue
                    ? AppColors.brandChocolate
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  hasValue ? formatDateTimePretty(value!) : placeholder,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: hasValue ? FontWeight.w700 : FontWeight.w500,
                    color: hasValue
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.brandChocolateSoft,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<DateTime?> pickTekkoDateTime({
  required BuildContext context,
  DateTime? initialDate,
  DateTime? minDate,
}) async {
  final now = DateTime.now();
  final firstDate = minDate ?? DateTime(now.year, now.month, now.day);
  final effectiveInitial = initialDate != null && !initialDate.isBefore(firstDate)
      ? initialDate
      : (now.isBefore(firstDate) ? firstDate : now);

  final pickedDate = await showDatePicker(
    context: context,
    initialDate: effectiveInitial,
    firstDate: firstDate,
    lastDate: DateTime(2032),
    locale: const Locale('es'),
    builder: (context, child) {
      return Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: AppColors.brandChocolate,
                onPrimary: Colors.white,
                surface: AppColors.surfaceWarm,
                onSurface: AppColors.textPrimary,
              ),
        ),
        child: child!,
      );
    },
  );

  if (pickedDate == null || !context.mounted) return null;

  final initialTime = TimeOfDay.fromDateTime(effectiveInitial);
  final pickedTime = await showTimePicker(
    context: context,
    initialTime: initialTime,
    builder: (context, child) {
      return Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
                primary: AppColors.brandChocolate,
                onPrimary: Colors.white,
                surface: AppColors.surfaceWarm,
                onSurface: AppColors.textPrimary,
              ),
        ),
        child: child!,
      );
    },
  );

  if (pickedTime == null) return null;

  return DateTime(
    pickedDate.year,
    pickedDate.month,
    pickedDate.day,
    pickedTime.hour,
    pickedTime.minute,
  );
}
