import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class AddressFormWidget extends StatelessWidget {
  final TextEditingController houseNumberController;
  final TextEditingController areaController;
  final TextEditingController cityController;
  final TextEditingController stateController;
  final TextEditingController pincodeController;
  final TextEditingController landmarkController;
  final String selectedAddressType;
  final bool saveAddress;
  final Function(String) onAddressTypeChanged;
  final Function(bool) onSaveAddressChanged;

  const AddressFormWidget({
    super.key,
    required this.houseNumberController,
    required this.areaController,
    required this.cityController,
    required this.stateController,
    required this.pincodeController,
    required this.landmarkController,
    required this.selectedAddressType,
    required this.saveAddress,
    required this.onAddressTypeChanged,
    required this.onSaveAddressChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Address Details',
            style: theme.textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          TextField(
            controller: houseNumberController,
            decoration: InputDecoration(
              labelText: 'House / Flat / Block No.',
              hintText: 'Enter house number',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'home',
                  color: theme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          TextField(
            controller: areaController,
            decoration: InputDecoration(
              labelText: 'Area / Locality',
              hintText: 'Enter area or locality',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'location_city',
                  color: theme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          TextField(
            controller: landmarkController,
            decoration: InputDecoration(
              labelText: 'Landmark (Optional)',
              hintText: 'Enter nearby landmark',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'place',
                  color: theme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
              ),
            ),
          ),
          SizedBox(height: 3.h),
          Text(
            'Save Address As',
            style: theme.textTheme.titleSmall!.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Row(
            children: [
              _buildAddressTypeChip(context, 'Home', 'home'),
              SizedBox(width: 2.w),
              _buildAddressTypeChip(context, 'Work', 'work'),
              SizedBox(width: 2.w),
              _buildAddressTypeChip(context, 'Other', 'location_on'),
            ],
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Checkbox(
                value: saveAddress,
                onChanged: (value) => onSaveAddressChanged(value ?? false),
              ),
              Expanded(
                child: Text(
                  'Save this address for future orders',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddressTypeChip(
      BuildContext context, String label, String iconName) {
    final theme = Theme.of(context);
    final isSelected = selectedAddressType == label;

    return Expanded(
      child: InkWell(
        onTap: () => onAddressTypeChanged(label),
        borderRadius: BorderRadius.circular(2.w),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(2.w),
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomIconWidget(
                iconName: iconName,
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface,
                size: 18,
              ),
              SizedBox(width: 1.w),
              Text(
                label,
                style: theme.textTheme.labelMedium!.copyWith(
                  color: isSelected
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
