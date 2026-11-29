import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';

class MapDestinationOption {
  final String type;
  final String label;
  final String iconAsset;

  const MapDestinationOption({
    required this.type,
    required this.label,
    required this.iconAsset,
  });
}

const List<MapDestinationOption> kMapDestinations = [
  MapDestinationOption(
    type: 'Hogar',
    label: 'Hogar',
    iconAsset: 'assets/images/family-hd.png',
  ),
  MapDestinationOption(
    type: 'Trabajo Papá',
    label: 'Trabajo Papá',
    iconAsset: 'assets/images/words/familia/dadIcon.png',
  ),
  MapDestinationOption(
    type: 'Trabajo Mamá',
    label: 'Trabajo Mamá',
    iconAsset: 'assets/images/words/familia/momIcon.png',
  ),
  MapDestinationOption(
    type: 'Escuela',
    label: 'Escuela',
    iconAsset: 'assets/images/words/escuela/aulaIcon.png',
  ),
];

class MapDestinationSelector extends StatelessWidget {
  final String selectedType;
  final Set<String> configuredTypes;
  final ValueChanged<String> onSelected;

  const MapDestinationSelector({
    super.key,
    required this.selectedType,
    required this.configuredTypes,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderSoft, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 10),
            child: Text(
              'Elige un destino familiar',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.55,
            children: kMapDestinations.map((dest) {
              final isSelected = selectedType == dest.type;
              final isConfigured = configuredTypes.contains(dest.type);

              return Semantics(
                button: true,
                selected: isSelected,
                label: dest.label,
                child: Material(
                  color: isSelected ? AppColors.brandChocolate : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => onSelected(dest.type),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.brandChocolate
                              : AppColors.borderSoft,
                          width: 1.4,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.surfaceWarm
                                  : AppColors.brandOrange.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Image.asset(
                              dest.iconAsset,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              dest.label,
                              maxLines: 2,
                              overflow: TextOverflow.visible,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (isConfigured)
                            Icon(
                              Icons.check_circle_rounded,
                              size: 15,
                              color: isSelected
                                  ? AppColors.brandOrange
                                  : AppColors.successGreen,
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
