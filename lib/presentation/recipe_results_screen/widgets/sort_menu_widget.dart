import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SortMenuWidget extends StatelessWidget {
  final String currentSort;
  final Function(String) onSortChanged;

  const SortMenuWidget({
    Key? key,
    required this.currentSort,
    required this.onSortChanged,
  }) : super(key: key);

  final List<Map<String, String>> _sortOptions = const [
    {'key': 'bestMatch', 'label': 'Best Match', 'icon': 'star'},
    {'key': 'cookingTime', 'label': 'Cooking Time', 'icon': 'schedule'},
    {'key': 'calories', 'label': 'Calories', 'icon': 'local_dining'},
    {
      'key': 'difficulty',
      'label': 'Difficulty',
      'icon': 'local_fire_department'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: onSortChanged,
      icon: CustomIconWidget(
        iconName: 'sort',
        color: AppTheme.lightTheme.colorScheme.onSurface,
        size: 24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      itemBuilder: (context) => _sortOptions.map((option) {
        final isSelected = currentSort == option['key'];
        return PopupMenuItem<String>(
          value: option['key'],
          child: Row(
            children: [
              CustomIconWidget(
                iconName: option['icon']!,
                color: isSelected
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.6),
                size: 20,
              ),
              SizedBox(width: 3.w),
              Text(
                option['label']!,
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: isSelected
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              if (isSelected) ...[
                Spacer(),
                CustomIconWidget(
                  iconName: 'check',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 18,
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }
}
