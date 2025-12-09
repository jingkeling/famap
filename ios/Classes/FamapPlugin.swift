import Flutter
import UIKit
import AMapFoundationKit
import AMapLocationKit
import AMapSearchKit
import MAMapKit

public class FamapPlugin: NSObject, FlutterPlugin {
    private var locationManager: AMapLocationManager?
    private var searchAPI: AMapSearchAPI?
    private var reGeocodeResult: FlutterResult?
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "famap", binaryMessenger: registrar.messenger())
        let instance = FamapPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
        
        // 注册 PlatformView 工厂
        let factory = AMapViewFactory(messenger: registrar.messenger())
        registrar.register(factory, withId: "com.yesxno.famap/mapview")
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "init":
            guard let args = call.arguments as? [String: Any],
                  let key = args["key"] as? String else {
                result(FlutterError(code: "INVALID_KEY", message: "API Key is required", details: nil))
                return
            }
            // 设置高德地图隐私合规
            AMapLocationManager.updatePrivacyShow(.didShow, privacyInfo: .didContain)
            AMapLocationManager.updatePrivacyAgree(.didAgree)
            MAMapView.updatePrivacyShow(.didShow, privacyInfo: .didContain)
            MAMapView.updatePrivacyAgree(.didAgree)
            AMapSearchAPI.updatePrivacyShow(.didShow, privacyInfo: .didContain)
            AMapSearchAPI.updatePrivacyAgree(.didAgree)
            // 设置 API Key
            AMapServices.shared().apiKey = key
            result(nil)
            
        case "getLocation":
            getLocation(result: result)
            
        case "reGeocode":
            guard let args = call.arguments as? [String: Any],
                  let latitude = args["latitude"] as? Double,
                  let longitude = args["longitude"] as? Double else {
                result(FlutterError(code: "INVALID_PARAMS", message: "latitude and longitude are required", details: nil))
                return
            }
            reGeocode(latitude: latitude, longitude: longitude, result: result)
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    private func getLocation(result: @escaping FlutterResult) {
        locationManager = AMapLocationManager()
        locationManager?.desiredAccuracy = kCLLocationAccuracyBest
        locationManager?.locationTimeout = 10
        locationManager?.reGeocodeTimeout = 5
        
        locationManager?.requestLocation(withReGeocode: true) { [weak self] location, reGeocode, error in
            if let error = error {
                let nsError = error as NSError
                result(FlutterError(code: "LOCATION_ERROR", message: "Location error: \(nsError.code) - \(nsError.localizedDescription)", details: nil))
            } else if let location = location {
                var locationMap: [String: Any] = [
                    "latitude": location.coordinate.latitude,
                    "longitude": location.coordinate.longitude,
                    "accuracy": location.horizontalAccuracy
                ]
                
                if let reGeocode = reGeocode {
                    locationMap["address"] = reGeocode.formattedAddress
                    locationMap["country"] = reGeocode.country
                    locationMap["province"] = reGeocode.province
                    locationMap["city"] = reGeocode.city
                    locationMap["district"] = reGeocode.district
                    locationMap["adcode"] = reGeocode.adcode
                    locationMap["street"] = reGeocode.street
                    locationMap["streetNumber"] = reGeocode.number
                }
                
                result(locationMap)
            } else {
                result(FlutterError(code: "LOCATION_ERROR", message: "Location is nil", details: nil))
            }
            
            self?.locationManager?.stopUpdatingLocation()
            self?.locationManager = nil
        }
    }
    
    private func reGeocode(latitude: Double, longitude: Double, result: @escaping FlutterResult) {
        searchAPI = AMapSearchAPI()
        searchAPI?.delegate = self
        reGeocodeResult = result
        
        let request = AMapReGeocodeSearchRequest()
        request.location = AMapGeoPoint.location(withLatitude: CGFloat(latitude), longitude: CGFloat(longitude))
        request.requireExtension = true // 返回附近 POI
        request.radius = 200 // 搜索半径 200 米
        
        searchAPI?.aMapReGoecodeSearch(request)
    }
}

// MARK: - AMapSearchDelegate
extension FamapPlugin: AMapSearchDelegate {
    public func onReGeocodeSearchDone(_ request: AMapReGeocodeSearchRequest!, response: AMapReGeocodeSearchResponse!) {
        guard let result = reGeocodeResult else { return }
        
        if let regeocode = response?.regeocode {
            let address = regeocode.addressComponent
            
            // 转换 POI 列表
            var pois: [[String: Any]] = []
            if let poiList = regeocode.pois {
                for poi in poiList {
                    var poiMap: [String: Any] = [
                        "id": poi.uid ?? "",
                        "name": poi.name ?? "",
                        "location": [
                            "latitude": poi.location?.latitude ?? 0,
                            "longitude": poi.location?.longitude ?? 0
                        ]
                    ]
                    if let type = poi.type {
                        poiMap["type"] = type
                    }
                    if let addr = poi.address {
                        poiMap["address"] = addr
                    }
                    if poi.distance > 0 {
                        poiMap["distance"] = poi.distance
                    }
                    pois.append(poiMap)
                }
            }
            
            let resultMap: [String: Any] = [
                "address": regeocode.formattedAddress ?? "",
                "country": address?.country ?? "",
                "province": address?.province ?? "",
                "city": address?.city ?? "",
                "district": address?.district ?? "",
                "adcode": address?.adcode ?? "",
                "citycode": address?.citycode ?? "",
                "street": address?.streetNumber?.street ?? "",
                "streetNumber": address?.streetNumber?.number ?? "",
                "township": address?.township ?? "",
                "towncode": address?.towncode ?? "",
                "building": address?.building ?? "",
                "neighborhood": address?.neighborhood ?? "",
                "pois": pois
            ]
            
            result(resultMap)
        } else {
            result(FlutterError(code: "REGEOCODE_ERROR", message: "ReGeocode failed", details: nil))
        }
        
        reGeocodeResult = nil
        searchAPI = nil
    }
    
    public func aMapSearchRequest(_ request: Any!, didFailWithError error: Error!) {
        if let result = reGeocodeResult {
            let nsError = error as NSError
            result(FlutterError(code: "REGEOCODE_ERROR", message: "ReGeocode error: \(nsError.code) - \(nsError.localizedDescription)", details: nil))
        }
        reGeocodeResult = nil
        searchAPI = nil
    }
}
