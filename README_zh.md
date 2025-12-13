# Famap

[![pub package](https://img.shields.io/pub/v/famap.svg)](https://pub.dev/packages/famap)
[![platform](https://img.shields.io/badge/platform-android%20%7C%20ios-green)](https://pub.dev/packages/famap)

[English](./README.md)

高德地图 Flutter 插件，基于高德原生 iOS 和 Android SDK 封装。

## 功能特性

- 🗺️ **地图显示** - 使用 PlatformView 展示原生高德地图
- 📍 **单次定位** - 获取当前位置信息
- 🔍 **逆地理编码** - 根据坐标获取地址和附近 POI
- 🎯 **相机控制** - 移动、缩放、旋转地图视角
- 📌 **POI 标记** - 在地图上显示自定义标记点

## 平台支持

| Android | iOS |
|:-------:|:---:|
|    ✅   |  ✅  |

## 安装

```yaml
dependencies:
  famap: ^0.0.1
```

## 配置

### 获取高德 API Key

1. 访问 [高德开放平台](https://lbs.amap.com/)
2. 注册并登录账号
3. 进入控制台，创建新应用
4. 为应用添加 Key（Android 和 iOS 需分别创建）

### Android 配置

在 `android/app/src/main/AndroidManifest.xml` 添加权限和服务：

```xml
<manifest>
    <!-- 定位权限 -->
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    
    <!-- 网络权限 -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
    <uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
    
    <application>
        <!-- 高德定位服务 -->
        <service android:name="com.amap.api.location.APSService" />
    </application>
</manifest>
```

### iOS 配置

在 `ios/Runner/Info.plist` 添加定位权限描述：

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>需要访问您的位置以提供定位服务</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>需要访问您的位置以提供定位服务</string>
```

## 使用

### 初始化 SDK

在使用任何功能前，需要先初始化：

```dart
import 'package:famap/famap.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. 设置隐私政策展示状态（必须在 init 之前调用）
  await Famap.updatePrivacyShow(hasShow: true, hasContain: true);
  
  // 2. 向用户展示隐私政策并获取同意
  final userAgreed = await showPrivacyDialog();
  
  // 3. 设置隐私政策同意状态（必须在 init 之前调用）
  if (userAgreed) {
    await Famap.updatePrivacyAgree(hasAgree: true);
  }
  
  // 4. 初始化 SDK（设置 API Key，必须在隐私合规设置之后）
  await Famap.init(
    androidKey: 'YOUR_ANDROID_KEY',
    iosKey: 'YOUR_IOS_KEY',
  );
  
  runApp(MyApp());
}
```

> **注意**: 从 0.0.7 版本开始，隐私合规 API 需要单独调用。在使用任何高德地图功能前，必须先设置隐私合规状态。

### 显示地图

```dart
AMapView(
  initialCameraPosition: CameraPosition(
    target: LatLng(39.909187, 116.397451), // 北京天安门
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
    print('相机停止: ${position.target}');
  },
)
```

### 请求当前位置

```dart
final location = await Famap.requestLocation();
if (location != null) {
  print('坐标: ${location.latitude}, ${location.longitude}');
  print('地址: ${location.address}');
}
```

> **注意**: 定位前需要先请求权限，推荐使用 [permission_handler](https://pub.dev/packages/permission_handler) 插件。

### 移动相机

```dart
// 移动到指定位置
await _mapController.moveCamera(
  CameraPosition(
    target: LatLng(31.230416, 121.473701),
    zoom: 16.0,
  ),
  animated: true,
  duration: 300,
);

// 获取当前相机位置
final position = await _mapController.getCameraPosition();

// 设置缩放级别
await _mapController.setZoom(18.0);
```

### 逆地理编码

```dart
final result = await Famap.reGeocode(LatLng(39.909187, 116.397451));
if (result != null) {
  print('地址: ${result.address}');
  print('城市: ${result.city}');
  print('附近 POI: ${result.pois.length} 个');
  
  for (final poi in result.pois) {
    print('- ${poi.name} (${poi.distance}m)');
  }
}
```

### POI 标记

```dart
// 设置 POI 标记（最多显示指定数量）
await _mapController.setPoiMarkers(
  [
    LatLng(39.909187, 116.397451),
    LatLng(39.910000, 116.398000),
  ],
  selectedIndex: 0, // 选中第一个
);

// 清除所有标记
await _mapController.clearPoiMarkers();
```

### POI 搜索

```dart
// 关键字搜索
final result = await Famap.searchPoiByKeyword(
  keyword: '餐厅',
  city: '北京',
  page: 1,
  pageSize: 20,
);
if (result != null) {
  print('找到 ${result.totalCount} 个结果');
  for (final poi in result.pois) {
    print('- ${poi.name}');
  }
}

// 周边搜索
final aroundResult = await Famap.searchPoiAround(
  keyword: '餐厅',
  location: LatLng(39.909187, 116.397451),
  radius: 1000, // 搜索半径 1000 米
  page: 1,
  pageSize: 20,
);

// 输入提示搜索（用于搜索框自动补全）
final tips = await Famap.searchInputTips(
  keyword: '天安',
  city: '北京',
);
for (final tip in tips) {
  print('- ${tip.name}');
}
```

## API 参考

### Famap

| 方法 | 说明 |
|------|------|
| `init({androidKey, iosKey})` | 初始化 SDK（只设置 API Key） |
| `updatePrivacyShow({hasShow, hasContain})` | 设置隐私政策展示状态（通常不需要调用） |
| `updatePrivacyAgree({hasAgree})` | 设置隐私政策同意状态 |
| `requestLocation()` | 请求当前位置（单次定位），返回 `Location?` |
| `reGeocode(LatLng)` | 逆地理编码，返回 `ReGeocodeResult?` |
| `searchPoiByKeyword({keyword, city, types, page, pageSize})` | POI 关键字搜索，返回 `PoiSearchResult?` |
| `searchPoiAround({keyword, location, radius, types, page, pageSize})` | POI 周边搜索，返回 `PoiSearchResult?` |
| `searchInputTips({keyword, city, types})` | 输入提示搜索，返回 `List<InputTip>` |

### AMapView

| 属性 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `initialCameraPosition` | `CameraPosition` | required | 初始相机位置 |
| `onMapCreated` | `Function(AMapController)?` | - | 地图创建完成回调 |
| `onCameraMoveStart` | `VoidCallback?` | - | 相机开始移动回调 |
| `onCameraMove` | `Function(CameraPosition)?` | - | 相机移动中回调 |
| `onCameraIdle` | `Function(CameraPosition)?` | - | 相机停止移动回调 |
| `myLocationEnabled` | `bool` | false | 显示定位蓝点 |
| `zoomControlsEnabled` | `bool` | true | 显示缩放控件 |
| `compassEnabled` | `bool` | false | 显示指南针 |
| `scaleControlsEnabled` | `bool` | true | 显示比例尺 |

### AMapController

| 方法 | 说明 |
|------|------|
| `moveCamera(position, {animated, duration})` | 移动相机 |
| `getCameraPosition()` | 获取当前相机位置 |
| `setZoom(zoom, {animated})` | 设置缩放级别 |
| `setPoiMarkers(positions, {selectedIndex})` | 设置 POI 标记 |
| `clearPoiMarkers()` | 清除 POI 标记 |

### 数据模型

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
  
  LatLng get latLng; // 便捷属性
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
  final int? distance; // 距离（米）
}
```

#### PoiSearchResult

```dart
class PoiSearchResult {
  final List<Poi> pois;
  final int totalCount;    // 总记录数
  final int pageCount;     // 总页数
  final int currentPage;   // 当前页码
}
```

#### InputTip

```dart
class InputTip {
  final String name;
  final String? address;
  final String? district;
  final String? adcode;
  final LatLng? location;
  final String? poiId;
}
```

## 示例

完整示例请参考 [example](./example) 目录。

## SDK 版本

| 平台 | SDK | 版本 |
|------|-----|------|
| Android | 3dmap-location-search | 10.1.600 |
| iOS | AMap3DMap-NO-IDFA | ~> 10.1 |
| iOS | AMapLocation-NO-IDFA | ~> 2.11 |
| iOS | AMapSearch-NO-IDFA | ~> 9.7 |

## License

MIT License. 详见 [LICENSE](./LICENSE)。
