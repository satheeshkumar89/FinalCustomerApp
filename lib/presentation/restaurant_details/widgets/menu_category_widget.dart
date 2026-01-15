import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';
import './menu_item_card_widget.dart';

class MenuCategoryWidget extends StatefulWidget {
  final Map<String, dynamic> category;
  final Map<String, int> cartItems;
  final Function(Map<String, dynamic>) onAddToCart;
  final Function(String) onRemoveFromCart;
  final Function(Map<String, dynamic>) onItemTap;

  const MenuCategoryWidget({
    super.key,
    required this.category,
    required this.cartItems,
    required this.onAddToCart,
    required this.onRemoveFromCart,
    required this.onItemTap,
  });

  @override
  State<MenuCategoryWidget> createState() => _MenuCategoryWidgetState();
}

class _MenuCategoryWidgetState extends State<MenuCategoryWidget> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = (widget.category["items"] as List<dynamic>)
        .cast<Map<String, dynamic>>();

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category header
          InkWell(
            onTap: () {
              setState(() => _isExpanded = !_isExpanded);
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              color: theme.colorScheme.surface,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.category["name"] as String,
                          style: theme.textTheme.titleLarge,
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          '${widget.category["itemCount"]} items',
                          style: theme.textTheme.bodySmall!.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  CustomIconWidget(
                    iconName: _isExpanded ? 'expand_less' : 'expand_more',
                    size: 24,
                    color: theme.colorScheme.onSurface,
                  ),
                ],
              ),
            ),
          ),

          // Category items
          if (_isExpanded)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: theme.colorScheme.outline.withValues(alpha: 0.2),
              ),
              itemBuilder: (context, index) {
                final item = items[index];
                return MenuItemCardWidget(
                  item: item,
                  quantity: widget.cartItems[item["id"] as String] ?? 0,
                  onAddToCart: () => widget.onAddToCart(item),
                  onRemoveFromCart: () =>
                      widget.onRemoveFromCart(item["id"] as String),
                  onTap: () => widget.onItemTap(item),
                );
              },
            ),
        ],
      ),
    );
  }
}
