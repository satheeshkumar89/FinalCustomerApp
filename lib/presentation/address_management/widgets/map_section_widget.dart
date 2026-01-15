import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class MapSectionWidget extends StatelessWidget {
  final LatLng currentPosition;
  final bool isLoadingLocation;
  final Function(GoogleMapController) onMapCreated;
  final Function(CameraPosition) onCameraMove;
  final VoidCallback onCameraIdle;
  final VoidCallback onUseCurrentLocation;

  const MapSectionWidget({
    super.key,
    required this.currentPosition,
    required this.isLoadingLocation,
    required this.onMapCreated,
    required this.onCameraMove,
    required this.onCameraIdle,
    required this.onUseCurrentLocation,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 40.h,
      width: double.infinity,
      child: Stack(
        children: [
          GoogleMap(
            onMapCreated: onMapCreated,
            initialCameraPosition: CameraPosition(
              target: currentPosition,
              zoom: 16,
            ),
            onCameraMove: onCameraMove,
            onCameraIdle: onCameraIdle,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: false,
            markers: {
              Marker(
                markerId: const MarkerId('selected_location'),
                position: currentPosition,
                draggable: true,
                onDragEnd: (newPosition) {
                  onCameraMove(CameraPosition(target: newPosition, zoom: 16));
                  onCameraIdle();
                },
              ),
            },
          ),
          Center(
            child: CustomIconWidget(
              iconName: 'location_on',
              color: theme.colorScheme.primary,
              size: 48,
            ),
          ),
          Positioned(
            bottom: 4.h,
            right: 4.w,
            child: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(2.w),
              color: theme.colorScheme.surface,
              child: InkWell(
                onTap: isLoadingLocation ? null : onUseCurrentLocation,
                borderRadius: BorderRadius.circular(2.w),
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      isLoadingLocation
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  theme.colorScheme.primary,
                                ),
                              ),
                            )
                          : CustomIconWidget(
                              iconName: 'my_location',
                              color: theme.colorScheme.primary,
                              size: 20,
                            ),
                      SizedBox(width: 2.w),
                      Text(
                        'Use Current Location',
                        style: theme.textTheme.labelMedium!.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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
