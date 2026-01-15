import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class QuantitySelectorWidget extends StatelessWidget {
  final int quantity;
  final Function(int) onQuantityChanged;
  final int minQuantity;
  final int maxQuantity;

  const QuantitySelectorWidget({
    super.key,
    required this.quantity,
    required this.onQuantityChanged,
    this.minQuantity = 1,
    this.maxQuantity = 10,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildButton(
            context,
            theme,
            icon: 'remove',
            onPressed: quantity > minQuantity
                ? () => onQuantityChanged(quantity - 1)
                : null,
          ),
          Container(
            constraints: BoxConstraints(minWidth: 12.w),
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            child: Text(
              quantity.toString(),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _buildButton(
            context,
            theme,
            icon: 'add',
            onPressed: quantity < maxQuantity
                ? () => onQuantityChanged(quantity + 1)
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
    BuildContext context,
    ThemeData theme, {
    required String icon,
    required VoidCallback? onPressed,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(2.5.w),
          child: CustomIconWidget(
            iconName: icon,
            color: onPressed != null
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
            size: 24,
          ),
        ),
      ),
    );
  }
}
