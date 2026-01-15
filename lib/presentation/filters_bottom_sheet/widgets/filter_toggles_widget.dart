import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class FilterTogglesWidget extends StatelessWidget {
  final bool offersOnly;
  final bool pureVegOnly;
  final Function(bool) onOffersToggled;
  final Function(bool) onPureVegToggled;

  const FilterTogglesWidget({
    super.key,
    required this.offersOnly,
    required this.pureVegOnly,
    required this.onOffersToggled,
    required this.onPureVegToggled,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'More Filters',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),

        // Offers toggle
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: SwitchListTile(
            value: offersOnly,
            onChanged: onOffersToggled,
            title: Row(
              children: [
                CustomIconWidget(
                  iconName: 'local_offer',
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Offers',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            subtitle: Text(
              'Show only restaurants with active offers',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            activeThumbColor: theme.colorScheme.primary,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          ),
        ),

        SizedBox(height: 2.h),

        // Pure Veg toggle
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: SwitchListTile(
            value: pureVegOnly,
            onChanged: onPureVegToggled,
            title: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(0.5.w),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.green, width: 2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Container(
                    width: 2.w,
                    height: 2.w,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                SizedBox(width: 2.w),
                Text(
                  'Pure Veg',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            subtitle: Text(
              'Show only vegetarian restaurants',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            activeThumbColor: Colors.green,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          ),
        ),
      ],
    );
  }
}
