import 'dart:io';

import 'package:flutter/services.dart';

import 'famap_platform_interface.dart';
import 'src/models.dart';

/// 使用 MethodChannel 实现的 [FamapPlatform]
class MethodChannelFamap extends FamapPlatform {
  final methodChannel = const MethodChannel('famap');

  @override
  Future<void> init({required String androidKey, required String iosKey}) async {
    final key = Platform.isAndroid ? androidKey : iosKey;
    await methodChannel.invokeMethod('init', {'key': key});
  }

  @override
  Future<Location?> getLocation() async {
    final result = await methodChannel.invokeMethod<Map<dynamic, dynamic>>('getLocation');
    if (result == null) return null;
    return Location.fromMap(result);
  }

  @override
  Future<ReGeocodeResult?> reGeocode(LatLng location) async {
    final result = await methodChannel.invokeMethod<Map<dynamic, dynamic>>('reGeocode', {
      'latitude': location.latitude,
      'longitude': location.longitude,
    });
    if (result == null) return null;
    return ReGeocodeResult.fromMap(result);
  }
}
