# Home Dashboard API Integration Review

## Overview
This document summarizes the review and updates made to align the HomeDashboard and related BLoC components with the actual API response from `/customer/home`.

## API Response Structure

The `/customer/home` endpoint returns:

```json
{
  "success": true,
  "message": "Home data fetched successfully",
  "data": {
    "categories": [...],
    "restaurants": [...],
    "offers": [...]
  }
}
```

## Changes Made

### 1. **CategoryModel** (`lib/data/models/home/home_response_model.dart`)

**Previous Structure:**
- `id`: String
- `name`: String
- `image`: String

**Updated Structure (matching API):**
- `id`: int
- `name`: String
- `icon`: String? (nullable)
- `isActive`: bool
- `displayOrder`: int

**Rationale:** The API returns category with numeric ID, nullable icon field, active status, and display order for proper sorting.

---

### 2. **RestaurantModel** (`lib/data/models/home/home_response_model.dart`)

**Previous Structure:**
- Limited fields with hardcoded types
- `rating` as double
- `costForTwo` as String

**Updated Structure (matching API):**

**Required Fields from API:**
- `id`: int
- `name`: String (from `restaurant_name`)
- `restaurantType`: String
- `fssaiLicenseNumber`: String
- `openingTime`: String
- `closingTime`: String
- `description`: String? (nullable)
- `costForTwo`: int? (nullable)
- `isActive`: bool
- `isOpen`: bool
- `averageRating`: String (API returns as string like "0.00")
- `verificationStatus`: String
- `createdAt`: String

**Optional Fields (for UI, may not be in API):**
- `coverImage`: String?
- `cuisines`: List<String>
- `deliveryTime`: String?
- `distance`: String?
- `offer`: String?
- `isPureVeg`: bool

**Helper Getter:**
- `rating` getter converts `averageRating` string to double

**Rationale:** The API returns comprehensive restaurant data including business details, operating hours, and verification status. Some UI-specific fields are optional as they may come from other endpoints.

---

### 3. **OfferModel** (`lib/data/models/home/home_response_model.dart`)

**Previous Structure:**
- `id`: String
- `title`: String
- `image`: String
- `description`: String

**Updated Structure (matching API):**
- `id`: int
- `title`: String
- `description`: String
- `imageUrl`: String (from `image_url`)
- `code`: String (offer code like "WEEKEND30")

**Rationale:** The API returns numeric IDs, uses `image_url` instead of `image`, and includes a promotional code field.

---

### 4. **RestaurantCardWidget** (`lib/presentation/home_dashboard/widgets/restaurant_card_widget.dart`)

**Changes:**
- Updated to handle nullable fields (`coverImage`, `offer`, `deliveryTime`, `distance`, `costForTwo`)
- Removed reference to non-existent `semanticLabel` field
- Used `restaurant.name` as semantic label for images
- Added null-aware operators (`?.`, `??`) for safe access
- Format `costForTwo` as "₹{amount} for two" when available

**Fixed Lint Errors:**
- ✅ Undefined getter 'semanticLabel'
- ✅ Null-aware access for 'isNotEmpty'
- ✅ String? to String type mismatches
- ✅ int? to String type mismatch

---

### 5. **HeroBannerWidget** (`lib/presentation/home_dashboard/widgets/hero_banner_widget.dart`)

**Changes:**
- Added `offers` parameter to accept `List<OfferModel>`
- Updated to use API offers when available, fallback to hardcoded banners
- Display offer code in a badge if available
- Map offer fields to banner display format:
  - `imageUrl` → banner image
  - `title` → banner title
  - `description` → banner subtitle
  - `code` → promotional code badge

---

### 6. **HomeDashboard** (`lib/presentation/home_dashboard/home_dashboard.dart`)

**Changes:**
- Updated to pass `_offers` to `HeroBannerWidget`
- Removed TODO comments as implementation is complete
- Cleaned up unnecessary import

---

## BLoC Architecture Review

### HomeBloc (`lib/logic/bloc/home/home_bloc.dart`)
✅ **Status:** Correctly implemented
- Properly handles `LoadHomeData` and `RefreshHomeData` events
- Stores token for subsequent requests
- Emits appropriate states (Loading, Loaded, Error)

### HomeRepository (`lib/data/repositories/home_repository.dart`)
✅ **Status:** Correctly implemented
- Uses ApiClient with proper authentication
- Calls `/customer/home` endpoint
- Returns typed `ApiResponse<HomeResponseModel>`

### HomeState (`lib/logic/bloc/home/home_state.dart`)
✅ **Status:** Correctly implemented
- Defines all necessary states
- `HomeLoaded` contains `HomeResponseModel`

### HomeEvent (`lib/logic/bloc/home/home_event.dart`)
✅ **Status:** Correctly implemented
- `LoadHomeData` accepts optional token
- `RefreshHomeData` for pull-to-refresh

---

## Data Flow

1. **Authentication:**
   - User authenticates via `AuthBloc`
   - `AuthAuthenticated` state contains access token

2. **Home Data Loading:**
   - `HomeDashboard` reads token from `AuthBloc`
   - Creates `HomeBloc` and triggers `LoadHomeData(token: token)`
   - `HomeBloc` calls `HomeRepository.getHomeData()`
   - Repository makes API call to `/customer/home`

3. **State Updates:**
   - On success: `HomeLoaded` with parsed data
   - On error: `HomeError` with message
   - UI updates via `BlocConsumer`

4. **Data Display:**
   - Categories → `CategoryChipsWidget`
   - Restaurants → `RestaurantCardWidget` (filtered by category)
   - Offers → `HeroBannerWidget`

---

## Testing Recommendations

### 1. **API Response Parsing**
Test with actual API response to ensure all fields are correctly parsed:
```dart
final json = {
  "categories": [{"id": 1, "name": "Starters", "icon": null, "is_active": true, "display_order": 1}],
  "restaurants": [...],
  "offers": [...]
};
final model = HomeResponseModel.fromJson(json);
```

### 2. **Null Safety**
Verify handling of nullable fields:
- Restaurant without `coverImage`
- Restaurant without `offer`
- Restaurant without `description`

### 3. **UI Display**
- Empty states (no restaurants, no offers)
- Category filtering
- Pull-to-refresh functionality

### 4. **Error Handling**
- Network errors
- Invalid token (403)
- Malformed responses

---

## Known Limitations

1. **Missing Restaurant Details:**
   The current API response doesn't include:
   - `cuisines` array
   - `deliveryTime`
   - `distance`
   - `coverImage`
   
   These may come from a separate restaurant details endpoint or need to be added to the home API.

2. **Category Icons:**
   The API returns `icon` field but it's currently null. The UI uses a generic "category" icon as fallback.

3. **Pagination:**
   The current implementation doesn't support pagination. The API may need to be updated to support `page` and `limit` parameters.

---

## Conclusion

✅ **All models are now aligned with the actual API response**
✅ **BLoC architecture is correctly implemented**
✅ **UI widgets handle nullable fields gracefully**
✅ **No compilation errors**
✅ **Code follows Flutter best practices**

The HomeDashboard is ready for integration testing with the live API endpoint.
