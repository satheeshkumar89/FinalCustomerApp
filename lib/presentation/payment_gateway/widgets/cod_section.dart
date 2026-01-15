import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_export.dart';

/// Cash on Delivery section with exact change request
class CodSection extends StatefulWidget {
  final String deliveryCharge;
  final Function(String?) onExactChangeUpdated;

  const CodSection({
    super.key,
    required this.deliveryCharge,
    required this.onExactChangeUpdated,
  });

  @override
  State<CodSection> createState() => _CodSectionState();
}

class _CodSectionState extends State<CodSection> {
  final _changeController = TextEditingController();

  @override
  void dispose() {
    _changeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.getWarningColor(
                          theme.brightness == Brightness.light)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomIconWidget(
                  iconName: 'payments',
                  color: AppTheme.getWarningColor(
                      theme.brightness == Brightness.light),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Cash on Delivery',
                      style: theme.textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Pay with cash when your order arrives',
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color:
                  AppTheme.getWarningColor(theme.brightness == Brightness.light)
                      .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'info_outline',
                  color: AppTheme.getWarningColor(
                      theme.brightness == Brightness.light),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Additional delivery charge: ${widget.deliveryCharge}',
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: AppTheme.getWarningColor(
                          theme.brightness == Brightness.light),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Do you need change? (Optional)',
            style: theme.textTheme.bodyMedium!.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _changeController,
            decoration: InputDecoration(
              hintText: 'Enter amount you will pay with',
              prefixText: '₹ ',
              prefixIcon: Icon(
                Icons.currency_rupee,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChanged: (value) {
              widget.onExactChangeUpdated(value.isEmpty ? null : value);
            },
          ),
          const SizedBox(height: 8),
          Text(
            'This helps the delivery partner carry exact change',
            style: theme.textTheme.bodySmall!.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
