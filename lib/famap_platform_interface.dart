import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'famap_method_channel.dart';

abstract class FamapPlatform extends PlatformInterface {
  /// Constructs a FamapPlatform.
  FamapPlatform() : super(token: _token);

  static final Object _token = Object();

  static FamapPlatform _instance = MethodChannelFamap();

  /// The default instance of [FamapPlatform] to use.
  ///
  /// Defaults to [MethodChannelFamap].
  static FamapPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FamapPlatform] when
  /// they register themselves.
  static set instance(FamapPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
