import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class BillBreakdownWidget extends StatefulWidget {
  final double itemTotal;
  final double deliveryCharges;
  final double taxes;
  final double discount;

  const BillBreakdownWidget({
    super.key,
    required this.itemTotal,
    required this.deliveryCharges,
    required this.taxes,
    required this.discount,
  });

  @override
  State<BillBreakdownWidget> createState() => _BillBreakdownWidgetState();
}

class _BillBreakdownWidgetState extends State<BillBreakdownWidget> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = widget.itemTotal +
        widget.deliveryCharges +
        widget.taxes -
        widget.discount;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Bill Details',
                style: theme.textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              InkWell(
                onTap: () {
                  setState(() {
                    isExpanded = !isExpanded;
                  });
                },
                child: CustomIconWidget(
                  iconName:
                      isExpanded ? 'keyboard_arrow_up' : 'keyboard_arrow_down',
                  size: 24,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          isExpanded
              ? Column(
                  children: [
                    SizedBox(height: 2.h),
                    _buildBillRow(
                      theme,
                      'Item Total',
                      '₹${widget.itemTotal.toStringAsFixed(2)}',
                    ),
                    SizedBox(height: 1.h),
                    _buildBillRow(
                      theme,
                      'Delivery Charges',
                      widget.deliveryCharges == 0
                          ? 'FREE'
                          : '₹${widget.deliveryCharges.toStringAsFixed(2)}',
                      valueColor:
                          widget.deliveryCharges == 0 ? Colors.green : null,
                    ),
                    SizedBox(height: 1.h),
                    _buildBillRow(
                      theme,
                      'Taxes & Charges',
                      '₹${widget.taxes.toStringAsFixed(2)}',
                    ),
                    widget.discount > 0
                        ? Column(
                            children: [
                              SizedBox(height: 1.h),
                              _buildBillRow(
                                theme,
                                'Discount',
                                '-₹${widget.discount.toStringAsFixed(2)}',
                                valueColor: Colors.green,
                              ),
                            ],
                          )
                        : Container(),
                    SizedBox(height: 1.h),
                    Divider(
                      color: theme.colorScheme.outline.withValues(alpha: 0.2),
                      thickness: 1,
                    ),
                  ],
                )
              : Container(),
          SizedBox(height: 1.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount',
                style: theme.textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '₹${total.toStringAsFixed(2)}',
                style: theme.textTheme.titleMedium!.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillRow(ThemeData theme, String label, String value,
      {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium!.copyWith(
            color: valueColor ?? theme.colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
