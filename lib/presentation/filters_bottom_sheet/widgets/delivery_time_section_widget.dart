import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class DeliveryTimeSectionWidget extends StatelessWidget {
  final String selectedDeliveryTime;
  final Function(String) onDeliveryTimeChanged;

  const DeliveryTimeSectionWidget({
    super.key,
    required this.selectedDeliveryTime,
    required this.onDeliveryTimeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final timeOptions = [
      {'value': 'under30', 'label': 'Under 30 mins'},
      {'value': '30to45', 'label': '30-45 mins'},
      {'value': 'above45', 'label': '45+ mins'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Delivery Time',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: timeOptions.map((option) {
            final isSelected = selectedDeliveryTime == option['value'];
            return FilterChip(
              label: Text(option['label'] as String),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  onDeliveryTimeChanged(option['value'] as String);
                } else {
                  onDeliveryTimeChanged('');
                }
              },
              selectedColor: theme.colorScheme.primaryContainer,
              checkmarkColor: theme.colorScheme.primary,
              labelStyle: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected
                    ? theme.colorScheme.onPrimaryContainer
                    : theme.colorScheme.onSurface,
              ),
              backgroundColor: theme.colorScheme.surface,
              side: BorderSide(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline.withValues(alpha: 0.2),
                width: isSelected ? 2 : 1,
              ),
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
            );
          }).toList(),
        ),
      ],
    );
  }
}
