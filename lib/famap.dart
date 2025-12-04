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
  static Future<void> init({required String androidKey, required String iosKey}) {
    return FamapPlatform.instance.init(androidKey: androidKey, iosKey: iosKey);
  }

  /// 获取当前定位（单次定位）
  ///
  /// 返回 [Location] 对象，包含经纬度、精度、地址等信息
  /// 如果定位失败返回 null
  static Future<Location?> getLocation() {
    return FamapPlatform.instance.getLocation();
  }

  /// 逆地理编码
  ///
  /// 根据经纬度获取地址信息和附近 POI
  /// [location] 要查询的经纬度
  /// 返回 [ReGeocodeResult] 对象，包含地址和附近 POI 列表
  static Future<ReGeocodeResult?> reGeocode(LatLng location) {
    return FamapPlatform.instance.reGeocode(location);
  }
}
