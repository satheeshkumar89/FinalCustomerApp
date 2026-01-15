import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';
import '../../../widgets/custom_image_widget.dart';

/// Food-themed illustration widget for phone authentication screen
class FoodIllustrationWidget extends StatelessWidget {
  const FoodIllustrationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      height: 25.h,
      constraints: BoxConstraints(
        maxHeight: 280,
        minHeight: 180,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background circle
          Container(
            width: 45.w,
            height: 45.w,
            constraints: BoxConstraints(
              maxWidth: 220,
              maxHeight: 220,
              minWidth: 160,
              minHeight: 160,
            ),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.colorScheme.primary.withValues(alpha: 0.1),
                  theme.colorScheme.secondary.withValues(alpha: 0.05),
                ],
              ),
            ),
          ),

          // Food illustration image
          CustomImageWidget(
            imageUrl: 'assets/images/applogo.png',
            width: 35.w,
            height: 35.w,
            fit: BoxFit.contain,
            semanticLabel: 'App Logo',
          ),

          // Decorative elements
          Positioned(
            top: 2.h,
            right: 8.w,
            child: Container(
              width: 8.w,
              height: 8.w,
              constraints: BoxConstraints(
                maxWidth: 40,
                maxHeight: 40,
                minWidth: 28,
                minHeight: 28,
              ),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.tertiary.withValues(alpha: 0.2),
              ),
            ),
          ),
          Positioned(
            bottom: 3.h,
            left: 10.w,
            child: Container(
              width: 6.w,
              height: 6.w,
              constraints: BoxConstraints(
                maxWidth: 32,
                maxHeight: 32,
                minWidth: 24,
                minHeight: 24,
              ),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: theme.colorScheme.primary.withValues(alpha: 0.15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
