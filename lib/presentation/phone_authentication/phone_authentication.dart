import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/food_illustration_widget.dart';
import './widgets/phone_input_section_widget.dart';

/// Phone Authentication Screen
/// Enables secure user login using mobile number verification optimized for Indian users
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/bloc/auth/auth_bloc.dart';
import '../../../logic/bloc/auth/auth_event.dart';
import '../../../logic/bloc/auth/auth_state.dart';

class PhoneAuthentication extends StatefulWidget {
  const PhoneAuthentication({super.key});

  @override
  State<PhoneAuthentication> createState() => _PhoneAuthenticationState();
}

class _PhoneAuthenticationState extends State<PhoneAuthentication> {
  final TextEditingController _phoneController = TextEditingController();
  final FocusNode _phoneFocusNode = FocusNode();
  String? _errorMessage;
  bool _isValidNumber = false;

  @override
  void initState() {
    super.initState();
    _loadLastUsedNumber();
    _phoneController.addListener(_validatePhoneNumber);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  /// Load last used phone number from secure storage
  Future<void> _loadLastUsedNumber() async {
    // In production, retrieve from SharedPreferences
    // For now, we'll skip this implementation
  }

  /// Validate Indian mobile number format (10 digits)
  void _validatePhoneNumber() {
    final phone = _phoneController.text;
    setState(() {
      _isValidNumber =
          phone.length == 10 && RegExp(r'^[6-9]\d{9}$').hasMatch(phone);
      if (_errorMessage != null && _isValidNumber) {
        _errorMessage = null;
      }
    });
  }

  /// Send OTP to the entered phone number
  void _sendOTP(BuildContext context) {
    if (!_isValidNumber) {
      setState(() {
        _errorMessage = 'Please enter a valid 10-digit mobile number';
      });
      return;
    }

    // Trigger BLoC event
    context.read<AuthBloc>().add(SendOtpEvent('+91${_phoneController.text}'));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        print('🔍 Phone Auth - Auth State Changed: ${state.runtimeType}');

        if (state is AuthOtpSent) {
          HapticFeedback.mediumImpact();
          final otp = state.data?['otp']?.toString();
          print('✅ OTP Sent! OTP: $otp');
          Navigator.pushNamed(
            context,
            '/otp-verification',
            arguments: {
              'phoneNumber': '+91${_phoneController.text}',
              'otp': otp,
              'verificationId': state.verificationId,
            },
          );
        } else if (state is AuthError) {
          setState(() {
            _errorMessage = state.message;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 5.w, vertical: 2.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Back button
                            Align(
                              alignment: Alignment.centerLeft,
                              child: IconButton(
                                icon: CustomIconWidget(
                                  iconName: 'arrow_back_ios_new',
                                  color: theme.colorScheme.onSurface,
                                  size: 20,
                                ),
                                onPressed: () => Navigator.pop(context),
                                tooltip: 'Back',
                              ),
                            ),
                            SizedBox(height: 2.h),

                            // Food illustration
                            FoodIllustrationWidget(),
                            SizedBox(height: 3.h),

                            // Title
                            Text(
                              'Welcome to DFD',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.onSurface,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 1.h),

                            // Subtitle
                            Text(
                              'Enter your phone number to continue',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 4.h),

                            // Phone input section
                            PhoneInputSectionWidget(
                              phoneController: _phoneController,
                              phoneFocusNode: _phoneFocusNode,
                              isValidNumber: _isValidNumber,
                              errorMessage: _errorMessage,
                              isLoading: isLoading,
                              onSendOTP: () => _sendOTP(context),
                            ),
                            SizedBox(height: 3.h),

                            // Divider with text
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: theme.colorScheme.outline
                                        .withValues(alpha: 0.3),
                                    thickness: 1,
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: theme.colorScheme.outline
                                        .withValues(alpha: 0.3),
                                    thickness: 1,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 3.h),

                            // Sign up link
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'New to the app? ',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: isLoading
                                      ? null
                                      : () {
                                          Navigator.pushNamed(
                                              context, '/user-registration');
                                        },
                                  child: Text(
                                    'Sign Up',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 2.h),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
