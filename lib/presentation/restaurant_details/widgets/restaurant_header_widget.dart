import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_image_widget.dart';

class RestaurantHeaderWidget extends StatelessWidget {
  final Map<String, dynamic> restaurantData;

  const RestaurantHeaderWidget({
    super.key,
    required this.restaurantData,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Cover image
        CustomImageWidget(
          imageUrl: restaurantData["coverImage"] as String,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          semanticLabel: restaurantData["semanticLabel"] as String,
        ),

        // Gradient overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.7),
              ],
            ),
          ),
        ),

        // Restaurant name overlay
        Positioned(
          bottom: 4.h,
          left: 4.w,
          right: 4.w,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                restaurantData["name"] as String,
                style: theme.textTheme.headlineMedium!.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                (restaurantData["cuisines"] as List<dynamic>)
                    .cast<String>()
                    .join(', '),
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
