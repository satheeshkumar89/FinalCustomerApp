import 'package:flutter/material.dart';

import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SavedAddressesWidget extends StatelessWidget {
  final List<Map<String, dynamic>> savedAddresses;
  final Function(Map<String, dynamic>) onSelectAddress;
  final Function(Map<String, dynamic>) onEditAddress;
  final Function(Map<String, dynamic>) onDeleteAddress;

  const SavedAddressesWidget({
    super.key,
    required this.savedAddresses,
    required this.onSelectAddress,
    required this.onEditAddress,
    required this.onDeleteAddress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (savedAddresses.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Saved Addresses',
            style: theme.textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: savedAddresses.length,
            separatorBuilder: (context, index) => SizedBox(height: 2.h),
            itemBuilder: (context, index) {
              final address = savedAddresses[index];
              return _buildAddressCard(context, address);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(BuildContext context, Map<String, dynamic> address) {
    final theme = Theme.of(context);
    final isDefault = address['isDefault'] as bool? ?? false;

    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(3.w),
      color: theme.cardColor,
      child: InkWell(
        onTap: () => onSelectAddress(address),
        borderRadius: BorderRadius.circular(3.w),
        child: Container(
          padding: EdgeInsets.all(4.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(2.w),
                ),
                child: CustomIconWidget(
                  iconName: address['icon'] as String,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          address['type'] as String,
                          style: theme.textTheme.titleSmall!.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (isDefault) ...[
                          SizedBox(width: 2.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 2.w, vertical: 0.5.h),
                            decoration: BoxDecoration(
                              color: AppTheme.getSuccessColor(
                                      theme.brightness == Brightness.light)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(1.w),
                            ),
                            child: Text(
                              'Default',
                              style: theme.textTheme.labelSmall!.copyWith(
                                color: AppTheme.getSuccessColor(
                                    theme.brightness == Brightness.light),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      '${address['houseNumber']}, ${address['area']}',
                      style: theme.textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if ((address['landmark'] as String).isNotEmpty) ...[
                      SizedBox(height: 0.5.h),
                      Text(
                        'Near ${address['landmark']}',
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    icon: Icon(Icons.edit_outlined,
                        size: 20, color: theme.colorScheme.primary),
                    onPressed: () => onEditAddress(address),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    visualDensity: VisualDensity.compact,
                  ),
                  SizedBox(height: 2.h),
                  IconButton(
                    icon: Icon(Icons.delete_outline,
                        size: 20, color: theme.colorScheme.error),
                    onPressed: () => onDeleteAddress(address),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
