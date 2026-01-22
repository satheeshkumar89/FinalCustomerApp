import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import '../../logic/bloc/auth/auth_bloc.dart';
import '../../logic/bloc/auth/auth_state.dart';

/// Splash Screen - Branded app launch experience with initialization
/// Displays logo animation while loading core services and determining navigation path
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isInitialized = false;
  bool _hasError = false;
  bool _hasNavigated = false; // Prevent multiple navigations

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  /// Initialize app services and determine navigation
  Future<void> _initializeApp() async {
    try {
      print('🔄 SplashScreen - Starting initialization...');
      // Wait for minimum splash duration and other tasks
      await Future.wait([
        _loadUserPreferences(),
        _prepareCachedContent(),
        Future.delayed(const Duration(seconds: 2)), // Minimum splash duration
      ]);

      if (!mounted) return;

      print('✅ SplashScreen - Initialization complete');

      setState(() {
        _isInitialized = true;
      });

      // Small delay before checking navigation
      await Future.delayed(const Duration(milliseconds: 300));

      // Trigger navigation check after initialization
      if (mounted) {
        final authState = context.read<AuthBloc>().state;
        print(
            '🔍 SplashScreen - Checking auth state: ${authState.runtimeType}');
        if (authState is AuthAuthenticated || authState is AuthInitial) {
          _navigateToNextScreen(authState);
        } else {
          print(
              '⚠️ SplashScreen - Unexpected auth state: ${authState.runtimeType}');
        }
      }
    } catch (e) {
      print('❌ SplashScreen - Initialization error: $e');
      if (!mounted) return;
      setState(() {
        _hasError = true;
      });
    }
  }

  /// Load user preferences
  Future<void> _loadUserPreferences() async {
    await Future.delayed(const Duration(milliseconds: 300));
    // Mock preferences loading
  }

  /// Prepare cached content
  Future<void> _prepareCachedContent() async {
    await Future.delayed(const Duration(milliseconds: 400));
    // Mock cache preparation
  }

  /// Navigate to appropriate screen based on user state
  void _navigateToNextScreen(AuthState authState) {
    if (_hasNavigated) return; // Prevent multiple navigations
    _hasNavigated = true;

    print('🔍 SplashScreen - Auth State: ${authState.runtimeType}');

    if (authState is AuthAuthenticated) {
      if (authState.customer.fullName == null ||
          authState.customer.fullName!.isEmpty) {
        print(
            '🆕 Authenticated but profile incomplete, navigating to registration');
        Navigator.pushReplacementNamed(context, '/user-registration');
      } else {
        print('✅ User authenticated and profile complete, navigating to home');
        Navigator.pushReplacementNamed(context, '/home-dashboard');
      }
    } else {
      print('❌ User not authenticated, navigating to login');
      Navigator.pushReplacementNamed(context, '/phone-authentication');
    }
  }

  /// Retry initialization on error
  void _retryInitialization() {
    setState(() {
      _hasError = false;
      _isInitialized = false;
      _hasNavigated = false;
    });
    _initializeApp();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Set status bar to be light for white background
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        // Only navigate when initialization is complete
        if (_isInitialized && !_hasError) {
          // Navigate based on auth state (AuthAuthenticated or AuthInitial)
          if (state is AuthAuthenticated || state is AuthInitial) {
            _navigateToNextScreen(state);
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: _hasError
                ? _buildErrorView(theme, colorScheme)
                : Image.asset(
                    'assets/images/applogo.png',
                    width: 200,
                    height: 200,
                    fit: BoxFit.contain,
                  ),
          ),
        ),
      ),
    );
  }

  /// Build error view with retry option
  Widget _buildErrorView(ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'error_outline',
              color: colorScheme.error,
              size: 64,
            ),
            const SizedBox(height: 24),
            Text(
              'Connection Error',
              style: theme.textTheme.headlineSmall!.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Unable to connect to server. Please check your internet connection and try again.',
              style: theme.textTheme.bodyMedium!.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.9),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _retryInitialization,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: 'refresh',
                    color: colorScheme.onPrimary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Retry',
                    style: theme.textTheme.labelLarge!.copyWith(
                      color: colorScheme.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
