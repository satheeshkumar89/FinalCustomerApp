import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../widgets/custom_app_bar.dart';
import './widgets/address_form_widget.dart';
import './widgets/map_section_widget.dart';
import '../../../logic/bloc/address/address_bloc.dart';
import '../../../logic/bloc/address/address_event.dart';
import '../../../data/models/address/address_model.dart';
import '../../../logic/bloc/auth/auth_bloc.dart';
import '../../../logic/bloc/auth/auth_state.dart';

class AddAddressScreen extends StatefulWidget {
  final Map<String, dynamic>? addressToEdit;

  const AddAddressScreen({super.key, this.addressToEdit});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  GoogleMapController? _mapController;
  LatLng _currentPosition =
      const LatLng(28.6139, 77.2090); // Default: New Delhi
  bool _isLoadingLocation = false;
  bool _saveAddress = true;
  String _selectedAddressType = 'Home';

  final TextEditingController _houseNumberController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _landmarkController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.addressToEdit != null) {
      _initializeForEdit();
    } else {
      _getCurrentLocation();
    }
  }

  void _initializeForEdit() {
    final addr = widget.addressToEdit!;
    _currentPosition = LatLng(
      addr['latitude'] as double,
      addr['longitude'] as double,
    );
    _areaController.text =
        addr['fullAddressLine2'] as String? ?? addr['area'] as String;

    String fullAddr1 =
        addr['fullAddressLine1'] as String? ?? addr['houseNumber'] as String;
    if (fullAddr1.contains(',')) {
      _houseNumberController.text = fullAddr1.split(',').first.trim();
    } else {
      _houseNumberController.text = fullAddr1;
    }

    _landmarkController.text = addr['landmark'] as String;
    _selectedAddressType = addr['type'] as String;
    _cityController.text = addr['city'] as String? ?? '';
    _stateController.text = addr['state'] as String? ?? '';
    _pincodeController.text = addr['pincode'] as String? ?? '';
    _saveAddress = addr['isDefault'] as bool? ?? false;
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _houseNumberController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showErrorSnackBar(
            'Location services are disabled. Please enable them.');
        setState(() => _isLoadingLocation = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showErrorSnackBar('Location permission denied');
          setState(() => _isLoadingLocation = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showErrorSnackBar('Location permissions are permanently denied');
        setState(() => _isLoadingLocation = false);
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );

      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
      });

      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_currentPosition, 16),
      );

      _updateAddressFromCoordinates();
    } catch (e) {
      setState(() => _isLoadingLocation = false);
      _showErrorSnackBar('Failed to get current location');
    }
  }

  Future<void> _updateAddressFromCoordinates() async {
    if (widget.addressToEdit != null) return;

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        _currentPosition.latitude,
        _currentPosition.longitude,
      );

      if (placemarks.isNotEmpty && mounted) {
        Placemark place = placemarks[0];

        setState(() {
          // Prioritize subLocality, then thoroughfare for area/street
          _areaController.text = _formatAddressPart(place.subLocality) ??
              _formatAddressPart(place.thoroughfare) ??
              _formatAddressPart(place.name) ??
              "";

          _cityController.text = _formatAddressPart(place.locality) ??
              _formatAddressPart(place.subAdministrativeArea) ??
              "";

          _stateController.text =
              _formatAddressPart(place.administrativeArea) ?? "";
          _pincodeController.text = place.postalCode ?? "";

          // Use name or subThoroughfare for landmark if distinct
          if (place.name != null &&
              place.name != place.street &&
              place.name != place.thoroughfare) {
            _landmarkController.text = place.name!;
          } else {
            _landmarkController.text = "";
          }
        });
      }
    } catch (e) {
      debugPrint("Error fetching address: $e");
      // Optional: show snackbar or handle error quietly
    }
  }

  String? _formatAddressPart(String? part) {
    if (part == null || part.isEmpty) return null;
    return part;
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void _onCameraMove(CameraPosition position) {
    setState(() {
      _currentPosition = position.target;
    });
  }

  void _onCameraIdle() {
    // Only update address from coordinates if not editing existing specific address
    // or if user moved map significantly. For now, simple logic.
    if (widget.addressToEdit == null) {
      _updateAddressFromCoordinates();
    }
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

  bool _validateAddress() {
    if (_houseNumberController.text.trim().isEmpty) {
      _showErrorSnackBar('Please enter house/flat number');
      return false;
    }
    if (_areaController.text.trim().isEmpty) {
      _showErrorSnackBar('Please enter area/locality');
      return false;
    }
    if (_cityController.text.trim().isEmpty) {
      _showErrorSnackBar('Please enter city');
      return false;
    }
    if (_stateController.text.trim().isEmpty) {
      _showErrorSnackBar('Please enter state');
      return false;
    }
    if (_pincodeController.text.trim().isEmpty) {
      _showErrorSnackBar('Please enter pincode');
      return false;
    }
    return true;
  }

  void _confirmLocation() {
    if (!_validateAddress()) return;

    final address = AddressModel(
      latitude: _currentPosition.latitude,
      longitude: _currentPosition.longitude,
      addressLine1:
          '${_houseNumberController.text.trim()}, ${_areaController.text.trim()}',
      addressLine2: _areaController.text.trim(),
      city: _cityController.text.trim(),
      state: _stateController.text.trim(),
      pincode: _pincodeController.text.trim(),
      landmark: _landmarkController.text.trim(),
      isDefault: _saveAddress,
      addressType: _selectedAddressType,
    );

    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      if (widget.addressToEdit != null) {
        final id = widget.addressToEdit!['id'] as int;
        context.read<AddressBloc>().add(UpdateAddressEvent(
              id: id,
              address: address,
              token: authState.accessToken,
            ));
      } else {
        context
            .read<AddressBloc>()
            .add(AddAddressEvent(address, token: authState.accessToken));
      }
      Navigator.pop(context, true);
    } else {
      _showErrorSnackBar('You must be logged in to add an address');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        variant: CustomAppBarVariant.standard,
        title: widget.addressToEdit != null ? 'Edit Address' : 'Add Address',
        centerTitle: false,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                MapSectionWidget(
                  currentPosition: _currentPosition,
                  isLoadingLocation: _isLoadingLocation,
                  onMapCreated: _onMapCreated,
                  onCameraMove: _onCameraMove,
                  onCameraIdle: _onCameraIdle,
                  onUseCurrentLocation: _getCurrentLocation,
                ),
                AddressFormWidget(
                  houseNumberController: _houseNumberController,
                  areaController: _areaController,
                  cityController: _cityController,
                  stateController: _stateController,
                  pincodeController: _pincodeController,
                  landmarkController: _landmarkController,
                  selectedAddressType: _selectedAddressType,
                  saveAddress: _saveAddress,
                  onAddressTypeChanged: (type) =>
                      setState(() => _selectedAddressType = type),
                  onSaveAddressChanged: (value) =>
                      setState(() => _saveAddress = value),
                ),
                SizedBox(height: 10.h),
              ],
            ),
          ),
          Positioned(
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
                  onPressed: _confirmLocation,
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(double.infinity, 7.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2.w),
                    ),
                  ),
                  child: Text(
                    widget.addressToEdit != null
                        ? 'Update Address'
                        : 'Add Address',
                    style: theme.textTheme.labelLarge!.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontSize: 14.sp,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
