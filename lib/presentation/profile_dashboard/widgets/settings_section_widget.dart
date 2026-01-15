import 'package:flutter/material.dart';

/// Settings Section Widget
/// Provides toggles for notifications, dark mode, and language selection
class SettingsSectionWidget extends StatelessWidget {
  final bool notificationsEnabled;
  final bool darkModeEnabled;
  final String selectedLanguage;
  final Function(bool) onNotificationsToggle;
  final Function(bool) onDarkModeToggle;
  final Function(String) onLanguageChanged;

  const SettingsSectionWidget({
    super.key,
    required this.notificationsEnabled,
    required this.darkModeEnabled,
    required this.selectedLanguage,
    required this.onNotificationsToggle,
    required this.onDarkModeToggle,
    required this.onLanguageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Settings',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Notifications Toggle
          SwitchListTile(
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.notifications,
                color: colorScheme.onPrimaryContainer,
                size: 24,
              ),
            ),
            title: Text(
              'Push Notifications',
              style: theme.textTheme.titleSmall,
            ),
            subtitle: Text(
              'Receive order updates',
              style: theme.textTheme.bodySmall,
            ),
            value: notificationsEnabled,
            onChanged: onNotificationsToggle,
          ),

          const Divider(height: 1),

          // Dark Mode Toggle
          SwitchListTile(
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                darkModeEnabled ? Icons.dark_mode : Icons.light_mode,
                color: colorScheme.onPrimaryContainer,
                size: 24,
              ),
            ),
            title: Text(
              'Dark Mode',
              style: theme.textTheme.titleSmall,
            ),
            subtitle: Text(
              'Switch theme appearance',
              style: theme.textTheme.bodySmall,
            ),
            value: darkModeEnabled,
            onChanged: onDarkModeToggle,
          ),

          const Divider(height: 1),

          // Language Selection
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.language,
                color: colorScheme.onPrimaryContainer,
                size: 24,
              ),
            ),
            title: Text(
              'Language',
              style: theme.textTheme.titleSmall,
            ),
            subtitle: Text(
              selectedLanguage,
              style: theme.textTheme.bodySmall,
            ),
            trailing: Icon(
              Icons.chevron_right,
              color: colorScheme.onSurfaceVariant,
            ),
            onTap: () => _showLanguageDialog(context),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final languages = [
      'English',
      'Spanish',
      'French',
      'German',
      'Italian',
      'Portuguese',
      'Chinese',
      'Japanese',
      'Korean',
    ];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Language'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: languages.length,
              itemBuilder: (context, index) {
                final language = languages[index];
                final isSelected = language == selectedLanguage;

                return RadioListTile<String>(
                  title: Text(language),
                  value: language,
                  groupValue: selectedLanguage,
                  selected: isSelected,
                  onChanged: (value) {
                    if (value != null) {
                      onLanguageChanged(value);
                      Navigator.pop(context);
                    }
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }
}
