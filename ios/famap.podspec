#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint famap.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'famap'
  s.version          = '0.0.1'
  s.summary          = 'A Flutter plugin for AMap (高德地图).'
  s.description      = <<-DESC
A Flutter plugin that provides AMap (高德地图) functionality including location and map view.
                       DESC
  s.homepage         = 'http://example.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'

  # 高德地图 3D SDK (无 IDFA)
  s.dependency 'AMap3DMap-NO-IDFA', '~> 10.1'
  # 高德定位 SDK (无 IDFA)
  s.dependency 'AMapLocation-NO-IDFA', '~> 2.11'
  # 高德搜索 SDK (逆地理编码、POI搜索等)
  s.dependency 'AMapSearch-NO-IDFA', '~> 9.7'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  # Privacy manifest
  s.resource_bundles = {'famap_privacy' => ['Resources/PrivacyInfo.xcprivacy']}
end
