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

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _isInitialized = false;
  bool _hasError = false;
  bool _hasNavigated = false; // Prevent multiple navigations

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeApp();
  }

  /// Setup logo animations
  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutBack,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeIn,
      ),
    );

    _animationController.forward();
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
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Hide status bar on Android, match brand color on iOS
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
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
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.primary,
                colorScheme.primaryContainer,
                colorScheme.secondary,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: SafeArea(
            child: _hasError
                ? _buildErrorView(theme, colorScheme)
                : _buildLogoView(theme, colorScheme),
          ),
        ),
      ),
    );
  }

  /// Build main logo view with animations
  Widget _buildLogoView(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(flex: 2),
        // Animated logo
        AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Opacity(
                opacity: _fadeAnimation.value,
                child: child,
              ),
            );
          },
          child: _buildLogo(colorScheme),
        ),
        const SizedBox(height: 24),
        // App name
        AnimatedBuilder(
          animation: _fadeAnimation,
          builder: (context, child) {
            return Opacity(
              opacity: _fadeAnimation.value,
              child: child,
            );
          },
          child: Text(
            'DFD',
            style: theme.textTheme.headlineLarge!.copyWith(
              color: colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: _fadeAnimation,
          builder: (context, child) {
            return Opacity(
              opacity: _fadeAnimation.value,
              child: child,
            );
          },
          child: Text(
            'Delicious food, delivered fast',
            style: theme.textTheme.bodyMedium!.copyWith(
              color: colorScheme.onPrimary.withValues(alpha: 0.9),
              letterSpacing: 0.5,
            ),
          ),
        ),
        const Spacer(flex: 2),
        // Loading indicator
        if (!_isInitialized)
          Padding(
            padding: const EdgeInsets.only(bottom: 48),
            child: SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(
                  colorScheme.onPrimary.withValues(alpha: 0.9),
                ),
              ),
            ),
          ),
        if (_isInitialized)
          Padding(
            padding: const EdgeInsets.only(bottom: 48),
            child: CustomIconWidget(
              iconName: 'check_circle',
              color: colorScheme.onPrimary,
              size: 32,
            ),
          ),
      ],
    );
  }

  /// Build logo widget
  Widget _buildLogo(ColorScheme colorScheme) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: colorScheme.onPrimary,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: CustomIconWidget(
          iconName: 'restaurant',
          color: colorScheme.primary,
          size: 64,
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
              color: colorScheme.onPrimary,
              size: 64,
            ),
            const SizedBox(height: 24),
            Text(
              'Connection Error',
              style: theme.textTheme.headlineSmall!.copyWith(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Unable to connect to server. Please check your internet connection and try again.',
              style: theme.textTheme.bodyMedium!.copyWith(
                color: colorScheme.onPrimary.withValues(alpha: 0.9),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _retryInitialization,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.onPrimary,
                foregroundColor: colorScheme.primary,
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
                    color: colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Retry',
                    style: theme.textTheme.labelLarge!.copyWith(
                      color: colorScheme.primary,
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
