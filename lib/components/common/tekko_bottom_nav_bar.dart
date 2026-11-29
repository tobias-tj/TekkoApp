import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

class TekkoNavDestination {
  final String route;
  final String label;
  final IconData icon;

  const TekkoNavDestination({
    required this.route,
    required this.label,
    required this.icon,
  });
}

class TekkoBottomNavBar extends StatelessWidget {
  final List<TekkoNavDestination> destinations;
  final String currentPath;
  final ValueChanged<String> onRouteSelected;

  const TekkoBottomNavBar({
    super.key,
    required this.destinations,
    required this.currentPath,
    required this.onRouteSelected,
  });

  @override
  Widget build(BuildContext context) {
    final activeIndex = destinations.indexWhere((d) => d.route == currentPath);
    final selectedIndex = activeIndex >= 0 ? activeIndex : 0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        border: const Border(
          top: BorderSide(color: AppColors.borderSoft, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandChocolate.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: List.generate(destinations.length, (index) {
              final item = destinations[index];
              final isSelected = index == selectedIndex;

              return Expanded(
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  label: item.label,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      if (!isSelected) {
                        onRouteSelected(item.route);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.brandChocolate
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.icon,
                            size: 22,
                            color: isSelected
                                ? AppColors.brandOrange
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
