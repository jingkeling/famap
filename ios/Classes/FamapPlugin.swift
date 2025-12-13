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
    private var poiSearchResult: FlutterResult?
    private var inputTipsResult: FlutterResult?
    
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
            // 只设置 API Key，不设置隐私合规状态
            // 隐私合规状态需要通过 updatePrivacyShow 和 updatePrivacyAgree 单独设置
            AMapServices.shared().apiKey = key
            result(nil)
            
        case "updatePrivacyShow":
            guard let args = call.arguments as? [String: Any],
                  let hasShow = args["hasShow"] as? Bool,
                  let hasContain = args["hasContain"] as? Bool else {
                result(FlutterError(code: "INVALID_PARAMS", message: "hasShow and hasContain are required", details: nil))
                return
            }
            // 设置高德地图隐私合规展示状态
            let showStatus: AMapPrivacyShowStatus = hasShow ? .didShow : .notShow
            let privacyInfoStatus: AMapPrivacyInfoStatus = hasContain ? .didContain : .notContain
            AMapLocationManager.updatePrivacyShow(showStatus, privacyInfo: privacyInfoStatus)
            MAMapView.updatePrivacyShow(showStatus, privacyInfo: privacyInfoStatus)
            AMapSearchAPI.updatePrivacyShow(showStatus, privacyInfo: privacyInfoStatus)
            result(nil)
            
        case "updatePrivacyAgree":
            guard let args = call.arguments as? [String: Any],
                  let hasAgree = args["hasAgree"] as? Bool else {
                result(FlutterError(code: "INVALID_PARAMS", message: "hasAgree is required", details: nil))
                return
            }
            // 设置高德地图隐私合规同意状态
            let agreeStatus: AMapPrivacyAgreeStatus = hasAgree ? .didAgree : .notAgree
            AMapLocationManager.updatePrivacyAgree(agreeStatus)
            MAMapView.updatePrivacyAgree(agreeStatus)
            AMapSearchAPI.updatePrivacyAgree(agreeStatus)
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
            
        case "searchPoiByKeyword":
            guard let args = call.arguments as? [String: Any],
                  let keyword = args["keyword"] as? String else {
                result(FlutterError(code: "INVALID_PARAMS", message: "keyword is required", details: nil))
                return
            }
            let city = args["city"] as? String
            let types = args["types"] as? String
            let page = args["page"] as? Int ?? 1
            let pageSize = args["pageSize"] as? Int ?? 20
            searchPoiByKeyword(keyword: keyword, city: city, types: types, page: page, pageSize: pageSize, result: result)
            
        case "searchPoiAround":
            guard let args = call.arguments as? [String: Any],
                  let latitude = args["latitude"] as? Double,
                  let longitude = args["longitude"] as? Double else {
                result(FlutterError(code: "INVALID_PARAMS", message: "latitude and longitude are required", details: nil))
                return
            }
            let keyword = args["keyword"] as? String
            let radius = args["radius"] as? Int ?? 3000
            let types = args["types"] as? String
            let page = args["page"] as? Int ?? 1
            let pageSize = args["pageSize"] as? Int ?? 20
            searchPoiAround(keyword: keyword, latitude: latitude, longitude: longitude, radius: radius, types: types, page: page, pageSize: pageSize, result: result)
            
        case "searchInputTips":
            guard let args = call.arguments as? [String: Any],
                  let keyword = args["keyword"] as? String else {
                result(FlutterError(code: "INVALID_PARAMS", message: "keyword is required", details: nil))
                return
            }
            let city = args["city"] as? String
            let types = args["types"] as? String
            searchInputTips(keyword: keyword, city: city, types: types, result: result)
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    private func getLocation(result: @escaping FlutterResult) {
        let startTime = Date()
        
        // 测量创建 AMapLocationManager 的时间
        let createStartTime = Date()
        locationManager = AMapLocationManager()
        let createDuration = Date().timeIntervalSince(createStartTime) * 1000
        print("📍 [iOS] 创建 AMapLocationManager 耗时: \(String(format: "%.2f", createDuration))ms")
        
        // 使用最高精度定位
        locationManager?.desiredAccuracy = kCLLocationAccuracyHundredMeters
        // 减少定位超时时间，从 10 秒减少到 6 秒
        locationManager?.locationTimeout = 6
        
        // 不进行逆地理编码（withReGeocode: false），只获取经纬度，更快
        // 如果需要地址信息，可以后续调用 reGeocode API
        locationManager?.requestLocation(withReGeocode: false) { [weak self] location, reGeocode, error in
            let totalDuration = Date().timeIntervalSince(startTime) * 1000
            if let error = error {
                let nsError = error as NSError
                print("📍 [iOS] 定位失败，总耗时: \(String(format: "%.2f", totalDuration))ms, 错误: \(nsError.code) - \(nsError.localizedDescription)")
                result(FlutterError(code: "LOCATION_ERROR", message: "Location error: \(nsError.code) - \(nsError.localizedDescription)", details: nil))
            } else if let location = location {
                // 只返回基本定位信息（经纬度、精度），不返回地址
                // 地址信息可以通过后续调用 reGeocode API 获取
                let locationMap: [String: Any] = [
                    "latitude": location.coordinate.latitude,
                    "longitude": location.coordinate.longitude,
                    "accuracy": location.horizontalAccuracy
                ]
                
                print("📍 [iOS] 定位成功，总耗时: \(String(format: "%.2f", totalDuration))ms, 坐标: \(location.coordinate.latitude), \(location.coordinate.longitude), 精度: \(location.horizontalAccuracy)m")
                result(locationMap)
            } else {
                print("📍 [iOS] 定位返回 nil，总耗时: \(String(format: "%.2f", totalDuration))ms")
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
    
    // POI 搜索成功回调
    public func onPOISearchDone(_ request: AMapPOISearchBaseRequest!, response: AMapPOISearchResponse!) {
        guard let result = poiSearchResult else { return }
        
        var pois: [[String: Any]] = []
        if let poiList = response?.pois {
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
                if let address = poi.address {
                    poiMap["address"] = address
                }
                if poi.distance > 0 {
                    poiMap["distance"] = poi.distance
                }
                
                pois.append(poiMap)
            }
        }
        
        // 计算分页信息
        let totalCount = response?.count ?? 0
        let pageSize = request is AMapPOIKeywordsSearchRequest ? (request as! AMapPOIKeywordsSearchRequest).offset : (request as! AMapPOIAroundSearchRequest).offset
        let pageCount = pageSize > 0 ? (totalCount + pageSize - 1) / pageSize : 0
        let currentPage = request is AMapPOIKeywordsSearchRequest ? (request as! AMapPOIKeywordsSearchRequest).page : (request as! AMapPOIAroundSearchRequest).page
        
        let resultMap: [String: Any] = [
            "pois": pois,
            "totalCount": totalCount,
            "pageCount": pageCount,
            "currentPage": currentPage
        ]
        
        result(resultMap)
        
        // 清理状态
        poiSearchResult = nil
        searchAPI = nil
    }
    
    // InputTips 搜索成功回调
    public func onInputTipsSearchDone(_ request: AMapInputTipsSearchRequest!, response: AMapInputTipsSearchResponse!) {
        guard let result = inputTipsResult else { return }
        
        var tips: [[String: Any]] = []
        if let tipsList = response?.tips {
            for tip in tipsList {
                var tipMap: [String: Any] = [
                    "name": tip.name ?? ""
                ]
                if let uid = tip.uid {
                    tipMap["id"] = uid
                }
                if let district = tip.district {
                    tipMap["district"] = district
                }
                if let address = tip.address {
                    tipMap["address"] = address
                }
                if let location = tip.location {
                    tipMap["location"] = [
                        "latitude": location.latitude,
                        "longitude": location.longitude
                    ]
                }
                tips.append(tipMap)
            }
        }
        
        result(tips)
        
        // 清理状态
        inputTipsResult = nil
        searchAPI = nil
    }
    
    public func aMapSearchRequest(_ request: Any!, didFailWithError error: Error!) {
        let nsError = error as NSError
        if let result = reGeocodeResult {
            result(FlutterError(code: "REGEOCODE_ERROR", message: "ReGeocode error: \(nsError.code) - \(nsError.localizedDescription)", details: nil))
            reGeocodeResult = nil
        }
        if let result = poiSearchResult {
            result(FlutterError(code: "POI_SEARCH_ERROR", message: "POI search error: \(nsError.code) - \(nsError.localizedDescription)", details: nil))
            poiSearchResult = nil
        }
        if let result = inputTipsResult {
            result(FlutterError(code: "INPUT_TIPS_ERROR", message: "Input tips error: \(nsError.code) - \(nsError.localizedDescription)", details: nil))
            inputTipsResult = nil
        }
        searchAPI = nil
    }
    
    private func searchPoiByKeyword(keyword: String, city: String?, types: String?, page: Int, pageSize: Int, result: @escaping FlutterResult) {
        searchAPI = AMapSearchAPI()
        searchAPI?.delegate = self
        poiSearchResult = result
        
        let request = AMapPOIKeywordsSearchRequest()
        request.keywords = keyword
        if let city = city {
            request.city = city
        }
        if let types = types {
            request.types = types
        }
        request.page = page
        request.offset = pageSize
        
        searchAPI?.aMapPOIKeywordsSearch(request)
    }
    
    private func searchPoiAround(keyword: String?, latitude: Double, longitude: Double, radius: Int, types: String?, page: Int, pageSize: Int, result: @escaping FlutterResult) {
        searchAPI = AMapSearchAPI()
        searchAPI?.delegate = self
        poiSearchResult = result
        
        let request = AMapPOIAroundSearchRequest()
        if let keyword = keyword {
            request.keywords = keyword
        }
        request.location = AMapGeoPoint.location(withLatitude: CGFloat(latitude), longitude: CGFloat(longitude))
        request.radius = radius
        if let types = types {
            request.types = types
        }
        request.page = page
        request.offset = pageSize
        
        searchAPI?.aMapPOIAroundSearch(request)
    }
    
    private func searchInputTips(keyword: String, city: String?, types: String?, result: @escaping FlutterResult) {
        searchAPI = AMapSearchAPI()
        searchAPI?.delegate = self
        inputTipsResult = result
        
        let request = AMapInputTipsSearchRequest()
        request.keywords = keyword
        if let city = city {
            request.city = city
        }
        if let types = types {
            request.types = types
        }
        
        searchAPI?.aMapInputTipsSearch(request)
    }
}
