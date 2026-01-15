import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class RatingsSectionWidget extends StatelessWidget {
  final double selectedRating;
  final Function(double) onRatingChanged;

  const RatingsSectionWidget({
    super.key,
    required this.selectedRating,
    required this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final ratingOptions = [
      {'value': 3.0, 'label': '3+'},
      {'value': 3.5, 'label': '3.5+'},
      {'value': 4.0, 'label': '4+'},
      {'value': 4.5, 'label': '4.5+'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ratings',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: ratingOptions.map((option) {
            final isSelected = selectedRating == option['value'];
            return FilterChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: 'star',
                    color: isSelected
                        ? theme.colorScheme.onPrimaryContainer
                        : Colors.amber,
                    size: 16,
                  ),
                  SizedBox(width: 1.w),
                  Text(option['label'] as String),
                ],
              ),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  onRatingChanged((option['value'] as num).toDouble());
                } else {
                  onRatingChanged(0);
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
