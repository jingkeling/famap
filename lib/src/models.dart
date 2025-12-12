/// 经纬度坐标
class LatLng {
  final double latitude;
  final double longitude;

  const LatLng(this.latitude, this.longitude);

  Map<String, dynamic> toMap() => {'latitude': latitude, 'longitude': longitude};

  factory LatLng.fromMap(Map<dynamic, dynamic> map) =>
      LatLng((map['latitude'] as num).toDouble(), (map['longitude'] as num).toDouble());

  @override
  String toString() => 'LatLng($latitude, $longitude)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is LatLng && latitude == other.latitude && longitude == other.longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

/// 相机位置
class CameraPosition {
  final LatLng target;
  final double zoom;
  final double tilt;
  final double bearing;

  const CameraPosition({required this.target, this.zoom = 10.0, this.tilt = 0.0, this.bearing = 0.0});

  Map<String, dynamic> toMap() => {'target': target.toMap(), 'zoom': zoom, 'tilt': tilt, 'bearing': bearing};

  factory CameraPosition.fromMap(Map<dynamic, dynamic> map) => CameraPosition(
    target: LatLng.fromMap(map['target'] as Map<dynamic, dynamic>),
    zoom: (map['zoom'] as num?)?.toDouble() ?? 10.0,
    tilt: (map['tilt'] as num?)?.toDouble() ?? 0.0,
    bearing: (map['bearing'] as num?)?.toDouble() ?? 0.0,
  );

  @override
  String toString() => 'CameraPosition(target: $target, zoom: $zoom, tilt: $tilt, bearing: $bearing)';
}

/// 定位结果
class Location {
  final double latitude;
  final double longitude;
  final double accuracy;
  final String? address;
  final String? country;
  final String? province;
  final String? city;
  final String? district;
  final String? adcode;
  final String? street;
  final String? streetNumber;

  const Location({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    this.address,
    this.country,
    this.province,
    this.city,
    this.district,
    this.adcode,
    this.street,
    this.streetNumber,
  });

  LatLng get latLng => LatLng(latitude, longitude);

  factory Location.fromMap(Map<dynamic, dynamic> map) => Location(
    latitude: (map['latitude'] as num).toDouble(),
    longitude: (map['longitude'] as num).toDouble(),
    accuracy: (map['accuracy'] as num?)?.toDouble() ?? 0.0,
    address: map['address'] as String?,
    country: map['country'] as String?,
    province: map['province'] as String?,
    city: map['city'] as String?,
    district: map['district'] as String?,
    adcode: map['adcode'] as String?,
    street: map['street'] as String?,
    streetNumber: map['streetNumber'] as String?,
  );

  @override
  String toString() => 'Location(lat: $latitude, lng: $longitude, accuracy: $accuracy, address: $address, adcode: $adcode)';
}

/// POI 信息
class Poi {
  final String id;
  final String name;
  final String? type;
  final String? address;
  final LatLng location;
  final double? distance; // 距离（米）

  const Poi({required this.id, required this.name, this.type, this.address, required this.location, this.distance});

  factory Poi.fromMap(Map<dynamic, dynamic> map) => Poi(
    id: map['id'] as String? ?? '',
    name: map['name'] as String? ?? '',
    type: map['type'] as String?,
    address: map['address'] as String?,
    location: LatLng.fromMap(map['location'] as Map<dynamic, dynamic>),
    distance: (map['distance'] as num?)?.toDouble(),
  );

  @override
  String toString() => 'Poi(name: $name, address: $address, distance: ${distance}m)';
}

/// 逆地理编码结果
class ReGeocodeResult {
  final String? address;
  final String? country;
  final String? province;
  final String? city;
  final String? district;
  final String? adcode;
  final String? citycode;
  final String? street;
  final String? streetNumber;
  final String? township;
  final String? towncode;
  final String? building;
  final String? neighborhood;
  final List<Poi> pois;

  const ReGeocodeResult({
    this.address,
    this.country,
    this.province,
    this.city,
    this.district,
    this.adcode,
    this.citycode,
    this.street,
    this.streetNumber,
    this.township,
    this.towncode,
    this.building,
    this.neighborhood,
    this.pois = const [],
  });

  factory ReGeocodeResult.fromMap(Map<dynamic, dynamic> map) {
    final poisList = map['pois'] as List<dynamic>?;
    final pois = poisList?.map((e) => Poi.fromMap(e as Map<dynamic, dynamic>)).toList() ?? [];

    return ReGeocodeResult(
      address: map['address'] as String?,
      country: map['country'] as String?,
      province: map['province'] as String?,
      city: map['city'] as String?,
      district: map['district'] as String?,
      adcode: map['adcode'] as String?,
      citycode: map['citycode'] as String?,
      street: map['street'] as String?,
      streetNumber: map['streetNumber'] as String?,
      township: map['township'] as String?,
      towncode: map['towncode'] as String?,
      building: map['building'] as String?,
      neighborhood: map['neighborhood'] as String?,
      pois: pois,
    );
  }

  @override
  String toString() => 'ReGeocodeResult(address: $address, adcode: $adcode, pois: ${pois.length})';
}

/// POI 搜索结果
class PoiSearchResult {
  final List<Poi> pois;
  final int totalCount;
  final int pageCount;
  final int currentPage;

  const PoiSearchResult({this.pois = const [], this.totalCount = 0, this.pageCount = 0, this.currentPage = 0});

  factory PoiSearchResult.fromMap(Map<dynamic, dynamic> map) {
    final poisList = map['pois'] as List<dynamic>?;
    final pois = poisList?.map((e) => Poi.fromMap(e as Map<dynamic, dynamic>)).toList() ?? [];

    return PoiSearchResult(
      pois: pois,
      totalCount: map['totalCount'] as int? ?? 0,
      pageCount: map['pageCount'] as int? ?? 0,
      currentPage: map['currentPage'] as int? ?? 0,
    );
  }

  @override
  String toString() => 'PoiSearchResult(pois: ${pois.length}, totalCount: $totalCount)';
}

/// 输入提示结果
class InputTip {
  final String name;
  final String? address;
  final String? district;
  final String? adcode;
  final LatLng? location;
  final String? poiId;

  const InputTip({required this.name, this.address, this.district, this.adcode, this.location, this.poiId});

  factory InputTip.fromMap(Map<dynamic, dynamic> map) {
    LatLng? location;
    if (map['location'] != null) {
      location = LatLng.fromMap(map['location'] as Map<dynamic, dynamic>);
    }

    return InputTip(
      name: map['name'] as String? ?? '',
      address: map['address'] as String?,
      district: map['district'] as String?,
      adcode: map['adcode'] as String?,
      location: location,
      poiId: map['poiId'] as String?,
    );
  }

  @override
  String toString() => 'InputTip(name: $name, address: $address)';
}
