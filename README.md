# Famap

[![pub package](https://img.shields.io/pub/v/famap.svg)](https://pub.dev/packages/famap)
[![platform](https://img.shields.io/badge/platform-android%20%7C%20ios-green)](https://pub.dev/packages/famap)

[中文文档](./README_zh.md)

A Flutter plugin for AMap (Gaode Map), based on native iOS and Android SDKs.

## Features

- 🗺️ **Map Display** - Show native AMap using PlatformView
- 📍 **Location** - Get current location (one-time)
- 🔍 **Reverse Geocoding** - Get address and nearby POIs from coordinates
- 🎯 **Camera Control** - Move, zoom, rotate map view
- 📌 **POI Markers** - Display custom markers on map

## Platform Support

| Android | iOS |
|:-------:|:---:|
|    ✅   |  ✅  |

## Installation

```yaml
dependencies:
  famap: ^0.0.1
```

## Configuration

### Get AMap API Key

1. Visit [AMap Open Platform](https://lbs.amap.com/)
2. Register and login
3. Create a new application in console
4. Add Keys for Android and iOS separately

### Android

Add permissions and service in `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
    <!-- Location permissions -->
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    
    <!-- Network permissions -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
    
    <application>
        <!-- AMap Location Service -->
        <service android:name="com.amap.api.location.APSService" />
    </application>
</manifest>
```

### iOS

Add location permission descriptions in `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs access to your location to provide location services.</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>This app needs access to your location to provide location services.</string>
```

## Usage

### Initialize SDK

Initialize before using any features:

```dart
import 'package:famap/famap.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Famap.init(
    androidKey: 'YOUR_ANDROID_KEY',
    iosKey: 'YOUR_IOS_KEY',
  );
  
  runApp(MyApp());
}
```

### Display Map

```dart
AMapView(
  initialCameraPosition: CameraPosition(
    target: LatLng(39.909187, 116.397451), // Beijing
    zoom: 15.0,
  ),
  myLocationEnabled: true,
  zoomControlsEnabled: false,
  compassEnabled: false,
  scaleControlsEnabled: true,
  onMapCreated: (controller) {
    _mapController = controller;
  },
  onCameraIdle: (position) {
    print('Camera idle: ${position.target}');
  },
)
```

### Get Current Location

```dart
final location = await Famap.getLocation();
if (location != null) {
  print('Coordinates: ${location.latitude}, ${location.longitude}');
  print('Address: ${location.address}');
}
```

> **Note**: Request location permission before calling. We recommend using [permission_handler](https://pub.dev/packages/permission_handler).

### Move Camera

```dart
// Move to position
await _mapController.moveCamera(
  CameraPosition(
    target: LatLng(31.230416, 121.473701),
    zoom: 16.0,
  ),
  animated: true,
  duration: 300,
);

// Get current camera position
final position = await _mapController.getCameraPosition();

// Set zoom level
await _mapController.setZoom(18.0);
```

### Reverse Geocoding

```dart
final result = await Famap.reGeocode(LatLng(39.909187, 116.397451));
if (result != null) {
  print('Address: ${result.address}');
  print('City: ${result.city}');
  print('Nearby POIs: ${result.pois.length}');
  
  for (final poi in result.pois) {
    print('- ${poi.name} (${poi.distance}m)');
  }
}
```

### POI Markers

```dart
// Set POI markers
await _mapController.setPoiMarkers(
  [
    LatLng(39.909187, 116.397451),
    LatLng(39.910000, 116.398000),
  ],
  selectedIndex: 0,
);

// Clear all markers
await _mapController.clearPoiMarkers();
```

## API Reference

### Famap

| Method | Description |
|--------|-------------|
| `init({androidKey, iosKey})` | Initialize SDK |
| `getLocation()` | Get current location, returns `Location?` |
| `reGeocode(LatLng)` | Reverse geocoding, returns `ReGeocodeResult?` |

### AMapView

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `initialCameraPosition` | `CameraPosition` | required | Initial camera position |
| `onMapCreated` | `Function(AMapController)?` | - | Map created callback |
| `onCameraMoveStart` | `VoidCallback?` | - | Camera move start callback |
| `onCameraMove` | `Function(CameraPosition)?` | - | Camera moving callback |
| `onCameraIdle` | `Function(CameraPosition)?` | - | Camera idle callback |
| `myLocationEnabled` | `bool` | false | Show location blue dot |
| `zoomControlsEnabled` | `bool` | true | Show zoom controls |
| `compassEnabled` | `bool` | false | Show compass |
| `scaleControlsEnabled` | `bool` | true | Show scale |

### AMapController

| Method | Description |
|--------|-------------|
| `moveCamera(position, {animated, duration})` | Move camera |
| `getCameraPosition()` | Get current camera position |
| `setZoom(zoom, {animated})` | Set zoom level |
| `setPoiMarkers(positions, {selectedIndex})` | Set POI markers |
| `clearPoiMarkers()` | Clear POI markers |

### Data Models

#### LatLng

```dart
const LatLng(double latitude, double longitude)
```

#### CameraPosition

```dart
const CameraPosition({
  required LatLng target,
  double zoom = 10.0,
  double tilt = 0.0,
  double bearing = 0.0,
})
```

#### Location

```dart
class Location {
  final double latitude;
  final double longitude;
  final double accuracy;
  final String? address;
  final String? country;
  final String? province;
  final String? city;
  final String? district;
  
  LatLng get latLng;
}
```

#### ReGeocodeResult

```dart
class ReGeocodeResult {
  final String? address;
  final String? country;
  final String? province;
  final String? city;
  final String? district;
  final String? street;
  final String? streetNumber;
  final List<Poi> pois;
}
```

#### Poi

```dart
class Poi {
  final String id;
  final String name;
  final String? type;
  final String? address;
  final LatLng location;
  final int? distance; // meters
}
```

## Example

See [example](./example) directory for a complete sample app.

## SDK Versions

| Platform | SDK | Version |
|----------|-----|---------|
| Android | 3dmap-location-search | 10.1.600 |
| iOS | AMap3DMap-NO-IDFA | ~> 10.1 |
| iOS | AMapLocation-NO-IDFA | ~> 2.11 |
| iOS | AMapSearch-NO-IDFA | ~> 9.7 |

## License

MIT License. See [LICENSE](./LICENSE).

