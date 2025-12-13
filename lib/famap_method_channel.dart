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
  Future<void> updatePrivacyShow({required bool hasShow, required bool hasContain}) async {
    await methodChannel.invokeMethod('updatePrivacyShow', {'hasShow': hasShow, 'hasContain': hasContain});
  }

  @override
  Future<void> updatePrivacyAgree({required bool hasAgree}) async {
    await methodChannel.invokeMethod('updatePrivacyAgree', {'hasAgree': hasAgree});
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

  @override
  Future<PoiSearchResult?> searchPoiByKeyword({
    required String keyword,
    String? city,
    String? types,
    int page = 1,
    int pageSize = 20,
  }) async {
    final result = await methodChannel.invokeMethod<Map<dynamic, dynamic>>('searchPoiByKeyword', {
      'keyword': keyword,
      'city': city,
      'types': types,
      'page': page,
      'pageSize': pageSize,
    });
    if (result == null) return null;
    return PoiSearchResult.fromMap(result);
  }

  @override
  Future<PoiSearchResult?> searchPoiAround({
    String? keyword,
    required LatLng location,
    int radius = 3000,
    String? types,
    int page = 1,
    int pageSize = 20,
  }) async {
    final result = await methodChannel.invokeMethod<Map<dynamic, dynamic>>('searchPoiAround', {
      'keyword': keyword,
      'latitude': location.latitude,
      'longitude': location.longitude,
      'radius': radius,
      'types': types,
      'page': page,
      'pageSize': pageSize,
    });
    if (result == null) return null;
    return PoiSearchResult.fromMap(result);
  }

  @override
  Future<List<InputTip>> searchInputTips({required String keyword, String? city, String? types}) async {
    final result = await methodChannel.invokeMethod<List<dynamic>>('searchInputTips', {
      'keyword': keyword,
      'city': city,
      'types': types,
    });
    if (result == null) return [];
    return result.map((e) => InputTip.fromMap(e as Map<dynamic, dynamic>)).toList();
  }
}
