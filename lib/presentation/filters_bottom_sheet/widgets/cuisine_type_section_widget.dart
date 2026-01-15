import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class CuisineTypeSectionWidget extends StatelessWidget {
  final List<String> availableCuisines;
  final List<String> selectedCuisines;
  final String searchQuery;
  final Function(String) onSearchChanged;
  final Function(String) onCuisineToggled;

  const CuisineTypeSectionWidget({
    super.key,
    required this.availableCuisines,
    required this.selectedCuisines,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onCuisineToggled,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final filteredCuisines = availableCuisines
        .where((cuisine) =>
            cuisine.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cuisine Type',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),

        // Search field
        TextField(
          onChanged: onSearchChanged,
          decoration: InputDecoration(
            hintText: 'Search cuisines...',
            prefixIcon: CustomIconWidget(
              iconName: 'search',
              color: theme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: theme.colorScheme.primary,
                width: 2,
              ),
            ),
            contentPadding:
                EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
          ),
        ),

        SizedBox(height: 2.h),

        // Cuisine checkboxes
        ...filteredCuisines.map((cuisine) {
          final isSelected = selectedCuisines.contains(cuisine);
          return CheckboxListTile(
            value: isSelected,
            onChanged: (value) => onCuisineToggled(cuisine),
            title: Text(
              cuisine,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
              ),
            ),
            dense: true,
            contentPadding: EdgeInsets.zero,
            activeColor: theme.colorScheme.primary,
            controlAffinity: ListTileControlAffinity.leading,
          );
        }),

        if (filteredCuisines.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 2.h),
            child: Center(
              child: Text(
                'No cuisines found',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
