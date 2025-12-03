
import 'famap_platform_interface.dart';

class Famap {
  Future<String?> getPlatformVersion() {
    return FamapPlatform.instance.getPlatformVersion();
  }
}
