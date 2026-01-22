import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MenuItemCardWidget extends StatelessWidget {
  final Map<String, dynamic> item;
  final int quantity;
  final VoidCallback onAddToCart;
  final VoidCallback onRemoveFromCart;
  final VoidCallback onTap;

  const MenuItemCardWidget({
    super.key,
    required this.item,
    required this.quantity,
    required this.onAddToCart,
    required this.onRemoveFromCart,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(4.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Item info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Veg/Non-veg indicator
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 2.w,
                    runSpacing: 1.h,
                    children: [
                      Container(
                        padding: EdgeInsets.all(1.w),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: (item["isVeg"] as bool)
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: (item["isVeg"] as bool)
                                ? Colors.green
                                : Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      if (item["isBestseller"] as bool)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 2.w,
                            vertical: 0.5.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomIconWidget(
                                iconName: 'star',
                                color: Colors.orange,
                                size: 12,
                              ),
                              SizedBox(width: 1.w),
                              Text(
                                'Bestseller',
                                style: theme.textTheme.labelSmall!.copyWith(
                                  color: Colors.orange,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: 1.h),

                  // Item name
                  Text(
                    item["name"] as String,
                    style: theme.textTheme.titleMedium,
                  ),
                  SizedBox(height: 0.5.h),

                  // Item price
                  Text(
                    item["price"] as String,
                    style: theme.textTheme.titleSmall!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 1.h),

                  // Item description
                  Text(
                    item["description"] as String,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // Rating
                  if (item["rating"] != null) ...[
                    SizedBox(height: 1.h),
                    Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'star',
                          color: Colors.amber,
                          size: 14,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          item["rating"].toString(),
                          style: theme.textTheme.labelSmall!.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],

                  // Customizable indicator
                  if (item["customizable"] as bool) ...[
                    SizedBox(height: 1.h),
                    Text(
                      'Customizable',
                      style: theme.textTheme.labelSmall!.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            SizedBox(width: 3.w),

            // Item image and add button
            Column(
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CustomImageWidget(
                        imageUrl: item["image"] as String,
                        width: 30.w,
                        height: 25.w,
                        fit: BoxFit.cover,
                        semanticLabel: item["semanticLabel"] as String,
                      ),
                    ),
                    Positioned(
                      bottom: -2.w,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: quantity == 0
                            ? ElevatedButton(
                                onPressed: onAddToCart,
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 4.w,
                                    vertical: 1.h,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text('ADD'),
                              )
                            : Container(
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: onRemoveFromCart,
                                      icon: CustomIconWidget(
                                        iconName: 'remove',
                                        color: theme.colorScheme.onPrimary,
                                        size: 16,
                                      ),
                                      padding: EdgeInsets.all(1.w),
                                      constraints: const BoxConstraints(),
                                    ),
                                    Container(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 2.w),
                                      child: Text(
                                        quantity.toString(),
                                        style: theme.textTheme.labelLarge!
                                            .copyWith(
                                          color: theme.colorScheme.onPrimary,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: onAddToCart,
                                      icon: CustomIconWidget(
                                        iconName: 'add',
                                        color: theme.colorScheme.onPrimary,
                                        size: 16,
                                      ),
                                      padding: EdgeInsets.all(1.w),
                                      constraints: const BoxConstraints(),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
