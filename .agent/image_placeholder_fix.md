# Image Placeholder Fix

## 🐛 Issue

Restaurant cards were showing "Unable to load asset" error instead of images because:
1. API response doesn't include `cover_image` field for restaurants
2. `CustomImageWidget` was returning empty `SizedBox()` when `imageUrl` is null
3. No placeholder image was being displayed

## ✅ Solution

Updated `CustomImageWidget` to show a placeholder image when `imageUrl` is null or empty.

### Before:
```dart
Widget _buildImageView() {
  if (imageUrl != null) {
    // ... show image
  }
  return SizedBox(); // ❌ Empty widget when imageUrl is null
}
```

### After:
```dart
Widget _buildImageView() {
  // If imageUrl is null or empty, show placeholder
  if (imageUrl == null || imageUrl!.isEmpty) {
    return Image.asset(
      placeHolder, // 'assets/images/no-image.jpg'
      height: height,
      width: width,
      fit: fit ?? BoxFit.cover,
      semanticLabel: semanticLabel ?? 'Placeholder image',
    );
  }
  
  // ... rest of image loading logic
}
```

## 📁 Files Modified

| File | Change |
|------|--------|
| `lib/widgets/custom_image_widget.dart` | ✅ Show placeholder when imageUrl is null/empty |

## 🎯 What This Fixes

### Restaurant Cards
- **Before:** "Unable to load asset" error ❌
- **After:** Shows placeholder image (`no-image.jpg`) ✅

### Hero Banner (Offers)
- **Before:** Empty space if offer has no image ❌
- **After:** Shows placeholder image ✅

### Category Icons
- **Before:** Empty space if category has no icon ❌
- **After:** Shows placeholder image ✅

## 🖼️ Placeholder Image

**Location:** `assets/images/no-image.jpg`

**Declared in:** `pubspec.yaml`
```yaml
flutter:
  assets:
    - assets/images/
```

## 🧪 Testing

### Test 1: Restaurant Without Cover Image
1. Open home dashboard
2. **Expected:** Restaurant cards show placeholder image instead of error ✅

### Test 2: Offer Without Image
1. Check hero banner
2. **Expected:** Offers without images show placeholder ✅

### Test 3: Network Image Loading
1. When API provides `cover_image` URL
2. **Expected:** 
   - Shows loading indicator while fetching
   - Shows actual image when loaded
   - Shows placeholder if image fails to load ✅

## 📊 Image Loading Flow

```
CustomImageWidget receives imageUrl
    ↓
Is imageUrl null or empty?
    ├─→ YES → Show placeholder image (no-image.jpg) ✅
    └─→ NO → Check image type
            ├─→ Network → Load from URL
            │       ├─→ Success → Show image
            │       └─→ Error → Show placeholder
            ├─→ Asset → Load from assets
            ├─→ File → Load from file system
            └─→ SVG → Load SVG asset
```

## 🔧 Additional Improvements

### 1. Better Error Handling
- Placeholder shown for null/empty URLs
- Placeholder shown for network errors
- Placeholder shown for asset loading errors

### 2. Accessibility
- Added semantic label for placeholder: "Placeholder image"
- Maintains semantic labels for all image types

### 3. Consistent Behavior
- All image widgets now have fallback behavior
- No more empty spaces or error messages
- Consistent user experience across the app

## 🎨 Customizing Placeholder

To use a different placeholder image:

### Option 1: Change Default Placeholder
```dart
CustomImageWidget(
  imageUrl: restaurant.coverImage,
  placeHolder: 'assets/images/restaurant-placeholder.jpg', // Custom placeholder
)
```

### Option 2: Use Custom Error Widget
```dart
CustomImageWidget(
  imageUrl: restaurant.coverImage,
  errorWidget: Container(
    color: Colors.grey[200],
    child: Icon(Icons.restaurant, size: 48),
  ),
)
```

## 📝 API Integration Notes

### Current API Response (No Images):
```json
{
  "restaurants": [
    {
      "id": 1,
      "restaurant_name": "Test Spice Garden",
      "cover_image": null  // ← No image provided
    }
  ]
}
```

### Future Enhancement:
When backend adds `cover_image` URLs:
```json
{
  "restaurants": [
    {
      "id": 1,
      "restaurant_name": "Test Spice Garden",
      "cover_image": "https://example.com/images/restaurant1.jpg"  // ← Image URL
    }
  ]
}
```

The app will automatically:
1. Load the image from URL
2. Show loading indicator while fetching
3. Cache the image for faster subsequent loads
4. Fall back to placeholder if loading fails

## ✅ Summary

**Problem:** Restaurant cards showing "Unable to load asset" errors  
**Root Cause:** API doesn't provide `cover_image`, widget returned empty SizedBox  
**Solution:** Show placeholder image when imageUrl is null or empty  
**Result:** Clean UI with placeholder images instead of errors ✅

The app now gracefully handles missing images throughout the entire application!
