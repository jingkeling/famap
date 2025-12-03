import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'famap_platform_interface.dart';

/// An implementation of [FamapPlatform] that uses method channels.
class MethodChannelFamap extends FamapPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('famap');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
