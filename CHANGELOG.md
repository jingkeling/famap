[中文](./CHANGELOG_zh.md)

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
