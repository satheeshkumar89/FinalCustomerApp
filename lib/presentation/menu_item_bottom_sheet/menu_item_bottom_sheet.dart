import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/addon_selection_widget.dart';
import './widgets/quantity_selector_widget.dart';
import './widgets/special_instructions_widget.dart';
import './widgets/variant_selection_widget.dart';

class MenuItemBottomSheet extends StatefulWidget {
  final Map<String, dynamic>? menuItem;

  const MenuItemBottomSheet({
    super.key,
    this.menuItem,
  });

  @override
  State<MenuItemBottomSheet> createState() => _MenuItemBottomSheetState();
}

class _MenuItemBottomSheetState extends State<MenuItemBottomSheet> {
  late Map<String, dynamic> _currentItem;
  int _selectedVariantIndex = 0;
  List<int> _selectedAddons = [];
  int _quantity = 1;
  String _specialInstructions = '';
  bool _isFavorite = false;
  int _currentImageIndex = 0;
  bool _isAddingToCart = false;

  @override
  void initState() {
    super.initState();
    _currentItem = widget.menuItem ?? _getDefaultMenuItem();
  }

  Map<String, dynamic> _getDefaultMenuItem() {
    return {
      "id": 1,
      "name": "Paneer Tikka Pizza",
      "description":
          "Delicious pizza topped with marinated paneer tikka, bell peppers, onions, and special tandoori sauce on a crispy thin crust",
      "basePrice": 299.0,
      "images": [
        {
          "url":
              "https://images.unsplash.com/photo-1620374645466-dc3ff1558148",
          "semanticLabel":
              "Close-up of a freshly baked pizza with golden cheese, colorful bell peppers, and paneer chunks on a wooden serving board"
        },
        {
          "url":
              "https://images.unsplash.com/photo-1633158108247-8ba8926ad887",
          "semanticLabel":
              "Top view of a whole pizza with melted cheese and vegetable toppings on a dark slate surface"
        },
        {
          "url":
              "https://images.unsplash.com/photo-1724734333243-17c38ef0cdfd",
          "semanticLabel":
              "Side angle of a pizza slice being lifted showing stretchy melted cheese"
        }
      ],
      "variants": [
        {
          "name": "Regular (8 inch)",
          "price": 0.0,
          "description": "Perfect for 1-2 people"
        },
        {
          "name": "Medium (10 inch)",
          "price": 100.0,
          "description": "Ideal for 2-3 people"
        },
        {
          "name": "Large (12 inch)",
          "price": 200.0,
          "description": "Great for 3-4 people"
        }
      ],
      "addons": [
        {
          "name": "Extra Cheese",
          "price": 50.0,
          "description": "Double the cheese goodness"
        },
        {
          "name": "Stuffed Crust",
          "price": 80.0,
          "description": "Cheese-filled crust edges"
        },
        {
          "name": "Jalapenos",
          "price": 30.0,
          "description": "Spicy pickled peppers"
        },
        {
          "name": "Olives",
          "price": 40.0,
          "description": "Black and green olives"
        },
        {
          "name": "Mushrooms",
          "price": 60.0,
          "description": "Fresh button mushrooms"
        }
      ],
      "nutritionalInfo": {
        "calories": "450 kcal",
        "protein": "18g",
        "carbs": "52g",
        "fat": "16g"
      },
      "allergens": ["Dairy", "Gluten"],
      "isVeg": true,
      "rating": 4.5,
      "reviewCount": 234
    };
  }

  double _calculateTotalPrice() {
    double total = (_currentItem["basePrice"] as num).toDouble();

    // Add variant price
    if (_selectedVariantIndex < (_currentItem["variants"] as List).length) {
      total += ((_currentItem["variants"] as List)[_selectedVariantIndex]
              ["price"] as num)
          .toDouble();
    }

    // Add addon prices
    for (int index in _selectedAddons) {
      if (index < (_currentItem["addons"] as List).length) {
        total += ((_currentItem["addons"] as List)[index]["price"] as num)
            .toDouble();
      }
    }

    return total * _quantity;
  }

  void _handleAddToCart() async {
    setState(() => _isAddingToCart = true);

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 800));

    if (mounted) {
      setState(() => _isAddingToCart = false);

      // Show success feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_currentItem["name"]} added to cart'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'VIEW CART',
            onPressed: () => Navigator.pushNamed(context, '/shopping-cart'),
          ),
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Drag handle
              Container(
                margin: EdgeInsets.symmetric(vertical: 1.h),
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color:
                      theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Scrollable content
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.zero,
                  children: [
                    _buildImageGallery(theme),
                    _buildItemHeader(theme),
                    _buildNutritionalInfo(theme),
                    _buildAllergenWarning(theme),
                    VariantSelectionWidget(
                      variants: (_currentItem["variants"] as List)
                          .cast<Map<String, dynamic>>(),
                      selectedIndex: _selectedVariantIndex,
                      onVariantSelected: (index) {
                        setState(() => _selectedVariantIndex = index);
                      },
                    ),
                    AddonSelectionWidget(
                      addons: (_currentItem["addons"] as List)
                          .cast<Map<String, dynamic>>(),
                      selectedAddons: _selectedAddons,
                      onAddonToggled: (index) {
                        setState(() {
                          if (_selectedAddons.contains(index)) {
                            _selectedAddons.remove(index);
                          } else {
                            _selectedAddons.add(index);
                          }
                        });
                      },
                    ),
                    SpecialInstructionsWidget(
                      instructions: _specialInstructions,
                      onInstructionsChanged: (value) {
                        setState(() => _specialInstructions = value);
                      },
                    ),
                    SizedBox(height: 10.h),
                  ],
                ),
              ),

              // Bottom action bar
              _buildBottomActionBar(theme),
            ],
          ),
        );
      },
    );
  }

  Widget _buildImageGallery(ThemeData theme) {
    final images =
        (_currentItem["images"] as List).cast<Map<String, dynamic>>();

    return Stack(
      children: [
        SizedBox(
          height: 30.h,
          child: PageView.builder(
            itemCount: images.length,
            onPageChanged: (index) {
              setState(() => _currentImageIndex = index);
            },
            itemBuilder: (context, index) {
              return CustomImageWidget(
                imageUrl: images[index]["url"] as String,
                width: double.infinity,
                height: 30.h,
                fit: BoxFit.cover,
                semanticLabel: images[index]["semanticLabel"] as String,
              );
            },
          ),
        ),

        // Image indicators
        Positioned(
          bottom: 2.h,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              images.length,
              (index) => Container(
                margin: EdgeInsets.symmetric(horizontal: 0.5.w),
                width: _currentImageIndex == index ? 3.w : 2.w,
                height: 1.h,
                decoration: BoxDecoration(
                  color: _currentImageIndex == index
                      ? theme.colorScheme.primary
                      : Colors.white.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),

        // Favorite button
        Positioned(
          top: 2.h,
          right: 4.w,
          child: Material(
            color: Colors.white.withValues(alpha: 0.9),
            shape: const CircleBorder(),
            elevation: 2,
            child: InkWell(
              onTap: () {
                setState(() => _isFavorite = !_isFavorite);
              },
              customBorder: const CircleBorder(),
              child: Padding(
                padding: EdgeInsets.all(2.w),
                child: CustomIconWidget(
                  iconName: _isFavorite ? 'favorite' : 'favorite_border',
                  color: _isFavorite
                      ? theme.colorScheme.error
                      : theme.colorScheme.onSurfaceVariant,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildItemHeader(ThemeData theme) {
    return Padding(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (_currentItem["isVeg"] == true)
                Container(
                  padding: EdgeInsets.all(0.5.w),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.green, width: 2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Container(
                    width: 2.w,
                    height: 2.w,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  _currentItem["name"] as String,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Row(
            children: [
              CustomIconWidget(
                iconName: 'star',
                color: Colors.amber,
                size: 16,
              ),
              SizedBox(width: 1.w),
              Text(
                '${_currentItem["rating"]} (${_currentItem["reviewCount"]} reviews)',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            _currentItem["description"] as String,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            '₹${(_currentItem["basePrice"] as num).toStringAsFixed(0)}',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutritionalInfo(ThemeData theme) {
    if (_currentItem["nutritionalInfo"] == null) return const SizedBox.shrink();

    final nutritionalInfo =
        _currentItem["nutritionalInfo"] as Map<String, dynamic>;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nutritional Information',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Wrap(
            spacing: 4.w,
            runSpacing: 1.h,
            children: nutritionalInfo.entries.map((entry) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${entry.key}: ',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    entry.value as String,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAllergenWarning(ThemeData theme) {
    if (_currentItem["allergens"] == null ||
        (_currentItem["allergens"] as List).isEmpty) {
      return const SizedBox.shrink();
    }

    final allergens = (_currentItem["allergens"] as List).cast<String>();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.error.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: 'warning_amber',
            color: theme.colorScheme.error,
            size: 20,
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              'Contains: ${allergens.join(', ')}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(ThemeData theme) {
    final totalPrice = _calculateTotalPrice();

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.1),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            QuantitySelectorWidget(
              quantity: _quantity,
              onQuantityChanged: (newQuantity) {
                setState(() => _quantity = newQuantity);
              },
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: ElevatedButton(
                onPressed: _isAddingToCart ? null : _handleAddToCart,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 3.5.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isAddingToCart
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            theme.colorScheme.onPrimary,
                          ),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Add to Cart',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            '₹${totalPrice.toStringAsFixed(0)}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
