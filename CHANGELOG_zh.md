[English](./CHANGELOG.md)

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
