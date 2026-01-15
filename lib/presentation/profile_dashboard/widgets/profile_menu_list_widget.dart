import 'package:flutter/material.dart';

/// Profile Menu List Widget
/// Organizes navigation options with icons, labels, and item counts
class ProfileMenuListWidget extends StatelessWidget {
  final VoidCallback onSavedAddressesPressed;
  final VoidCallback onPaymentMethodsPressed;
  final VoidCallback onOrderHistoryPressed;
  final VoidCallback onFavoritesPressed;
  final VoidCallback onNotificationsPressed;
  final VoidCallback onHelpSupportPressed;
  final VoidCallback onOffersDiscountsPressed;

  const ProfileMenuListWidget({
    super.key,
    required this.onSavedAddressesPressed,
    required this.onPaymentMethodsPressed,
    required this.onOrderHistoryPressed,
    required this.onFavoritesPressed,
    required this.onNotificationsPressed,
    required this.onHelpSupportPressed,
    required this.onOffersDiscountsPressed,
  });

  @override
  Widget build(BuildContext context) {
    // final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          _buildMenuItem(
            context,
            icon: Icons.location_on,
            title: 'Saved Addresses',
            subtitle: 'View all addresses',
            onTap: onSavedAddressesPressed,
          ),
          const Divider(height: 1),
          _buildMenuItem(
            context,
            icon: Icons.local_offer,
            title: 'Offers & Discounts',
            subtitle: 'View available offers',
            onTap: onOffersDiscountsPressed,
          ),
          const Divider(height: 1),
          _buildMenuItem(
            context,
            icon: Icons.receipt_long,
            title: 'Order History',
            subtitle: 'View all orders',
            onTap: onOrderHistoryPressed,
          ),
          const Divider(height: 1),
          _buildMenuItem(
            context,
            icon: Icons.receipt_long,
            title: 'Track Order',
            subtitle: 'View all orders',
            onTap: onOrderHistoryPressed,
          ),
          const Divider(height: 1),
          _buildMenuItem(
            context,
            icon: Icons.help_outline,
            title: 'Help & Support',
            subtitle: 'Get assistance',
            onTap: onHelpSupportPressed,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    String? badge,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: colorScheme.onPrimaryContainer,
          size: 24,
        ),
      ),
      title: Text(
        title,
        style: theme.textTheme.titleSmall,
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badge != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: colorScheme.error,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badge,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onError,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Icon(
            Icons.chevron_right,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
