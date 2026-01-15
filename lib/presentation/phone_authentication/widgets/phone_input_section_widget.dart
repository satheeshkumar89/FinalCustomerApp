import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Phone input section widget with validation and OTP sending functionality
class PhoneInputSectionWidget extends StatelessWidget {
  final TextEditingController phoneController;
  final FocusNode phoneFocusNode;
  final bool isValidNumber;
  final String? errorMessage;
  final bool isLoading;
  final VoidCallback onSendOTP;

  const PhoneInputSectionWidget({
    super.key,
    required this.phoneController,
    required this.phoneFocusNode,
    required this.isValidNumber,
    this.errorMessage,
    required this.isLoading,
    required this.onSendOTP,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Phone number input field
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: errorMessage != null
                  ? theme.colorScheme.error
                  : isValidNumber
                      ? theme.colorScheme.primary.withValues(alpha: 0.5)
                      : theme.colorScheme.outline.withValues(alpha: 0.2),
              width: errorMessage != null || isValidNumber ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              // Country code prefix
              Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(
                      color: theme.colorScheme.outline.withValues(alpha: 0.2),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '🇮🇳',
                      style: TextStyle(fontSize: 18.sp),
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      '+91',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),

              // Phone number input
              Expanded(
                child: TextField(
                  controller: phoneController,
                  focusNode: phoneFocusNode,
                  enabled: !isLoading,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.2,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: InputDecoration(
                    hintText: 'Enter mobile number',
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    border: InputBorder.none,
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                    counterText: '',
                    suffixIcon: phoneController.text.isNotEmpty
                        ? IconButton(
                            icon: CustomIconWidget(
                              iconName:
                                  isValidNumber ? 'check_circle' : 'cancel',
                              color: isValidNumber
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant,
                              size: 20,
                            ),
                            onPressed: isLoading
                                ? null
                                : () {
                                    phoneController.clear();
                                    phoneFocusNode.requestFocus();
                                  },
                          )
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Error message
        if (errorMessage != null) ...[
          SizedBox(height: 1.h),
          Row(
            children: [
              CustomIconWidget(
                iconName: 'error_outline',
                color: theme.colorScheme.error,
                size: 16,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  errorMessage!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ],
          ),
        ],

        SizedBox(height: 3.h),

        // Send OTP button
        SizedBox(
          height: 56,
          child: ElevatedButton(
            onPressed: isLoading || !isValidNumber ? null : onSendOTP,
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              disabledBackgroundColor:
                  theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.12),
              disabledForegroundColor:
                  theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.38),
              elevation: isValidNumber && !isLoading ? 2 : 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: isLoading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.onPrimary,
                      ),
                    ),
                  )
                : Text(
                    'Send OTP',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
          ),
        ),

        // Helper text
        SizedBox(height: 2.h),
        Text(
          'We will send you a 6-digit verification code',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
