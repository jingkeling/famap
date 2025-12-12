import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:famap/famap.dart';
import 'package:permission_handler/permission_handler.dart';
import 'search_address_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化高德地图 SDK
  await Famap.init(androidKey: '796bf8126b1109a53801c75b574cd4d7', iosKey: '9ba804655b58f36685d9610076e0b6fc');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Famap Example',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue), useMaterial3: true),
      home: const MapPage(),
    );
  }
}

// 北京天安门坐标
const _initialPosition = CameraPosition(target: LatLng(39.909187, 116.397451), zoom: 15.0);

class MapPage extends HookWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context) {
    // 状态
    final mapController = useRef<AMapController?>(null);
    final selectedLocation = useState<LatLng?>(null);
    final reGeocodeResult = useState<ReGeocodeResult?>(null);
    final selectedPoi = useState<Poi?>(null);
    final isLocating = useState(false);
    final isMoving = useState(false);
    final isSearching = useState(false);
    final isSnapping = useRef(false);

    // 更新地图上的 POI 标记
    void updatePoiMarkers() {
      final pois = reGeocodeResult.value?.pois ?? [];
      if (pois.isEmpty) {
        mapController.value?.clearPoiMarkers();
        return;
      }

      // POI 已按距离排序，取前 4 个
      final displayPois = pois.take(4).toList();
      final selectedIndex = selectedPoi.value != null ? displayPois.indexWhere((p) => p.id == selectedPoi.value!.id) : 0;

      mapController.value?.setPoiMarkers(
        displayPois.map((p) => p.location).toList(),
        selectedIndex: selectedIndex >= 0 ? selectedIndex : 0,
      );
    }

    // 吸附到指定 POI
    Future<void> snapToPoi(Poi poi, double zoom) async {
      selectedPoi.value = poi;
      selectedLocation.value = poi.location;

      // 设置吸附标志，防止 onCameraIdle 再次触发查询
      isSnapping.value = true;

      // 移动地图到 POI 坐标，保留当前缩放级别
      await mapController.value?.moveCamera(CameraPosition(target: poi.location, zoom: zoom), animated: true, duration: 200);

      // 更新 POI 标记
      updatePoiMarkers();
    }

    // 逆地理编码
    Future<void> doReGeocode(LatLng location, double currentZoom) async {
      isSearching.value = true;

      try {
        final result = await Famap.reGeocode(location);
        if (result != null) {
          debugPrint('POI count: ${result.pois.length}');
          // 按距离排序
          final sortedPois = List<Poi>.from(result.pois)..sort((a, b) => (a.distance ?? 999999).compareTo(b.distance ?? 999999));

          reGeocodeResult.value = ReGeocodeResult(
            address: result.address,
            country: result.country,
            province: result.province,
            city: result.city,
            district: result.district,
            adcode: result.adcode,
            citycode: result.citycode,
            street: result.street,
            streetNumber: result.streetNumber,
            township: result.township,
            towncode: result.towncode,
            building: result.building,
            neighborhood: result.neighborhood,
            pois: sortedPois,
          );

          // 吸附到最近的 POI（排序后第一个就是最近的），保留当前缩放级别
          if (sortedPois.isNotEmpty) {
            await snapToPoi(sortedPois.first, currentZoom);
          }
        }
      } catch (e) {
        debugPrint('ReGeocode error: $e');
      } finally {
        isSearching.value = false;
      }
    }

    // 选择列表中的 POI
    Future<void> selectPoi(Poi poi) async {
      selectedPoi.value = poi;

      // 获取当前缩放级别
      final currentPosition = await mapController.value?.getCameraPosition();
      final currentZoom = currentPosition?.zoom ?? 16.0;

      // 吸附到选中的 POI，保留当前缩放级别
      isSnapping.value = true;
      await mapController.value?.moveCamera(
        CameraPosition(target: poi.location, zoom: currentZoom),
        animated: true,
        duration: 200,
      );

      updatePoiMarkers();
    }

    // 请求定位权限
    Future<bool> requestLocationPermission() async {
      var status = await Permission.location.status;

      if (status.isGranted) return true;

      status = await Permission.location.request();

      if (status.isGranted) return true;

      if (status.isPermanentlyDenied) {
        final shouldOpenSettings = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('需要定位权限'),
            content: const Text('定位功能需要访问您的位置信息，请在设置中开启定位权限。'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
              TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('去设置')),
            ],
          ),
        );

        if (shouldOpenSettings == true) {
          await openAppSettings();
        }
      }

      return false;
    }

    // 获取当前位置
    Future<void> getLocation() async {
      isLocating.value = true;

      try {
        final hasPermission = await requestLocationPermission();
        if (!hasPermission) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('未获得定位权限')));
          return;
        }

        final location = await Famap.getLocation();
        if (location != null) {
          await mapController.value?.moveCamera(CameraPosition(target: location.latLng, zoom: 16.0));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('定位失败')));
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('定位错误: $e')));
      } finally {
        isLocating.value = false;
      }
    }

    // 确认位置
    void confirmLocation() {
      final poi = selectedPoi.value;
      final result = reGeocodeResult.value;
      final location = poi?.location ?? selectedLocation.value;

      debugPrint('');
      debugPrint('╔══════════════════════════════════════════════════════════════');
      debugPrint('║ 确认位置 - 完整返回数据');
      debugPrint('╠══════════════════════════════════════════════════════════════');
      debugPrint('║ 【选中坐标】');
      debugPrint('║   latitude: ${location?.latitude}');
      debugPrint('║   longitude: ${location?.longitude}');
      debugPrint('╠──────────────────────────────────────────────────────────────');
      debugPrint('║ 【选中 POI】');
      debugPrint('║   id: ${poi?.id}');
      debugPrint('║   name: ${poi?.name}');
      debugPrint('║   type: ${poi?.type}');
      debugPrint('║   address: ${poi?.address}');
      debugPrint('║   distance: ${poi?.distance}m');
      debugPrint('║   location: ${poi?.location.latitude}, ${poi?.location.longitude}');
      debugPrint('╠──────────────────────────────────────────────────────────────');
      debugPrint('║ 【逆地理编码结果 ReGeocodeResult】');
      debugPrint('║   address: ${result?.address}');
      debugPrint('║   country: ${result?.country}');
      debugPrint('║   province: ${result?.province}');
      debugPrint('║   city: ${result?.city}');
      debugPrint('║   district: ${result?.district}');
      debugPrint('║   adcode: ${result?.adcode}');
      debugPrint('║   citycode: ${result?.citycode}');
      debugPrint('║   street: ${result?.street}');
      debugPrint('║   streetNumber: ${result?.streetNumber}');
      debugPrint('║   township: ${result?.township}');
      debugPrint('║   towncode: ${result?.towncode}');
      debugPrint('║   building: ${result?.building}');
      debugPrint('║   neighborhood: ${result?.neighborhood}');
      debugPrint('║   pois: ${result?.pois.length ?? 0} 个');
      debugPrint('╚══════════════════════════════════════════════════════════════');
      debugPrint('');

      if (location != null) {
        final name = poi?.name ?? result?.address ?? '';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('已选择: $name')));
      }
    }

    // 跳转到搜索地址页
    Future<void> navigateToSearch() async {
      final result = await Navigator.of(context).push<Poi>(MaterialPageRoute(builder: (context) => const SearchAddressPage()));

      if (result != null) {
        // 如果返回了选中的 POI，移动地图到该位置
        final currentPosition = await mapController.value?.getCameraPosition();
        final currentZoom = currentPosition?.zoom ?? 16.0;
        await mapController.value?.moveCamera(
          CameraPosition(target: result.location, zoom: currentZoom),
          animated: true,
          duration: 300,
        );
        // 触发逆地理编码
        doReGeocode(result.location, currentZoom);
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('高德地图示例'), backgroundColor: Theme.of(context).colorScheme.inversePrimary),
      body: Column(
        children: [
          // 搜索栏
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(8)),
            child: InkWell(
              onTap: navigateToSearch,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    const Icon(Icons.search, size: 20, color: Color(0xFF969C9B)),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('搜索大厦/写字楼等', style: TextStyle(fontSize: 15, color: Color(0xFF969C9B))),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // 地图和其他内容
          Expanded(
            child: Stack(
              children: [
                // 地图视图
                AMapView(
                  initialCameraPosition: _initialPosition,
                  myLocationEnabled: true,
                  zoomControlsEnabled: false,
                  compassEnabled: false,
                  scaleControlsEnabled: true,
                  onMapCreated: (controller) {
                    mapController.value = controller;
                  },
                  onCameraMoveStart: () {
                    // 如果是吸附触发的移动，不清除状态
                    if (isSnapping.value) return;

                    isMoving.value = true;
                    selectedPoi.value = null;
                    mapController.value?.clearPoiMarkers();
                  },
                  onCameraIdle: (position) {
                    // 如果是吸附触发的移动，不再查询
                    if (isSnapping.value) {
                      isSnapping.value = false;
                      return;
                    }

                    isMoving.value = false;
                    selectedLocation.value = position.target;
                    doReGeocode(position.target, position.zoom);
                  },
                ),

                // 大头针 - 固定在地图中央
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 36),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      transform: Matrix4.translationValues(0, isMoving.value ? -10 : 0, 0),
                      child: const Icon(Icons.location_pin, size: 48, color: Colors.red),
                    ),
                  ),
                ),

                // 加载指示器
                if (isSearching.value)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 60),
                      child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                  ),

                // 定位按钮 - 右上角
                Positioned(
                  right: 16,
                  top: 16,
                  child: FloatingActionButton.small(
                    onPressed: isLocating.value ? null : getLocation,
                    backgroundColor: Colors.white,
                    child: isLocating.value
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.my_location, color: Colors.blue),
                  ),
                ),

                // 底部信息卡片
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 2))],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 附近 POI 列表
                        if (reGeocodeResult.value?.pois.isNotEmpty == true)
                          SizedBox(
                            height: 180,
                            child: ListView.separated(
                              padding: EdgeInsets.zero,
                              itemCount: reGeocodeResult.value!.pois.length,
                              separatorBuilder: (_, __) => Container(
                                height: 0.5,
                                margin: const EdgeInsets.symmetric(horizontal: 16),
                                color: const Color(0xFFE5E5E5),
                              ),
                              itemBuilder: (context, index) {
                                final poi = reGeocodeResult.value!.pois[index];
                                final isSelected = selectedPoi.value?.id == poi.id;
                                return InkWell(
                                  onTap: () => selectPoi(poi),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    color: isSelected ? const Color(0xFFF5F5F5) : Colors.white,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                poi.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w500,
                                                  color: Color(0xFF191919),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${poi.distance ?? 0}m · ${poi.address ?? ''}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(fontSize: 12, color: Color(0xFF969C9B)),
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (isSelected) const Icon(Icons.check, color: Color(0xFF24BD8F), size: 20),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                        // 确认按钮
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                          child: SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF24BD8F), Color(0xFF05A58A)],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ElevatedButton(
                                onPressed: selectedLocation.value != null ? confirmLocation : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                                child: const Text('确认位置', style: TextStyle(fontSize: 16, color: Colors.white)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
