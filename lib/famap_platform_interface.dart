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

  /// 获取当前定位
  Future<Location?> getLocation() {
    throw UnimplementedError('getLocation() has not been implemented.');
  }

  /// 逆地理编码
  Future<ReGeocodeResult?> reGeocode(LatLng location) {
    throw UnimplementedError('reGeocode() has not been implemented.');
  }
}
