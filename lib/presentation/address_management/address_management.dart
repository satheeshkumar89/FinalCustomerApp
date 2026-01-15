import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_app_bar.dart';
import './widgets/saved_addresses_widget.dart';
import 'add_address_screen.dart';
import '../../../logic/bloc/address/address_bloc.dart';
import '../../../logic/bloc/address/address_event.dart';
import '../../../logic/bloc/address/address_state.dart';
import '../../../logic/bloc/auth/auth_bloc.dart';
import '../../../logic/bloc/auth/auth_state.dart';
import '../../../data/models/address/address_model.dart';

class AddressManagement extends StatefulWidget {
  const AddressManagement({super.key});

  @override
  State<AddressManagement> createState() => _AddressManagementState();
}

class _AddressManagementState extends State<AddressManagement> {
  @override
  void initState() {
    super.initState();
    _loadAddresses();
  }

  void _loadAddresses() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context
          .read<AddressBloc>()
          .add(LoadAddressesEvent(token: authState.accessToken));
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.getSuccessColor(
            Theme.of(context).brightness == Brightness.light),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _navigateToAddAddress([Map<String, dynamic>? address]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddAddressScreen(addressToEdit: address),
      ),
    );

    if (result == true) {
      _loadAddresses(); // Reload after add/edit
    }
  }

  void _deleteAddress(Map<String, dynamic> addressMap) {
    final id = addressMap['id'] as int;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Address',
            style: Theme.of(context).textTheme.titleLarge),
        content: Text(
          'Are you sure you want to delete this address?',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              final authState = context.read<AuthBloc>().state;
              if (authState is AuthAuthenticated) {
                context
                    .read<AddressBloc>()
                    .add(DeleteAddressEvent(id, token: authState.accessToken));
              }
            },
            child: Text('Delete',
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        variant: CustomAppBarVariant.standard,
        title: 'Address Book',
        centerTitle: false,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: BlocConsumer<AddressBloc, AddressState>(
        listener: (context, state) {
          if (state is AddressOperationSuccess) {
            _showSuccessSnackBar(state.message);
          } else if (state is AddressError) {
            _showErrorSnackBar(state.message);
          }
        },
        builder: (context, state) {
          if (state is AddressLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AddressLoaded) {
            final addresses = state.addresses;

            final addressMaps = addresses
                .map<Map<String, dynamic>>((AddressModel a) => {
                      "id": a.id,
                      "type": a.addressType,
                      "icon": _getIconForType(a.addressType),
                      "houseNumber": a.addressLine1.split(',').first,
                      "fullAddressLine1": a.addressLine1,
                      "area": a.addressLine2 ?? a.city,
                      "fullAddressLine2": a.addressLine2,
                      "city": a.city,
                      "state": a.state,
                      "pincode": a.pincode,
                      "landmark": a.landmark ?? '',
                      "latitude": a.latitude,
                      "longitude": a.longitude,
                      "distance": "",
                      "isDefault": a.isDefault,
                    })
                .toList();

            if (addressMaps.isEmpty) {
              return _buildEmptyState(theme);
            }

            return Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      SavedAddressesWidget(
                        savedAddresses: addressMaps,
                        onSelectAddress: (addr) {
                          Navigator.pop(context, addr);
                        },
                        onEditAddress: _navigateToAddAddress,
                        onDeleteAddress: _deleteAddress,
                      ),
                      SizedBox(height: 10.h),
                    ],
                  ),
                ),
                _buildAddButton(theme),
              ],
            );
          }

          return _buildEmptyState(theme);
        },
      ),
    );
  }

  String _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'home':
        return 'home';
      case 'work':
        return 'work';
      default:
        return 'location_on';
    }
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Stack(
      children: [
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.location_off,
                size: 64,
                color:
                    theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
              SizedBox(height: 2.h),
              Text(
                'No saved addresses',
                style: theme.textTheme.titleMedium!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        _buildAddButton(theme),
      ],
    );
  }

  Widget _buildAddButton(ThemeData theme) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withValues(alpha: 0.08),
              offset: const Offset(0, -2),
              blurRadius: 8,
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: () => _navigateToAddAddress(),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, 7.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(2.w),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add, color: theme.colorScheme.onPrimary),
                SizedBox(width: 2.w),
                Text(
                  'Add New Address',
                  style: theme.textTheme.labelLarge!.copyWith(
                    color: theme.colorScheme.onPrimary,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
