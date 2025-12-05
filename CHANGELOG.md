[中文](./CHANGELOG_zh.md)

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
