import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class TrendingItemsWidget extends StatelessWidget {
  final Function(Map<String, dynamic>) onItemTap;

  const TrendingItemsWidget({
    super.key,
    required this.onItemTap,
  });

  List<Map<String, dynamic>> get _trendingItems => [
        {
          'type': 'dish',
          'id': 'dish_trend_001',
          'name': 'Chicken Biryani',
          'image':
              'https://images.unsplash.com/photo-1680928592636-24ac85972137',
          'semanticLabel':
              'Aromatic biryani rice with spices and garnished with herbs',
          'restaurantName': 'Biryani House',
          'price': 299,
        },
        {
          'type': 'dish',
          'id': 'dish_trend_002',
          'name': 'Margherita Pizza',
          'image':
              'https://images.unsplash.com/photo-1703784022146-b72677752ce5',
          'semanticLabel': 'Classic margherita pizza with fresh basil',
          'restaurantName': 'Pizza Paradise',
          'price': 349,
        },
        {
          'type': 'restaurant',
          'id': 'rest_trend_001',
          'name': 'Burger Junction',
          'image':
              'https://images.unsplash.com/photo-1654682094663-811a35b860c8',
          'semanticLabel': 'Juicy burger with lettuce and cheese',
          'rating': 4.3,
          'deliveryTime': '20-25 mins',
        },
        {
          'type': 'dish',
          'id': 'dish_trend_003',
          'name': 'Paneer Tikka',
          'image':
              'https://images.unsplash.com/photo-1629268481012-0c40a845cbf2',
          'semanticLabel': 'Grilled paneer tikka with colorful vegetables',
          'restaurantName': 'Spice Garden',
          'price': 249,
        },
      ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Trending Now',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _trendingItems.length,
            itemBuilder: (context, index) {
              final item = _trendingItems[index];
              return Container(
                width: 150,
                margin: const EdgeInsets.only(right: 12),
                child: Material(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  elevation: 1,
                  shadowColor: theme.shadowColor.withAlpha(26),
                  child: InkWell(
                    onTap: () => onItemTap(item),
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(12),
                          ),
                          child: CustomImageWidget(
                            imageUrl: item['image'],
                            height: 110,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            semanticLabel: item['semanticLabel'],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['name'],
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              if (item['type'] == 'dish')
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '₹${item['price']}',
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: theme.colorScheme.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color:
                                            theme.colorScheme.primaryContainer,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: CustomIconWidget(
                                        iconName: 'add',
                                        color: theme
                                            .colorScheme.onPrimaryContainer,
                                        size: 16,
                                      ),
                                    ),
                                  ],
                                )
                              else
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
                                    const SizedBox(width: 8),
                                    Text(
                                      item['deliveryTime'],
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}