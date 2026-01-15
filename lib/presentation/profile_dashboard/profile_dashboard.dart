import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/bloc/profile/profile_bloc.dart';
import '../../logic/bloc/profile/profile_event.dart';
import '../../logic/bloc/profile/profile_state.dart';
import '../../logic/bloc/auth/auth_bloc.dart';
import '../../logic/bloc/auth/auth_state.dart';

import '../../core/app_export.dart';
import '../../routes/app_routes.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/profile_header_widget.dart';
import './widgets/profile_menu_list_widget.dart';
import './widgets/settings_section_widget.dart';

/// Profile Dashboard Screen
/// Comprehensive account management hub with user information and navigation
class ProfileDashboard extends StatefulWidget {
  const ProfileDashboard({super.key});

  @override
  State<ProfileDashboard> createState() => _ProfileDashboardState();
}

class _ProfileDashboardState extends State<ProfileDashboard> {
  final ImagePicker _imagePicker = ImagePicker();

  // Mock user data
  String _profileImageUrl =
      'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=400';
  String _userName = 'John Doe';
  String _userPhone = '+1 234-567-8900';
  String _userEmail = 'john.doe@example.com';
  bool _isPhoneVerified = true;
  bool _isEmailVerified = true;
  // final String _membershipStatus = 'Gold Member';
  // final String _joinDate = 'Member since Jan 2023';
  // final int _totalOrders = 127;

  // Settings
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  String _selectedLanguage = 'English';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<ProfileBloc>().add(LoadProfile(authState.accessToken));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Profile', style: theme.textTheme.titleLarge),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          } else if (state is ProfileUpdateSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          String displayImage = _profileImageUrl;
          String displayName = _userName;
          String displayPhone = _userPhone;
          String displayEmail = _userEmail;
          bool displayPhoneVerified = _isPhoneVerified;
          bool displayEmailVerified = _isEmailVerified;

          if (state is ProfileLoaded) {
            final profile = state.profile;
            displayImage = profile.profilePhoto ?? _profileImageUrl;
            displayName = profile.fullName ?? 'User';
            displayPhone = profile.phoneNumber;
            displayEmail = profile.email ?? '';
            displayPhoneVerified =
                true; // Assuming phone is verified if logged in
            displayEmailVerified = profile.email != null;
          }

          return RefreshIndicator(
            onRefresh: _handleRefresh,
            child: CustomScrollView(
              slivers: [
                // Profile Header
                SliverToBoxAdapter(
                  child: ProfileHeaderWidget(
                    profileImageUrl: displayImage,
                    userName: displayName,
                    userPhone: displayPhone,
                    userEmail: displayEmail,
                    isPhoneVerified: displayPhoneVerified,
                    isEmailVerified: displayEmailVerified,
                    onEditPressed: () => _showEditProfileDialog(
                      currentName: displayName,
                      currentPhone: displayPhone,
                      currentEmail: displayEmail,
                    ),
                    onProfilePhotoTap: _showPhotoSourceDialog,
                  ),
                ),

                // Account Information Card
                // SliverToBoxAdapter(
                //   child: AccountInfoCardWidget(
                //     membershipStatus: _membershipStatus,
                //     joinDate: _joinDate,
                //     totalOrders: _totalOrders,
                //   ),
                // ),

                // Navigation Menu
                SliverToBoxAdapter(
                  child: ProfileMenuListWidget(
                    onSavedAddressesPressed: () => Navigator.pushNamed(
                        context, AppRoutes.addressManagement),
                    onPaymentMethodsPressed: () {
                      // Navigate to payment methods
                    },
                    onOrderHistoryPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.orderTracking),
                    onFavoritesPressed: () {
                      // Navigate to favorites
                    },
                    onNotificationsPressed: () {
                      // Navigate to notifications
                    },
                    onHelpSupportPressed: () {
                      // Navigate to help & support
                    },
                    onOffersDiscountsPressed: () => Navigator.pushNamed(
                        context, AppRoutes.offersDiscountsScreen),
                  ),
                ),

                // Settings Section
                SliverToBoxAdapter(
                  child: SettingsSectionWidget(
                    notificationsEnabled: _notificationsEnabled,
                    darkModeEnabled: _darkModeEnabled,
                    selectedLanguage: _selectedLanguage,
                    onNotificationsToggle: (value) {
                      setState(() => _notificationsEnabled = value);
                    },
                    onDarkModeToggle: (value) {
                      setState(() => _darkModeEnabled = value);
                    },
                    onLanguageChanged: (value) {
                      setState(() => _selectedLanguage = value);
                    },
                  ),
                ),

                // Logout Button
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: OutlinedButton(
                      onPressed: _showLogoutDialog,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colorScheme.error,
                        side: BorderSide(color: colorScheme.error),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout, color: colorScheme.error),
                          const SizedBox(width: 8),
                          Text('Logout',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colorScheme.error,
                                fontWeight: FontWeight.w600,
                              )),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom padding for navigation bar
                const SliverToBoxAdapter(
                  child: SizedBox(height: 80),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: CustomBottomBar(
        currentIndex: 3, // Profile tab
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, AppRoutes.homeDashboard);
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, AppRoutes.orderHistory);
          }
        },
      ),
    );
  }

  Future<void> _handleRefresh() async {
    _loadProfile();
  }

  void _showPhotoSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text('Cancel'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image != null) {
        // In a real app, upload image to server
        setState(() {
          _profileImageUrl = image.path;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile photo updated')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    }
  }

  void _showEditProfileDialog({
    required String currentName,
    required String currentPhone,
    required String currentEmail,
  }) {
    final profileBloc = context.read<ProfileBloc>();
    final authBloc = context.read<AuthBloc>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        final nameController = TextEditingController(text: currentName);
        final phoneController = TextEditingController(text: currentPhone);
        final emailController = TextEditingController(text: currentEmail);

        return AlertDialog(
          title: const Text('Edit Profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                  readOnly: true, // Phone number usually not editable directly
                  enabled: false,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final authState = authBloc.state;
                if (authState is AuthAuthenticated) {
                  profileBloc.add(UpdateProfile(
                    token: authState.accessToken,
                    fullName: nameController.text,
                    email: emailController.text,
                  ));
                }
                Navigator.pop(dialogContext);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.phoneAuthentication,
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }
}
