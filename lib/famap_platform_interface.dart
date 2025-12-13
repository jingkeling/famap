import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'famap_method_channel.dart';
import 'src/models.dart';

abstract class FamapPlatform extends PlatformInterface {
  FamapPlatform() : super(token: _token);

  static final Object _token = Object();

  static FamapPlatform _instance = MethodChannelFamap();

  static FamapPlatform get instance => _instance;

  static set instance(FamapPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// 初始化高德地图 SDK
  Future<void> init({required String androidKey, required String iosKey}) {
    throw UnimplementedError('init() has not been implemented.');
  }

  /// 设置隐私政策展示状态
  ///
  /// [hasShow] 是否已向用户展示隐私政策
  /// [hasContain] 隐私政策中是否包含高德地图隐私说明
  Future<void> updatePrivacyShow({required bool hasShow, required bool hasContain}) {
    throw UnimplementedError('updatePrivacyShow() has not been implemented.');
  }

  /// 设置隐私政策同意状态
  ///
  /// [hasAgree] 用户是否同意隐私政策
  Future<void> updatePrivacyAgree({required bool hasAgree}) {
    throw UnimplementedError('updatePrivacyAgree() has not been implemented.');
  }

  /// 请求当前位置（单次定位）
  Future<Location?> getLocation() {
    throw UnimplementedError('getLocation() has not been implemented.');
  }

  /// 逆地理编码
  Future<ReGeocodeResult?> reGeocode(LatLng location) {
    throw UnimplementedError('reGeocode() has not been implemented.');
  }

  /// POI 关键字搜索
  ///
  /// [keyword] 搜索关键字
  /// [city] 城市名称或城市编码（可选）
  /// [types] POI 类型（可选）
  /// [page] 页码，从1开始
  /// [pageSize] 每页记录数，最大50
  Future<PoiSearchResult?> searchPoiByKeyword({
    required String keyword,
    String? city,
    String? types,
    int page = 1,
    int pageSize = 20,
  }) {
    throw UnimplementedError('searchPoiByKeyword() has not been implemented.');
  }

  /// POI 周边搜索
  ///
  /// [keyword] 搜索关键字（可选）
  /// [location] 中心点坐标
  /// [radius] 搜索半径（米），最大50000
  /// [types] POI 类型（可选）
  /// [page] 页码，从1开始
  /// [pageSize] 每页记录数，最大50
  Future<PoiSearchResult?> searchPoiAround({
    String? keyword,
    required LatLng location,
    int radius = 3000,
    String? types,
    int page = 1,
    int pageSize = 20,
  }) {
    throw UnimplementedError('searchPoiAround() has not been implemented.');
  }

  /// 输入提示搜索
  ///
  /// [keyword] 搜索关键字
  /// [city] 城市名称或城市编码（可选）
  /// [types] POI 类型（可选）
  Future<List<InputTip>> searchInputTips({required String keyword, String? city, String? types}) {
    throw UnimplementedError('searchInputTips() has not been implemented.');
  }
}
