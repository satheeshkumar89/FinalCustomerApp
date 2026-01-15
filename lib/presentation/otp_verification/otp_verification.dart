import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_export.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/bloc/auth/auth_bloc.dart';
import '../../logic/bloc/auth/auth_event.dart';
import '../../logic/bloc/auth/auth_state.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/otp_input_field_widget.dart';
import './widgets/phone_number_header_widget.dart';
import './widgets/resend_timer_widget.dart';
import './widgets/verification_illustration_widget.dart';

class OtpVerification extends StatefulWidget {
  const OtpVerification({super.key});

  @override
  State<OtpVerification> createState() => _OtpVerificationState();
}

class _OtpVerificationState extends State<OtpVerification>
    with SingleTickerProviderStateMixin {
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();

  // Removed local _isLoading as it will be handled by Bloc
  bool _hasError = false;
  String _errorMessage = '';
  String _phoneNumber = '+91 98765 43210';

  String _receivedOtp = '123456';
  String _verificationId = '';

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();

    // Get phone number and OTP from navigation arguments if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args != null && args is Map<String, dynamic>) {
        setState(() {
          _phoneNumber = args['phoneNumber'] ?? _phoneNumber;
          _receivedOtp = args['otp'] ?? _receivedOtp;
          _verificationId = args['verificationId'] ?? '';
        });
      }
    });

    // Initialize shake animation for error state
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _shakeAnimation = Tween<double>(begin: 0, end: 10).animate(
      CurvedAnimation(
        parent: _shakeController,
        curve: Curves.elasticIn,
      ),
    );

    // Auto-focus OTP field
    Future.delayed(const Duration(milliseconds: 300), () {
      _otpFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    _otpFocusNode.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp(BuildContext context, String otp) async {
    if (otp.length != 6) return;

    setState(() {
      _hasError = false;
      _errorMessage = '';
    });

    // Unfocus to hide keyboard
    _otpFocusNode.unfocus();

    // Trigger BLoC event
    context.read<AuthBloc>().add(VerifyOtpEvent(
          verificationId: _verificationId,
          otpCode: otp,
          phoneNumber: _phoneNumber,
        ));
  }

  Future<void> _resendOtp(BuildContext context) async {
    HapticFeedback.lightImpact();

    // Trigger BLoC event
    context.read<AuthBloc>().add(SendOtpEvent(_phoneNumber));

    // Clear previous OTP and errors
    setState(() {
      _hasError = false;
      _errorMessage = '';
    });
    _otpController.clear();
    _otpFocusNode.requestFocus();
  }

  /*
  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            'Need Help?',
            style: theme.textTheme.titleLarge,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHelpOption(
                context,
                icon: 'phone',
                title: 'Call Support',
                subtitle: '1800-123-4567',
              ),
              const SizedBox(height: 16),
              _buildHelpOption(
                context,
                icon: 'email',
                title: 'Email Support',
                subtitle: 'support@foodieexpress.com',
              ),
              const SizedBox(height: 16),
              _buildHelpOption(
                context,
                icon: 'chat',
                title: 'Live Chat',
                subtitle: 'Chat with our team',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Close',
                style: TextStyle(color: colorScheme.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHelpOption(
    BuildContext context, {
    required String icon,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Opening $title...'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: icon,
                color: colorScheme.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            CustomIconWidget(
              iconName: 'arrow_forward_ios',
              color: colorScheme.onSurfaceVariant,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
  */

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        print('🔍 OTP Screen - Auth State Changed: ${state.runtimeType}');

        if (state is AuthAuthenticated) {
          // Success - trigger haptic feedback
          HapticFeedback.mediumImpact();

          print(
              '✅ OTP Verified! Token: ${state.accessToken.substring(0, 20)}...');
          print('✅ Token saved to storage, navigating to home');

          // Navigate to home dashboard or registration depending on user status
          if (state.customer.fullName == null ||
              state.customer.fullName!.isEmpty) {
            print('🆕 New user detected, navigating to registration');
            Navigator.pushReplacementNamed(
              context,
              '/user-registration',
            );
          } else {
            print('👋 Existing user detected, navigating to home');
            Navigator.pushReplacementNamed(
              context,
              '/home-dashboard',
            );
          }
        } else if (state is AuthOtpSent) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Theme.of(context).colorScheme.primary,
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
          );
        } else if (state is AuthError) {
          // Error - trigger error haptic and shake animation
          HapticFeedback.heavyImpact();
          _shakeController.forward().then((_) => _shakeController.reverse());

          setState(() {
            _hasError = true;
            _errorMessage = state.message;
          });

          // Clear OTP field
          _otpController.clear();

          // Refocus for retry
          Future.delayed(const Duration(milliseconds: 500), () {
            _otpFocusNode.requestFocus();
          });
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: CustomIconWidget(
                iconName: 'arrow_back_ios_new',
                color: colorScheme.onSurface,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
              tooltip: 'Back',
            ),
            systemOverlayStyle: SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: theme.brightness == Brightness.light
                  ? Brightness.dark
                  : Brightness.light,
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 24),

                  // Phone number header
                  PhoneNumberHeaderWidget(phoneNumber: _phoneNumber),

                  const SizedBox(height: 40),

                  // Verification illustration
                  const VerificationIllustrationWidget(),

                  const SizedBox(height: 48),

                  // OTP input field with shake animation
                  AnimatedBuilder(
                    animation: _shakeAnimation,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(_shakeAnimation.value, 0),
                        child: child,
                      );
                    },
                    child: OtpInputFieldWidget(
                      controller: _otpController,
                      focusNode: _otpFocusNode,
                      onCompleted: (otp) => _verifyOtp(context, otp),
                      hasError: _hasError,
                    ),
                  ),

                  // Error message
                  if (_hasError) ...[
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'error_outline',
                          color: colorScheme.error,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _errorMessage,
                          style: theme.textTheme.bodySmall!.copyWith(
                            color: colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 32),

                  // Resend timer
                  ResendTimerWidget(
                    onResend: () => _resendOtp(context),
                    initialSeconds: 60,
                  ),

                  const SizedBox(height: 24),

                  // Manual verify button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () {
                              if (_otpController.text.length == 6) {
                                _verifyOtp(context, _otpController.text);
                              }
                            },
                      child: isLoading
                          ? SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  colorScheme.onPrimary,
                                ),
                              ),
                            )
                          : Text(
                              'Verify OTP',
                              style: theme.textTheme.labelLarge!.copyWith(
                                color: colorScheme.onPrimary,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Help text
                  // TextButton(
                  //   onPressed: _showHelpDialog,
                  //   child: Row(
                  //     mainAxisSize: MainAxisSize.min,
                  //     children: [
                  //       Text(
                  //         'Didn\'t receive code? ',
                  //         style: theme.textTheme.bodyMedium!.copyWith(
                  //           color: colorScheme.onSurfaceVariant,
                  //         ),
                  //       ),
                  //       Text(
                  //         'Get Help',
                  //         style: theme.textTheme.bodyMedium!.copyWith(
                  //           color: colorScheme.primary,
                  //           fontWeight: FontWeight.w600,
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),

                  const SizedBox(height: 16),

                  // Mock credentials info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: colorScheme.outline.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CustomIconWidget(
                              iconName: 'info_outline',
                              color: colorScheme.primary,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'OTP',
                              style: theme.textTheme.labelMedium!.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Use OTP: $_receivedOtp',
                          style: theme.textTheme.bodySmall!.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
