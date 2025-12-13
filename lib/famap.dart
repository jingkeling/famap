library famap;

export 'src/models.dart';
export 'src/amap_view.dart';
export 'src/amap_controller.dart';

import 'famap_platform_interface.dart';
import 'src/models.dart';

/// 高德地图 Flutter 插件
class Famap {
  /// 初始化高德地图 SDK
  ///
  /// [androidKey] Android 平台的 API Key
  /// [iosKey] iOS 平台的 API Key
  ///
  /// 注意：初始化后需要调用 [updatePrivacyShow] 和 [updatePrivacyAgree] 来设置隐私合规状态
  static Future<void> init({required String androidKey, required String iosKey}) {
    return FamapPlatform.instance.init(androidKey: androidKey, iosKey: iosKey);
  }

  /// 设置隐私政策展示状态
  ///
  /// **注意：通常不需要调用此方法。** 如果客户端已有持久化状态判断是否展示过隐私政策，
  /// 只需在应用启动时根据该状态调用 [updatePrivacyAgree] 即可。
  ///
  /// [hasShow] 是否已向用户展示隐私政策
  /// [hasContain] 隐私政策中是否包含高德地图隐私说明
  static Future<void> updatePrivacyShow({required bool hasShow, required bool hasContain}) {
    return FamapPlatform.instance.updatePrivacyShow(hasShow: hasShow, hasContain: hasContain);
  }

  /// 设置隐私政策同意状态
  ///
  /// 在用户同意隐私政策后调用此方法
  ///
  /// [hasAgree] 用户是否同意隐私政策
  static Future<void> updatePrivacyAgree({required bool hasAgree}) {
    return FamapPlatform.instance.updatePrivacyAgree(hasAgree: hasAgree);
  }

  /// 请求当前位置（单次定位）
  ///
  /// 异步请求一次定位，返回 [Location] 对象，包含经纬度、精度、地址等信息。
  /// 如果定位失败返回 null。
  ///
  /// 原生实现：
  /// - Android: `AMapLocationClient.startLocation()` (单次定位，通过回调返回)
  /// - iOS: `AMapLocationManager.requestLocation()` (单次定位，通过闭包返回)
  ///
  /// 使用示例：
  /// ```dart
  /// final location = await Famap.requestLocation();
  /// if (location != null) {
  ///   print('坐标: ${location.latitude}, ${location.longitude}');
  /// }
  /// ```
  static Future<Location?> requestLocation() {
    return FamapPlatform.instance.getLocation();
  }

  /// @deprecated 使用 [requestLocation] 代替
  @Deprecated('使用 requestLocation() 代替')
  static Future<Location?> getLocation() {
    return requestLocation();
  }

  /// 逆地理编码
  ///
  /// 根据经纬度获取地址信息和附近 POI
  /// [location] 要查询的经纬度
  /// 返回 [ReGeocodeResult] 对象，包含地址和附近 POI 列表
  static Future<ReGeocodeResult?> reGeocode(LatLng location) {
    return FamapPlatform.instance.reGeocode(location);
  }

  /// POI 关键字搜索
  ///
  /// [keyword] 搜索关键字
  /// [city] 城市名称或城市编码（可选）
  /// [types] POI 类型（可选）
  /// [page] 页码，从1开始
  /// [pageSize] 每页记录数，最大50
  /// 返回 [PoiSearchResult] 对象，包含 POI 列表和分页信息
  static Future<PoiSearchResult?> searchPoiByKeyword({
    required String keyword,
    String? city,
    String? types,
    int page = 1,
    int pageSize = 20,
  }) {
    return FamapPlatform.instance.searchPoiByKeyword(keyword: keyword, city: city, types: types, page: page, pageSize: pageSize);
  }

  /// POI 周边搜索
  ///
  /// [keyword] 搜索关键字（可选）
  /// [location] 中心点坐标
  /// [radius] 搜索半径（米），最大50000
  /// [types] POI 类型（可选）
  /// [page] 页码，从1开始
  /// [pageSize] 每页记录数，最大50
  /// 返回 [PoiSearchResult] 对象，包含 POI 列表和分页信息
  static Future<PoiSearchResult?> searchPoiAround({
    String? keyword,
    required LatLng location,
    int radius = 3000,
    String? types,
    int page = 1,
    int pageSize = 20,
  }) {
    return FamapPlatform.instance.searchPoiAround(
      keyword: keyword,
      location: location,
      radius: radius,
      types: types,
      page: page,
      pageSize: pageSize,
    );
  }

  /// 输入提示搜索
  ///
  /// [keyword] 搜索关键字
  /// [city] 城市名称或城市编码（可选）
  /// [types] POI 类型（可选）
  /// 返回 [InputTip] 列表，用于搜索输入提示
  static Future<List<InputTip>> searchInputTips({required String keyword, String? city, String? types}) {
    return FamapPlatform.instance.searchInputTips(keyword: keyword, city: city, types: types);
  }
}
