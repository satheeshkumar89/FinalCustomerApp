import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

/// Social login section widget with Google and Apple Sign-In options
class SocialLoginSectionWidget extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onGoogleSignIn;
  final VoidCallback onAppleSignIn;

  const SocialLoginSectionWidget({
    super.key,
    required this.isLoading,
    required this.onGoogleSignIn,
    required this.onAppleSignIn,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isIOS = !kIsWeb && Platform.isIOS;

    return Column(
      children: [
        // Google Sign-In button
        SizedBox(
          height: 56,
          child: OutlinedButton(
            onPressed: isLoading ? null : onGoogleSignIn,
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.onSurface,
              side: BorderSide(
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomImageWidget(
                  imageUrl:
                      'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                  semanticLabel:
                      'Google logo with four colors: blue, red, yellow, and green in a stylized G shape',
                ),
                SizedBox(width: 3.w),
                Text(
                  'Continue with Google',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Apple Sign-In button (iOS only)
        if (isIOS) ...[
          SizedBox(height: 2.h),
          SizedBox(
            height: 56,
            child: OutlinedButton(
              onPressed: isLoading ? null : onAppleSignIn,
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.onSurface,
                backgroundColor: Colors.black,
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'apple',
                    color: Colors.white,
                    size: 24,
                  ),
                  SizedBox(width: 3.w),
                  Text(
                    'Continue with Apple',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],

        SizedBox(height: 2.h),

        // Terms and privacy text
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          child: Text(
            'By continuing, you agree to our Terms of Service and Privacy Policy',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 11,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
