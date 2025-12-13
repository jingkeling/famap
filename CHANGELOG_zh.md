[English](./CHANGELOG.md)

## 0.0.8

### 🗑️ 移除功能

* **移除定位蓝点显示** - 从 `AMapView` 中移除了 `myLocationEnabled` 参数：
  - 原生定位蓝点功能已移除
  - 用户仍可使用 `Famap.requestLocation()` 获取当前位置并手动控制地图相机
  - 简化了 API，移除了不必要的功能

* **移除 POI 标记点 API** - 移除了 POI 标记点管理 API：
  - **已移除: `AMapController.setPoiMarkers()`** - 不再可用
  - **已移除: `AMapController.clearPoiMarkers()`** - 不再可用
  - 原生 SDK 标记 API（`AMap.addMarker()`, `MAMapView.addAnnotation()`）仍可在原生代码中直接使用

### 🔧 技术说明

* 移除这些功能简化了插件 API
* 原生 SDK API 仍可用于高级用例
* 示例代码已更新，移除了自动吸附到最近 POI 的逻辑
* 所有更改都保持与核心功能的向后兼容性

## 0.0.7

### ⚠️ 破坏性变更

* **隐私合规 API 变更** - 隐私合规 API 现在单独暴露，不再在 `init()` 中自动调用：
  - **`Famap.init()`** - 现在只设置 API Key，不再自动设置隐私合规状态
  - **新增 API: `Famap.updatePrivacyShow()`** - 设置隐私政策展示状态（通常不需要调用）
  - **新增 API: `Famap.updatePrivacyAgree()`** - 设置隐私政策同意状态

* **定位 API 重命名** - 为了更准确地反映原生 API 的异步特性：
  - **`Famap.getLocation()`** → **`Famap.requestLocation()`** （已废弃，保留向后兼容）

### ✨ 新功能

* **隐私合规 API** - 新增独立的隐私合规控制 API：
  ```dart
  // 设置隐私政策展示状态（在展示隐私政策前调用）
  await Famap.updatePrivacyShow(
    hasShow: true,      // 是否已向用户展示隐私政策
    hasContain: true,   // 隐私政策中是否包含高德地图隐私说明
  );

  // 设置隐私政策同意状态（在用户同意后调用）
  await Famap.updatePrivacyAgree(
    hasAgree: true,     // 用户是否同意隐私政策
  );
  ```

### 📝 迁移指南

**之前（0.0.6 及更早版本）：**
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Famap.init(androidKey: 'xxx', iosKey: 'xxx');
  runApp(MyApp());
}
```

**现在（0.0.7）：**
```dart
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
  await Famap.init(androidKey: 'xxx', iosKey: 'xxx');
  
  runApp(MyApp());
}
```

### 🔧 技术说明

* 隐私合规 API 命名与高德 SDK 保持一致
* Android 和 iOS 平台均已完整实现
* 在使用任何高德地图功能前，必须先设置隐私合规状态
* 此变更确保符合隐私合规要求
* `requestLocation()` 对应原生 API：
  - Android: `AMapLocationClient.startLocation()` (单次定位，异步回调)
  - iOS: `AMapLocationManager.requestLocation()` (单次定位，异步闭包)

## 0.0.6

### ✨ 新功能

* **POI 搜索 API** - 新增完整的 POI（兴趣点）搜索功能：
  - `Famap.searchPoiByKeyword()` - 根据关键字在城市范围内搜索 POI
  - `Famap.searchPoiAround()` - 根据位置和半径搜索周边 POI
  - `Famap.searchInputTips()` - 获取搜索输入提示（用于搜索框自动补全）

* **新增数据模型**：
  - `PoiSearchResult` - POI 搜索结果，包含 POI 列表和分页信息（totalCount、pageCount、currentPage）
  - `InputTip` - 输入提示模型，包含名称、地址、行政区、位置和 POI ID

### 📝 API 详情

#### POI 关键字搜索
```dart
Future<PoiSearchResult?> searchPoiByKeyword({
  required String keyword,  // 搜索关键字（必填）
  String? city,              // 城市名称或城市编码（可选）
  String? types,            // POI 类型（可选）
  int page = 1,              // 页码，从1开始
  int pageSize = 20,         // 每页记录数，最大50
})
```

#### POI 周边搜索
```dart
Future<PoiSearchResult?> searchPoiAround({
  String? keyword,           // 搜索关键字（可选）
  required LatLng location,  // 中心点坐标（必填）
  int radius = 3000,         // 搜索半径（米），最大50000
  String? types,             // POI 类型（可选）
  int page = 1,              // 页码，从1开始
  int pageSize = 20,         // 每页记录数，最大50
})
```

#### 输入提示搜索
```dart
Future<List<InputTip>> searchInputTips({
  required String keyword,   // 搜索关键字（必填）
  String? city,              // 城市名称或城市编码（可选）
  String? types,             // POI 类型（可选）
})
```

### 🔧 技术说明

* Android 和 iOS 平台均已完整实现
* Android 使用 `PoiSearch.SearchBound` 设置搜索半径
* iOS 直接在 `AMapPOIAroundSearchRequest` 上设置 `radius` 属性
* 所有 API 均支持分页和按 POI 类型筛选

### 🔄 API 变更

* **`Famap.reGeocode()`** - 逆地理编码接口优化：
  - 改进了地址字段解析和数据结构
  - 优化了逆地理编码结果中的 POI 列表处理
  - 返回更完整的地址信息

### 📊 实现统计

* **新增 API**: 3 个（关键字搜索、周边搜索、输入提示）
* **新增数据模型**: 2 个（PoiSearchResult、InputTip）
* **API 优化**: 1 个（逆地理编码接口）
* **平台支持**: Android ✅ iOS ✅

## 0.0.2

* `Location` 和 `ReGeocodeResult` 新增完整地址字段：
  - `adcode` - 行政区编码
  - `citycode` - 城市编码
  - `township` - 乡镇/街道名称
  - `towncode` - 乡镇编码
  - `building` - 建筑物名称
  - `neighborhood` - 社区名称
  - `street` / `streetNumber` - 街道信息（Location）

## 0.0.1

* 🎉 首次发布
* 地图显示 - 基于 PlatformView 展示原生高德地图
* 单次定位 - 获取当前位置坐标和地址信息
* 逆地理编码 - 根据坐标获取详细地址和附近 POI
* 相机控制 - 移动、缩放、旋转地图视角
* POI 标记 - 在地图上显示自定义标记点
* 相机事件 - 监听相机移动开始、移动中、停止事件
