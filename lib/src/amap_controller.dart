import 'package:flutter/services.dart';
import 'models.dart';

/// 相机事件回调类型
typedef CameraEventCallback = void Function(String event, Map<dynamic, dynamic>? data);

/// 高德地图控制器
class AMapController {
  final int _viewId;
  late final MethodChannel _channel;
  final CameraEventCallback? _onCameraEvent;

  AMapController._(this._viewId, this._onCameraEvent) {
    _channel = MethodChannel('famap/map_$_viewId');
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  /// 内部工厂方法，用于创建控制器
  static AMapController init(int viewId, CameraEventCallback? onCameraEvent) {
    return AMapController._(viewId, onCameraEvent);
  }

  Future<dynamic> _handleMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'onCameraMoveStart':
        _onCameraEvent?.call('onCameraMoveStart', null);
        break;
      case 'onCameraMove':
        _onCameraEvent?.call('onCameraMove', call.arguments as Map<dynamic, dynamic>?);
        break;
      case 'onCameraIdle':
        _onCameraEvent?.call('onCameraIdle', call.arguments as Map<dynamic, dynamic>?);
        break;
    }
  }

  /// 移动相机到指定位置
  Future<void> moveCamera(CameraPosition position, {bool animated = true, int duration = 250}) async {
    await _channel.invokeMethod('moveCamera', {'position': position.toMap(), 'animated': animated, 'duration': duration});
  }

  /// 获取当前相机位置
  Future<CameraPosition> getCameraPosition() async {
    final result = await _channel.invokeMethod('getCameraPosition');
    return CameraPosition.fromMap(result as Map<dynamic, dynamic>);
  }

  /// 设置缩放级别
  Future<void> setZoom(double zoom, {bool animated = true}) async {
    await _channel.invokeMethod('setZoom', {'zoom': zoom, 'animated': animated});
  }

  /// 设置 POI 标记点（带白色边框的黑圆点）
  ///
  /// [positions] POI 位置列表
  /// [selectedIndex] 当前选中的索引（可选，用于高亮显示）
  Future<void> setPoiMarkers(List<LatLng> positions, {int? selectedIndex}) async {
    await _channel.invokeMethod('setPoiMarkers', {
      'positions': positions.map((p) => p.toMap()).toList(),
      'selectedIndex': selectedIndex,
    });
  }

  /// 清除所有 POI 标记点
  Future<void> clearPoiMarkers() async {
    await _channel.invokeMethod('clearPoiMarkers');
  }
}
