import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class SortBySectionWidget extends StatelessWidget {
  final String selectedSort;
  final Function(String) onSortChanged;

  const SortBySectionWidget({
    super.key,
    required this.selectedSort,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final sortOptions = [
      {'value': 'relevance', 'label': 'Relevance'},
      {'value': 'rating', 'label': 'Rating'},
      {'value': 'deliveryTime', 'label': 'Delivery Time'},
      {'value': 'priceLowToHigh', 'label': 'Price (Low to High)'},
      {'value': 'priceHighToLow', 'label': 'Price (High to Low)'},
      {'value': 'distance', 'label': 'Distance'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sort By',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        ...sortOptions.map((option) {
          final isSelected = selectedSort == option['value'];
          return RadioListTile<String>(
            value: option['value'] as String,
            groupValue: selectedSort,
            onChanged: (value) {
              if (value != null) onSortChanged(value);
            },
            title: Text(
              option['label'] as String,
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
          );
        }),
      ],
    );
  }
}
