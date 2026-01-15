import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class SearchResultsWidget extends StatelessWidget {
  final List<Map<String, dynamic>> results;
  final String sortBy;
  final Function(String) onSortChanged;
  final Function(Map<String, dynamic>) onItemTap;

  const SearchResultsWidget({
    super.key,
    required this.results,
    required this.sortBy,
    required this.onSortChanged,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomIconWidget(
                iconName: 'search_off',
                color: theme.colorScheme.onSurfaceVariant,
                size: 80,
              ),
              const SizedBox(height: 24),
              Text(
                'No results found',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Try searching with different keywords',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              bottom: BorderSide(
                color: theme.colorScheme.outline.withAlpha(51),
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${results.length} results found',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              PopupMenuButton<String>(
                initialValue: sortBy,
                onSelected: onSortChanged,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Sort: $sortBy',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    CustomIconWidget(
                      iconName: 'arrow_drop_down',
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                  ],
                ),
                itemBuilder: (context) => [
                  'Relevance',
                  'Rating',
                  'Delivery Time',
                  'Price (Low to High)',
                  'Price (High to Low)',
                ]
                    .map((option) => PopupMenuItem(
                          value: option,
                          child: Text(option),
                        ))
                    .toList(),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: results.length,
            itemBuilder: (context, index) {
              final item = results[index];
              return _buildResultItem(context, theme, item);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResultItem(
      BuildContext context, ThemeData theme, Map<String, dynamic> item) {
    final isRestaurant = item['type'] == 'restaurant';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        elevation: 1,
        shadowColor: theme.shadowColor.withAlpha(26),
        child: InkWell(
          onTap: () => onItemTap(item),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CustomImageWidget(
                    imageUrl: item['image'],
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    semanticLabel: item['semanticLabel'],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (!isRestaurant)
                            Container(
                              width: 12,
                              height: 12,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color:
                                    item['isVeg'] ? Colors.green : Colors.red,
                                border: Border.all(
                                  color:
                                      item['isVeg'] ? Colors.green : Colors.red,
                                  width: 1,
                                ),
                              ),
                              child: item['isVeg']
                                  ? const Icon(
                                      Icons.circle,
                                      size: 6,
                                      color: Colors.green,
                                    )
                                  : const Icon(
                                      Icons.circle,
                                      size: 6,
                                      color: Colors.red,
                                    ),
                            ),
                          Expanded(
                            child: Text(
                              item['name'],
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (isRestaurant)
                        Text(
                          (item['cuisines'] as List).join(', '),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      else
                        Text(
                          item['restaurantName'],
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'star',
                            color: Colors.amber,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${item['rating']}',
                            style: theme.textTheme.bodySmall,
                          ),
                          if (isRestaurant) ...[
                            const SizedBox(width: 12),
                            CustomIconWidget(
                              iconName: 'schedule',
                              color: theme.colorScheme.onSurfaceVariant,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              item['deliveryTime'],
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                          const Spacer(),
                          if (!isRestaurant)
                            Text(
                              '₹${item['price']}',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          else if (item['offer'] != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item['offer'],
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!isRestaurant) ...[
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: CustomIconWidget(
                      iconName: 'add',
                      color: theme.colorScheme.onPrimaryContainer,
                      size: 20,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}