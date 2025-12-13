[中文](./CHANGELOG_zh.md)

## 0.0.8

### 🗑️ Removed Features

* **Removed Location Blue Dot Display** - Removed `myLocationEnabled` parameter from `AMapView`:
  - The native location blue dot feature has been removed
  - Users can still use `Famap.requestLocation()` to get current location and manually control the map camera
  - This simplifies the API and reduces unnecessary features

* **Removed POI Marker APIs** - Removed POI marker management APIs:
  - **Removed: `AMapController.setPoiMarkers()`** - No longer available
  - **Removed: `AMapController.clearPoiMarkers()`** - No longer available
  - Native SDK marker APIs (`AMap.addMarker()`, `MAMapView.addAnnotation()`) remain available for direct use in native code

### 🔧 Technical Notes

* The removal of these features simplifies the plugin API
* Native SDK APIs are still accessible for advanced use cases
* Example code has been updated to remove auto-snap to nearest POI logic
* All changes maintain backward compatibility with core functionality

## 0.0.7

### ⚠️ Breaking Changes

* **Privacy Compliance API Changes** - Privacy compliance APIs are now exposed separately instead of being automatically called in `init()`:
  - **`Famap.init()`** - Now only sets the API Key, no longer automatically sets privacy compliance status
  - **New API: `Famap.updatePrivacyShow()`** - Set privacy policy display status (usually not needed)
  - **New API: `Famap.updatePrivacyAgree()`** - Set privacy policy agreement status

* **Location API Renamed** - To better reflect the asynchronous nature of native APIs:
  - **`Famap.getLocation()`** → **`Famap.requestLocation()`** (deprecated, kept for backward compatibility)

### ✨ New Features

* **Privacy Compliance APIs** - Added separate privacy compliance control APIs:
  ```dart
  // Set privacy policy display status (call before showing privacy policy)
  await Famap.updatePrivacyShow(
    hasShow: true,      // Whether privacy policy has been shown to user
    hasContain: true,   // Whether privacy policy contains AMap privacy statement
  );

  // Set privacy policy agreement status (call after user agrees)
  await Famap.updatePrivacyAgree(
    hasAgree: true,     // Whether user has agreed to privacy policy
  );
  ```

### 📝 Migration Guide

**Before (0.0.6 and earlier):**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Famap.init(androidKey: 'xxx', iosKey: 'xxx');
  runApp(MyApp());
}
```

**After (0.0.7):**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Set privacy policy display status (must be called before init)
  await Famap.updatePrivacyShow(hasShow: true, hasContain: true);
  
  // 2. Show privacy policy to user and get their agreement
  final userAgreed = await showPrivacyDialog();
  
  // 3. Set privacy policy agreement status (must be called before init)
  if (userAgreed) {
    await Famap.updatePrivacyAgree(hasAgree: true);
  }
  
  // 4. Initialize SDK (set API Key, must be called after privacy compliance setup)
  await Famap.init(androidKey: 'xxx', iosKey: 'xxx');
  
  runApp(MyApp());
}
```

### 🔧 Technical Notes

* Privacy compliance APIs follow AMap SDK naming conventions
* Both Android and iOS platforms are fully implemented
* Privacy compliance status must be set before using any AMap features
* This change ensures compliance with privacy regulations
* `requestLocation()` corresponds to native APIs:
  - Android: `AMapLocationClient.startLocation()` (single shot, async callback)
  - iOS: `AMapLocationManager.requestLocation()` (single shot, async closure)

## 0.0.6

### ✨ New Features

* **POI Search APIs** - Added comprehensive POI (Point of Interest) search functionality:
  - `Famap.searchPoiByKeyword()` - Search POIs by keyword within a city
  - `Famap.searchPoiAround()` - Search POIs around a location with radius
  - `Famap.searchInputTips()` - Get input suggestions for search autocomplete

* **New Data Models**:
  - `PoiSearchResult` - Contains POI list and pagination information (totalCount, pageCount, currentPage)
  - `InputTip` - Input suggestion model with name, address, district, location, and POI ID

### 📝 API Details

#### POI Keyword Search
```dart
Future<PoiSearchResult?> searchPoiByKeyword({
  required String keyword,
  String? city,
  String? types,
  int page = 1,
  int pageSize = 20,
})
```

#### POI Around Search
```dart
Future<PoiSearchResult?> searchPoiAround({
  String? keyword,
  required LatLng location,
  int radius = 3000,
  String? types,
  int page = 1,
  int pageSize = 20,
})
```

#### Input Tips Search
```dart
Future<List<InputTip>> searchInputTips({
  required String keyword,
  String? city,
  String? types,
})
```

### 🔧 Technical Notes

* Both Android and iOS platforms are fully implemented
* Android uses `PoiSearch.SearchBound` for radius-based search
* iOS uses direct `radius` property on `AMapPOIAroundSearchRequest`
* All APIs support pagination and filtering by POI types

### 🔄 API Changes

* **`Famap.reGeocode()`** - Enhanced reverse geocoding interface:
  - Improved address field parsing and data structure
  - Better POI list handling in reverse geocoding results
  - More complete address information returned

## 0.0.2

* Add complete address fields to `Location` and `ReGeocodeResult`:
  - `adcode` - Administrative division code
  - `citycode` - City code
  - `township` - Township/Street name
  - `towncode` - Township code
  - `building` - Building name
  - `neighborhood` - Neighborhood name
  - `street` / `streetNumber` - Street info (for Location)

## 0.0.1

* 🎉 Initial release
* Map display - Native AMap using PlatformView
* Location - Get current coordinates and address
* Reverse geocoding - Get detailed address and nearby POIs from coordinates
* Camera control - Move, zoom, rotate map view
* POI markers - Display custom markers on map
* Camera events - Listen to camera move start, moving, idle events
