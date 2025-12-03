import 'package:flutter_test/flutter_test.dart';
import 'package:famap/famap.dart';
import 'package:famap/famap_platform_interface.dart';
import 'package:famap/famap_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFamapPlatform
    with MockPlatformInterfaceMixin
    implements FamapPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final FamapPlatform initialPlatform = FamapPlatform.instance;

  test('$MethodChannelFamap is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelFamap>());
  });

  test('getPlatformVersion', () async {
    Famap famapPlugin = Famap();
    MockFamapPlatform fakePlatform = MockFamapPlatform();
    FamapPlatform.instance = fakePlatform;

    expect(await famapPlugin.getPlatformVersion(), '42');
  });
}
