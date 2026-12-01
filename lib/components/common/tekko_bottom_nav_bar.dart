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
        color: const Color(0xFFFFFBF5),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: const Border(
          top: BorderSide(color: Color(0xFFE8C496), width: 2),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandChocolate.withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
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
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      if (!isSelected) {
                        onRouteSelected(item.route);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(
                        vertical: 7,
                        horizontal: 2,
                      ),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xFF6E3711),
                                  AppColors.brandChocolate,
                                ],
                              )
                            : null,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: isSelected
                            ? const [
                                BoxShadow(
                                  color: Color(0xFF391904),
                                  offset: Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            item.icon,
                            size: 22,
                            color: isSelected
                                ? const Color(0xFFFFD88A)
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
                                  ? FontWeight.w800
                                  : FontWeight.w700,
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
