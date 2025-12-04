import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'amap_controller.dart';
import 'models.dart';

/// 地图创建完成回调
typedef MapCreatedCallback = void Function(AMapController controller);

/// 相机位置变化回调
typedef CameraPositionCallback = void Function(CameraPosition position);

/// 高德地图视图
class AMapView extends StatefulWidget {
  /// 初始相机位置
  final CameraPosition initialCameraPosition;

  /// 地图创建完成回调
  final MapCreatedCallback? onMapCreated;

  /// 相机开始移动回调
  final VoidCallback? onCameraMoveStart;

  /// 相机移动中回调
  final CameraPositionCallback? onCameraMove;

  /// 相机停止移动回调
  final CameraPositionCallback? onCameraIdle;

  /// 是否显示定位蓝点
  final bool myLocationEnabled;

  /// 是否显示缩放控件
  final bool zoomControlsEnabled;

  /// 是否显示指南针
  final bool compassEnabled;

  /// 是否显示比例尺
  final bool scaleControlsEnabled;

  /// 手势识别器
  final Set<Factory<OneSequenceGestureRecognizer>>? gestureRecognizers;

  const AMapView({
    super.key,
    required this.initialCameraPosition,
    this.onMapCreated,
    this.onCameraMoveStart,
    this.onCameraMove,
    this.onCameraIdle,
    this.myLocationEnabled = false,
    this.zoomControlsEnabled = true,
    this.compassEnabled = false,
    this.scaleControlsEnabled = true,
    this.gestureRecognizers,
  });

  @override
  State<AMapView> createState() => _AMapViewState();
}

class _AMapViewState extends State<AMapView> {
  static const String _viewType = 'com.yesxno.famap/mapview';

  @override
  Widget build(BuildContext context) {
    final creationParams = <String, dynamic>{
      'initialCameraPosition': widget.initialCameraPosition.toMap(),
      'myLocationEnabled': widget.myLocationEnabled,
      'zoomControlsEnabled': widget.zoomControlsEnabled,
      'compassEnabled': widget.compassEnabled,
      'scaleControlsEnabled': widget.scaleControlsEnabled,
    };

    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidView(
        viewType: _viewType,
        creationParams: creationParams,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _onPlatformViewCreated,
        gestureRecognizers: widget.gestureRecognizers,
      );
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      return UiKitView(
        viewType: _viewType,
        creationParams: creationParams,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _onPlatformViewCreated,
        gestureRecognizers: widget.gestureRecognizers,
      );
    }

    return Center(child: Text('$defaultTargetPlatform is not supported'));
  }

  void _onPlatformViewCreated(int viewId) {
    final controller = AMapController.init(viewId, _onCameraEvent);
    widget.onMapCreated?.call(controller);
  }

  void _onCameraEvent(String event, Map<dynamic, dynamic>? data) {
    switch (event) {
      case 'onCameraMoveStart':
        widget.onCameraMoveStart?.call();
        break;
      case 'onCameraMove':
        if (data != null) {
          widget.onCameraMove?.call(CameraPosition.fromMap(data));
        }
        break;
      case 'onCameraIdle':
        if (data != null) {
          widget.onCameraIdle?.call(CameraPosition.fromMap(data));
        }
        break;
    }
  }
}
