# 高德地图 SDK API 功能文档

本文档列出了高德地图 Android 和 iOS SDK 提供的所有 API 和能力，并标注了当前插件（famap）的实现状态。

## SDK 版本信息

- **Android SDK**: `com.amap.api:3dmap-location-search:10.1.600_loc6.5.1_sea9.7.4`
  - 3D 地图 SDK: 10.1.600
  - 定位 SDK: 6.5.1
  - 搜索 SDK: 9.7.4

- **iOS SDK**:
  - AMap3DMap-NO-IDFA: ~> 10.1
  - AMapLocation-NO-IDFA: ~> 2.11
  - AMapSearch-NO-IDFA: ~> 9.7

---

## 一、基础功能

### 1.1 SDK 初始化

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 初始化 SDK | `MapsInitializer.setApiKey()` | `AMapServices.shared().apiKey` | ✅ 已实现 | `Famap.init()` |
| 隐私合规设置 | `MapsInitializer.updatePrivacyShow()` | `MAMapView.updatePrivacyShow()` | ✅ 已实现 | 内部实现 |

---

## 二、定位服务 (Location)

### 2.1 基础定位

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 单次定位 | `AMapLocationClient.requestLocation()` | `AMapLocationManager.requestLocation()` | ✅ 已实现 | `Famap.getLocation()` |
| 连续定位 | `AMapLocationClient.startLocation()` | `AMapLocationManager.startUpdatingLocation()` | ❌ 未实现 | - |
| 停止定位 | `AMapLocationClient.stopLocation()` | `AMapLocationManager.stopUpdatingLocation()` | ❌ 未实现 | - |
| 销毁定位 | `AMapLocationClient.onDestroy()` | - | ❌ 未实现 | - |

### 2.2 定位配置

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 定位模式设置 | `AMapLocationClientOption.locationMode` | `AMapLocationManager.desiredAccuracy` | ⚠️ 部分实现 | 内部默认配置 |
| 定位超时设置 | `AMapLocationClientOption.httpTimeOut` | `AMapLocationManager.locationTimeout` | ⚠️ 部分实现 | 内部默认配置 |
| 是否需要地址 | `AMapLocationClientOption.isNeedAddress` | `requestLocation(withReGeocode:)` | ✅ 已实现 | 内部实现 |
| 定位间隔 | `AMapLocationClientOption.interval` | - | ❌ 未实现 | - |
| 定位缓存 | `AMapLocationClientOption.isLocationCacheEnable` | - | ❌ 未实现 | - |
| 传感器刷新 | `AMapLocationClientOption.isSensorEnable` | - | ❌ 未实现 | - |
| 单次定位 | `AMapLocationClientOption.isOnceLocation` | - | ✅ 已实现 | 内部实现 |
| 定位回调 | `AMapLocationClient.setLocationListener()` | `AMapLocationManager.requestLocation()` | ✅ 已实现 | 内部实现 |

### 2.3 地理围栏

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 添加地理围栏 | `AMapLocationClient.addGeoFenceAlert()` | `AMapLocationManager.add(forMonitoring:)` | ❌ 未实现 | - |
| 删除地理围栏 | `AMapLocationClient.removeGeoFenceAlert()` | `AMapLocationManager.remove(forMonitoring:)` | ❌ 未实现 | - |
| 清除所有围栏 | `AMapLocationClient.removeGeoFenceAlert()` | `AMapLocationManager.removeAllGeoFences()` | ❌ 未实现 | - |
| 围栏状态回调 | `AMapLocationClient.setGeoFenceListener()` | `AMapLocationManagerDelegate` | ❌ 未实现 | - |

---

## 三、地图显示 (Map View)

### 3.1 地图视图

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 创建地图视图 | `MapView` / `TextureMapView` | `MAMapView` | ✅ 已实现 | `AMapView` |
| 地图生命周期 | `onCreate()` / `onResume()` 等 | `viewWillAppear()` 等 | ✅ 已实现 | 内部实现 |
| 地图销毁 | `onDestroy()` | `deinit` | ✅ 已实现 | 内部实现 |

### 3.2 地图类型

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 标准地图 | `AMap.MAP_TYPE_NORMAL` | `MAMapType.standard` | ❌ 未实现 | - |
| 卫星地图 | `AMap.MAP_TYPE_SATELLITE` | `MAMapType.satellite` | ❌ 未实现 | - |
| 夜间地图 | `AMap.MAP_TYPE_NIGHT` | `MAMapType.standard` | ❌ 未实现 | - |
| 导航地图 | `AMap.MAP_TYPE_NAVI` | `MAMapType.standard` | ❌ 未实现 | - |
| 公交地图 | `AMap.MAP_TYPE_BUS` | `MAMapType.standard` | ❌ 未实现 | - |
| 自定义地图样式 | `AMap.setMapCustomEnable()` | `MAMapView.customMapStyleEnabled` | ❌ 未实现 | - |

### 3.3 地图控制

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 移动相机 | `AMap.animateCamera()` | `MAMapView.setCameraDegree()` | ✅ 已实现 | `AMapController.moveCamera()` |
| 获取相机位置 | `AMap.getCameraPosition()` | `MAMapView.cameraDegree` | ✅ 已实现 | `AMapController.getCameraPosition()` |
| 设置缩放级别 | `AMap.moveCamera()` | `MAMapView.setZoomLevel()` | ✅ 已实现 | `AMapController.setZoom()` |
| 获取缩放级别 | `AMap.getMaxZoomLevel()` | `MAMapView.zoomLevel` | ⚠️ 部分实现 | 通过 `getCameraPosition()` |
| 最小/最大缩放级别 | `AMap.setMinZoomLevel()` | `MAMapView.minZoomLevel` | ❌ 未实现 | - |
| 地图旋转 | `AMap.setMapOrientation()` | `MAMapView.rotationDegree` | ❌ 未实现 | - |
| 地图倾斜 | `AMap.setMapTilt()` | `MAMapView.cameraDegree` | ❌ 未实现 | - |
| 地图中心点 | `AMap.setMyLocationEnabled()` | `MAMapView.showsUserLocation` | ✅ 已实现 | `AMapView.myLocationEnabled` |

### 3.4 地图控件

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 缩放控件 | `UiSettings.setZoomControlsEnabled()` | `MAMapView.showsZoomControls` | ✅ 已实现 | `AMapView.zoomControlsEnabled` |
| 指南针 | `UiSettings.setCompassEnabled()` | `MAMapView.showsCompass` | ✅ 已实现 | `AMapView.compassEnabled` |
| 比例尺 | `UiSettings.setScaleControlsEnabled()` | `MAMapView.showsScale` | ✅ 已实现 | `AMapView.scaleControlsEnabled` |
| 定位按钮 | `UiSettings.setMyLocationButtonEnabled()` | `MAMapView.showsUserLocation` | ❌ 未实现 | - |
| 室内地图控件 | `UiSettings.setIndoorSwitchEnabled()` | `MAMapView.showsIndoorMap` | ❌ 未实现 | - |
| 地图 Logo | `UiSettings.setLogoPosition()` | `MAMapView.logoPosition` | ❌ 未实现 | - |

### 3.5 地图手势

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 平移手势 | `UiSettings.setScrollGesturesEnabled()` | `MAMapView.isScrollEnabled` | ❌ 未实现 | - |
| 缩放手势 | `UiSettings.setZoomGesturesEnabled()` | `MAMapView.isZoomEnabled` | ❌ 未实现 | - |
| 旋转手势 | `UiSettings.setRotateGesturesEnabled()` | `MAMapView.isRotateEnabled` | ❌ 未实现 | - |
| 倾斜手势 | `UiSettings.setTiltGesturesEnabled()` | `MAMapView.isRotateCameraEnabled` | ❌ 未实现 | - |
| 双击缩放手势 | `UiSettings.setZoomInByScreenCenter()` | - | ❌ 未实现 | - |

### 3.6 地图图层

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 交通路况图层 | `AMap.setTrafficEnabled()` | `MAMapView.isShowTraffic` | ❌ 未实现 | - |
| 建筑物图层 | `AMap.setBuildingsEnabled()` | `MAMapView.isShowsBuildings` | ❌ 未实现 | - |
| 3D 建筑物 | `AMap.set3DBuildingsEnabled()` | `MAMapView.isShowsBuildings` | ❌ 未实现 | - |
| 文字标签 | `AMap.setMapTextZIndex()` | `MAMapView.isShowsLabels` | ❌ 未实现 | - |
| 兴趣点 (POI) | `AMap.setMapPOIEnabled()` | `MAMapView.isShowsPOI` | ❌ 未实现 | - |
| 室内地图 | `AMap.setIndoorEnabled()` | `MAMapView.isShowsIndoorMap` | ❌ 未实现 | - |

### 3.7 地图事件

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 相机移动开始 | `AMap.setOnCameraChangeListener()` | `MAMapViewDelegate.mapView(_:didChangeUserTrackingMode:)` | ✅ 已实现 | `AMapView.onCameraMoveStart` |
| 相机移动中 | `AMap.setOnCameraChangeListener()` | `MAMapViewDelegate.mapView(_:regionDidChangeAnimated:)` | ✅ 已实现 | `AMapView.onCameraMove` |
| 相机移动结束 | `AMap.setOnCameraChangeListener()` | `MAMapViewDelegate.mapView(_:regionDidChangeAnimated:)` | ✅ 已实现 | `AMapView.onCameraIdle` |
| 地图点击 | `AMap.setOnMapClickListener()` | `MAMapViewDelegate.mapView(_:didSingleTappedAtCoordinate:)` | ❌ 未实现 | - |
| 地图长按 | `AMap.setOnMapLongClickListener()` | `MAMapViewDelegate.mapView(_:didLongPressedAtCoordinate:)` | ❌ 未实现 | - |
| 地图加载完成 | `AMap.setOnMapLoadedListener()` | `MAMapViewDelegate.mapViewDidFinishLoadingMap(_:)` | ❌ 未实现 | - |

---

## 四、搜索服务 (Search)

### 4.1 地理编码

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 地理编码（地址转坐标） | `GeocodeSearch.getFromLocationNameAsyn()` | `AMapGeocodeSearchRequest` | ❌ 未实现 | - |
| 逆地理编码（坐标转地址） | `GeocodeSearch.getFromLocationAsyn()` | `AMapReGeocodeSearchRequest` | ✅ 已实现 | `Famap.reGeocode()` |
| 批量逆地理编码 | `GeocodeSearch.getFromLocationAsyn()` | - | ❌ 未实现 | - |

### 4.2 POI 搜索

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 关键字搜索 | `PoiSearch.searchPOIAsyn()` | `AMapPOIKeywordsSearchRequest` | ✅ 已实现 | `Famap.searchPoiByKeyword()` |
| 周边搜索 | `PoiSearch.searchPOIAsyn()` | `AMapPOIAroundSearchRequest` | ✅ 已实现 | `Famap.searchPoiAround()` |
| 多边形搜索 | `PoiSearch.searchPOIAsyn()` | `AMapPOIPolygonSearchRequest` | ❌ 未实现 | - |
| ID 搜索 | `PoiSearch.searchPOIIdAsyn()` | `AMapPOIIDSearchRequest` | ❌ 未实现 | - |
| 输入提示 | `InputtipsSearch.requestInputtipsAsyn()` | `AMapInputTipsSearchRequest` | ✅ 已实现 | `Famap.searchInputTips()` |
| POI 详情 | `PoiSearch.searchPOIIdAsyn()` | `AMapPOIDetailSearchRequest` | ❌ 未实现 | - |

### 4.3 路径规划

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 驾车路径规划 | `RouteSearch.calculateDriveRouteAsyn()` | `AMapDrivingRouteSearchRequest` | ❌ 未实现 | - |
| 步行路径规划 | `RouteSearch.calculateWalkRouteAsyn()` | `AMapWalkingRouteSearchRequest` | ❌ 未实现 | - |
| 公交路径规划 | `RouteSearch.calculateBusRouteAsyn()` | `AMapTransitRouteSearchRequest` | ❌ 未实现 | - |
| 骑行路径规划 | `RouteSearch.calculateRideRouteAsyn()` | `AMapRidingRouteSearchRequest` | ❌ 未实现 | - |
| 货车路径规划 | `RouteSearch.calculateTruckRouteAsyn()` | - | ❌ 未实现 | - |
| 距离测量 | `DistanceSearch.calculateLineDistanceAsyn()` | `AMapDistanceSearchRequest` | ❌ 未实现 | - |

### 4.4 其他搜索

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 天气查询 | `WeatherSearch.searchWeatherAsyn()` | `AMapWeatherSearchRequest` | ❌ 未实现 | - |
| 行政区划查询 | `DistrictSearch.searchDistrictAsyn()` | `AMapDistrictSearchRequest` | ❌ 未实现 | - |
| 公交站点查询 | `BusStationSearch.searchBusStationAsyn()` | `AMapBusStopSearchRequest` | ❌ 未实现 | - |
| 公交线路查询 | `BusLineSearch.searchBusLineAsyn()` | `AMapBusLineSearchRequest` | ❌ 未实现 | - |
| 道路查询 | `RoadSearch.searchRoadAsyn()` | - | ❌ 未实现 | - |
| 云图搜索 | `CloudSearch.searchCloudSearchAsyn()` | - | ❌ 未实现 | - |

---

## 五、地图标注 (Overlays)

### 5.1 标记点 (Marker)

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 添加标记点 | `AMap.addMarker()` | `MAMapView.addAnnotation()` | ⚠️ 部分实现 | `AMapController.setPoiMarkers()` (仅 POI 标记) |
| 删除标记点 | `AMap.clear()` | `MAMapView.removeAnnotation()` | ⚠️ 部分实现 | `AMapController.clearPoiMarkers()` |
| 自定义标记图标 | `MarkerOptions.icon()` | `MAAnnotationView.image` | ❌ 未实现 | - |
| 标记点击事件 | `AMap.setOnMarkerClickListener()` | `MAMapViewDelegate.mapView(_:didSelect:)` | ❌ 未实现 | - |
| 标记拖拽 | `MarkerOptions.draggable()` | `MAAnnotationView.isDraggable` | ❌ 未实现 | - |
| 标记信息窗口 | `MarkerOptions.title()` | `MAAnnotationView.canShowCallout` | ❌ 未实现 | - |
| 标记动画 | `MarkerOptions.anchor()` | `MAAnnotationView.centerOffset` | ❌ 未实现 | - |

### 5.2 折线 (Polyline)

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 添加折线 | `AMap.addPolyline()` | `MAMapView.addOverlay()` | ❌ 未实现 | - |
| 删除折线 | `AMap.remove()` | `MAMapView.removeOverlay()` | ❌ 未实现 | - |
| 折线样式 | `PolylineOptions.color()` | `MAPolylineRenderer.strokeColor` | ❌ 未实现 | - |
| 折线宽度 | `PolylineOptions.width()` | `MAPolylineRenderer.lineWidth` | ❌ 未实现 | - |
| 虚线样式 | `PolylineOptions.setDottedLine()` | `MAPolylineRenderer.lineDashType` | ❌ 未实现 | - |
| 折线点击事件 | `AMap.setOnPolylineClickListener()` | `MAMapViewDelegate.mapView(_:didSelect:)` | ❌ 未实现 | - |

### 5.3 多边形 (Polygon)

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 添加多边形 | `AMap.addPolygon()` | `MAMapView.addOverlay()` | ❌ 未实现 | - |
| 删除多边形 | `AMap.remove()` | `MAMapView.removeOverlay()` | ❌ 未实现 | - |
| 多边形填充色 | `PolygonOptions.fillColor()` | `MAPolygonRenderer.fillColor` | ❌ 未实现 | - |
| 多边形边框 | `PolygonOptions.strokeColor()` | `MAPolygonRenderer.strokeColor` | ❌ 未实现 | - |
| 多边形点击事件 | `AMap.setOnPolygonClickListener()` | `MAMapViewDelegate.mapView(_:didSelect:)` | ❌ 未实现 | - |

### 5.4 圆形 (Circle)

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 添加圆形 | `AMap.addCircle()` | `MAMapView.addOverlay()` | ❌ 未实现 | - |
| 删除圆形 | `AMap.remove()` | `MAMapView.removeOverlay()` | ❌ 未实现 | - |
| 圆形填充色 | `CircleOptions.fillColor()` | `MACircleRenderer.fillColor` | ❌ 未实现 | - |
| 圆形边框 | `CircleOptions.strokeColor()` | `MACircleRenderer.strokeColor` | ❌ 未实现 | - |
| 圆形点击事件 | `AMap.setOnCircleClickListener()` | `MAMapViewDelegate.mapView(_:didSelect:)` | ❌ 未实现 | - |

### 5.5 其他标注

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 热力图 | `AMap.addHeatMap()` | `MAMapView.addHeatMap()` | ❌ 未实现 | - |
| 海量点 | `MultiPointOverlay` | `MAMultiPointOverlay` | ❌ 未实现 | - |
| 自定义图层 | `AMap.addTileOverlay()` | `MAMapView.addOverlay()` | ❌ 未实现 | - |
| 地面覆盖物 | `AMap.addGroundOverlay()` | `MAMapView.addOverlay()` | ❌ 未实现 | - |

---

## 六、导航服务 (Navigation)

### 6.1 导航功能

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 启动导航 | `AMapNavi.getInstance()` | `AMapNaviDriveManager.sharedInstance()` | ❌ 未实现 | - |
| 停止导航 | `AMapNavi.stopNavi()` | `AMapNaviDriveManager.stopNavi()` | ❌ 未实现 | - |
| 导航监听 | `AMapNavi.setAMapNaviListener()` | `AMapNaviDriveManagerDelegate` | ❌ 未实现 | - |
| 语音播报 | `TTSController` | `AMapNaviDriveManager.setTtsEngine()` | ❌ 未实现 | - |
| 电子眼提醒 | `AMapNavi.setAMapNaviListener()` | `AMapNaviDriveManagerDelegate` | ❌ 未实现 | - |
| 实时路况 | `AMapNavi.setTrafficInfo()` | `AMapNaviDriveManager.setTrafficInfo()` | ❌ 未实现 | - |

### 6.2 导航视图

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 导航视图 | `AMapNaviView` | `AMapNaviDriveView` | ❌ 未实现 | - |
| 导航配置 | `AMapNaviViewOptions` | `AMapNaviDriveViewOptions` | ❌ 未实现 | - |

---

## 七、离线地图 (Offline Map)

### 7.1 离线地图管理

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 下载离线地图 | `OfflineMapManager.downloadByCityName()` | `MAOfflineMap.downloadItem()` | ❌ 未实现 | - |
| 更新离线地图 | `OfflineMapManager.updateOfflineCity()` | `MAOfflineMap.updateItem()` | ❌ 未实现 | - |
| 删除离线地图 | `OfflineMapManager.remove()` | `MAOfflineMap.deleteItem()` | ❌ 未实现 | - |
| 查询离线地图 | `OfflineMapManager.getOfflineMapCityList()` | `MAOfflineMap.cities` | ❌ 未实现 | - |
| 离线地图监听 | `OfflineMapManager.setOfflineMapDownloadListener()` | `MAOfflineMapDelegate` | ❌ 未实现 | - |

---

## 八、其他功能

### 8.1 工具类

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 坐标转换 | `CoordinateConverter` | `MAMapView.convertCoordinate()` | ❌ 未实现 | - |
| 距离计算 | `AMapUtils.calculateLineDistance()` | `MAMapPoint.distance()` | ❌ 未实现 | - |
| 面积计算 | `AMapUtils.calculateArea()` | - | ❌ 未实现 | - |
| 判断点是否在多边形内 | `AMapUtils.isPointInPolygon()` | - | ❌ 未实现 | - |

### 8.2 室内地图

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 显示室内地图 | `AMap.setIndoorEnabled()` | `MAMapView.isShowsIndoorMap` | ❌ 未实现 | - |
| 楼层切换 | `IndoorBuildingController` | `MAMapView.currentIndoorFloor` | ❌ 未实现 | - |
| 室内地图监听 | `AMap.setOnIndoorBuildingActiveListener()` | `MAMapViewDelegate.mapView(_:didChangeActiveBuilding:)` | ❌ 未实现 | - |

### 8.3 3D 地图

| 功能 | Android API | iOS API | 插件实现状态 | 插件 API |
|------|------------|---------|------------|---------|
| 3D 建筑物 | `AMap.set3DBuildingsEnabled()` | `MAMapView.isShowsBuildings` | ❌ 未实现 | - |
| 3D 视角 | `AMap.setMapTilt()` | `MAMapView.cameraDegree` | ❌ 未实现 | - |

---

## 九、插件已实现功能总结

### ✅ 已实现的功能

1. **基础功能**
   - SDK 初始化 (`Famap.init()`)
   - 隐私合规设置

2. **定位服务**
   - 单次定位 (`Famap.getLocation()`)
   - 定位结果包含地址信息

3. **地图显示**
   - 地图视图 (`AMapView`)
   - 地图生命周期管理
   - 相机控制 (`AMapController.moveCamera()`, `getCameraPosition()`, `setZoom()`)
   - 基础控件（缩放、指南针、比例尺）
   - 定位蓝点显示
   - 相机事件回调

4. **搜索服务**
   - 逆地理编码 (`Famap.reGeocode()`)
   - 返回附近 POI 列表
   - POI 关键字搜索 (`Famap.searchPoiByKeyword()`)
   - POI 周边搜索 (`Famap.searchPoiAround()`)
   - 输入提示搜索 (`Famap.searchInputTips()`)

5. **地图标注**
   - POI 标记点 (`AMapController.setPoiMarkers()`, `clearPoiMarkers()`)

---

## 十、插件未实现功能总结

### ❌ 未实现的主要功能类别

1. **定位服务**
   - 连续定位
   - 地理围栏
   - 定位配置选项

2. **地图显示**
   - 地图类型切换（标准、卫星、夜间等）
   - 地图旋转、倾斜
   - 地图手势控制
   - 地图图层（交通、建筑物、POI 等）
   - 地图点击/长按事件

3. **搜索服务**
   - 地理编码（地址转坐标）
   - POI 多边形搜索
   - POI ID 搜索
   - POI 详情搜索
   - 路径规划（驾车、步行、公交、骑行）
   - 距离测量
   - 天气查询
   - 行政区划查询
   - 公交查询

4. **地图标注**
   - 自定义标记点（图标、信息窗口、拖拽等）
   - 折线绘制
   - 多边形绘制
   - 圆形绘制
   - 热力图
   - 海量点

5. **导航服务**
   - 实时导航
   - 语音播报
   - 导航视图

6. **离线地图**
   - 离线地图下载
   - 离线地图管理

7. **其他功能**
   - 坐标转换
   - 距离/面积计算
   - 室内地图
   - 3D 地图

---

## 十一、优先级建议

### 高优先级（常用功能）

1. **POI 搜索** - 关键字搜索、周边搜索
2. **地理编码** - 地址转坐标
3. **自定义标记点** - 支持自定义图标和信息窗口
4. **地图点击事件** - 点击地图获取坐标
5. **路径规划** - 驾车、步行路径规划

### 中优先级（增强功能）

1. **地图类型切换** - 标准、卫星地图
2. **折线/多边形绘制** - 路径展示、区域标记
3. **地图手势控制** - 禁用/启用特定手势
4. **交通路况图层** - 显示实时路况
5. **输入提示** - POI 搜索输入提示

### 低优先级（高级功能）

1. **导航服务** - 实时导航
2. **离线地图** - 离线地图管理
3. **地理围栏** - 区域监控
4. **热力图** - 数据可视化
5. **3D 地图** - 3D 建筑物展示

---

## 十二、实现统计

- **已实现**: 约 15 个核心功能
- **未实现**: 约 100+ 个功能
- **实现率**: 约 13%

---

## 更新日期

文档创建日期: 2024年
最后更新日期: 2024年

---

## 参考文档

- [高德地图 Android SDK 开发指南](https://lbs.amap.com/api/android-sdk/summary)
- [高德地图 iOS SDK 开发指南](https://lbs.amap.com/api/ios-sdk/summary)
- [高德地图 API 文档](https://lbs.amap.com/api)

