import 'package:flutter/material.dart';

class AmenityIconPicker {
  static const Map<String, IconData> options = {
    'wifi': Icons.wifi_rounded,
    'pool': Icons.pool_rounded,
    'fitness': Icons.fitness_center_rounded,
    'parking': Icons.local_parking_rounded,
    'security': Icons.security_rounded,
    'elevator': Icons.elevator_rounded,
    'air_conditioning': Icons.ac_unit_rounded,
    'bolt': Icons.bolt_rounded,
    'cleaning': Icons.cleaning_services_rounded,
    'laundry': Icons.local_laundry_service_rounded,
    'balcony': Icons.balcony_outlined,
    'bathroom': Icons.bathtub_outlined,
    'television': Icons.tv_rounded,
    'wardrobe': Icons.checkroom_rounded,
    'refrigerator': Icons.kitchen_rounded,
    'desk': Icons.desk_rounded,
    'water': Icons.water_drop_outlined,
    'waste': Icons.delete_sweep_rounded,
    'chair': Icons.chair_alt_rounded,
    'pets': Icons.pets_rounded,
  };

  static IconData iconFor(String? iconId) =>
      options[iconId] ?? Icons.check_circle_outline_rounded;

  static Future<String?> show(
    BuildContext context, {
    String? selectedIcon,
  }) {
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Choose an optional icon'),
        content: SizedBox(
          width: 320,
          child: GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: options.entries.map((entry) {
              final isSelected = entry.key == selectedIcon;
              return InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => Navigator.pop(dialogContext, entry.key),
                child: Tooltip(
                  message: entry.key.replaceAll('_', ' '),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(dialogContext)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.1)
                          : Colors.transparent,
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(dialogContext).colorScheme.primary
                            : Colors.grey.shade300,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      entry.value,
                      size: 22,
                      color: isSelected
                          ? Theme.of(dialogContext).colorScheme.primary
                          : Colors.blueGrey,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, ''),
            child: const Text('No icon'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
