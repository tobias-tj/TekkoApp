import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

class AdultTaskSummaryBar extends StatelessWidget {
  final int pendingCount;
  final int completedCount;
  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;
  final VoidCallback onCreateTask;

  const AdultTaskSummaryBar({
    super.key,
    required this.pendingCount,
    required this.completedCount,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.onCreateTask,
  });

  @override
  Widget build(BuildContext context) {
    const filters = [
      ('todas', 'Todas'),
      ('pendientes', 'Pendientes'),
      ('completadas', 'Completadas'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceWarm,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderSoft, width: 1.4),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SummaryMetricTile(
                        label: 'Pendientes',
                        value: pendingCount,
                        icon: Icons.pending_actions_rounded,
                        accent: AppColors.warningAmber,
                        bg: AppColors.warningBg,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryMetricTile(
                        label: 'Completadas',
                        value: completedCount,
                        icon: Icons.check_circle_rounded,
                        accent: AppColors.successGreen,
                        bg: AppColors.successBg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onCreateTask,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text('Asignar nueva tarea'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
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

class _SummaryMetricTile extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color accent;
  final Color bg;

  const _SummaryMetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '$value',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
