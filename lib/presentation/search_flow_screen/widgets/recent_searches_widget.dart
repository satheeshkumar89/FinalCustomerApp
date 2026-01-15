import 'package:flutter/material.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class RecentSearchesWidget extends StatelessWidget {
  final List<String> searches;
  final Function(String) onSearchTap;
  final Function(String) onDeleteSearch;

  const RecentSearchesWidget({
    super.key,
    required this.searches,
    required this.onSearchTap,
    required this.onDeleteSearch,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Searches',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: searches.map((search) {
              return Chip(
                label: Text(search),
                onDeleted: () => onDeleteSearch(search),
                deleteIcon: CustomIconWidget(
                  iconName: 'close',
                  color: theme.colorScheme.onSurfaceVariant,
                  size: 18,
                ),
                backgroundColor: theme.colorScheme.surface,
                side: BorderSide(
                  color: theme.colorScheme.outline.withAlpha(77),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
