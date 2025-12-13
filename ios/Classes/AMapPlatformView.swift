import Flutter
import UIKit
import MAMapKit

class AMapPlatformView: NSObject, FlutterPlatformView, MAMapViewDelegate {
    private let mapView: MAMapView
    private let methodChannel: FlutterMethodChannel
    
    init(
        frame: CGRect,
        viewId: Int64,
        messenger: FlutterBinaryMessenger,
        args: [String: Any]?
    ) {
        mapView = MAMapView(frame: frame)
        methodChannel = FlutterMethodChannel(
            name: "famap/map_\(viewId)",
            binaryMessenger: messenger
        )
        
        super.init()
        
        // 设置代理
        mapView.delegate = self
        
        methodChannel.setMethodCallHandler(handle)
        
        // 应用创建参数
        if let args = args {
            // 设置初始相机位置
            if let initialPosition = args["initialCameraPosition"] as? [String: Any],
               let target = initialPosition["target"] as? [String: Any] {
                let lat = (target["latitude"] as? NSNumber)?.doubleValue ?? 39.9
                let lng = (target["longitude"] as? NSNumber)?.doubleValue ?? 116.4
                let zoom = (initialPosition["zoom"] as? NSNumber)?.floatValue ?? 10.0
                let tilt = (initialPosition["tilt"] as? NSNumber)?.doubleValue ?? 0.0
                let bearing = (initialPosition["bearing"] as? NSNumber)?.doubleValue ?? 0.0
                
                mapView.setCenter(CLLocationCoordinate2D(latitude: lat, longitude: lng), animated: false)
                mapView.zoomLevel = CGFloat(zoom)
                mapView.cameraDegree = tilt
                mapView.rotationDegree = bearing
            }
            
            // 设置是否显示缩放控件 (iOS 没有原生缩放控件，忽略)
            
            // 设置是否显示指南针
            if let compassEnabled = args["compassEnabled"] as? Bool {
                mapView.showsCompass = compassEnabled
            }
            
            // 设置是否显示比例尺
            if let scaleControlsEnabled = args["scaleControlsEnabled"] as? Bool {
                mapView.showsScale = scaleControlsEnabled
            }
        }
    }
    
    func view() -> UIView {
        return mapView
    }
    
    // MARK: - MAMapViewDelegate
    
    // 相机停止移动
    func mapView(_ mapView: MAMapView!, regionDidChangeAnimated animated: Bool) {
        let position = cameraPositionToMap()
        methodChannel.invokeMethod("onCameraIdle", arguments: position)
    }
    
    // 自定义标记视图（返回 nil 表示使用默认样式）
    func mapView(_ mapView: MAMapView!, viewFor annotation: MAAnnotation!) -> MAAnnotationView! {
        return nil
    }
    
    private func cameraPositionToMap() -> [String: Any] {
        return [
            "target": [
                "latitude": mapView.centerCoordinate.latitude,
                "longitude": mapView.centerCoordinate.longitude
            ],
            "zoom": mapView.zoomLevel,
            "tilt": mapView.cameraDegree,
            "bearing": mapView.rotationDegree
        ]
    }
    
    // MARK: - MethodChannel Handler
    
    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "moveCamera":
            guard let args = call.arguments as? [String: Any],
                  let positionMap = args["position"] as? [String: Any],
                  let target = positionMap["target"] as? [String: Any] else {
                result(FlutterError(code: "INVALID_PARAMS", message: "Position is required", details: nil))
                return
            }
            
            let animated = args["animated"] as? Bool ?? true
            let duration = args["duration"] as? Int ?? 250
            
            let lat = (target["latitude"] as? NSNumber)?.doubleValue ?? 39.9
            let lng = (target["longitude"] as? NSNumber)?.doubleValue ?? 116.4
            let zoom = (positionMap["zoom"] as? NSNumber)?.floatValue ?? Float(mapView.zoomLevel)
            let tilt = (positionMap["tilt"] as? NSNumber)?.doubleValue ?? mapView.cameraDegree
            let bearing = (positionMap["bearing"] as? NSNumber)?.doubleValue ?? mapView.rotationDegree
            
            let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lng)
            
            if animated {
                UIView.animate(withDuration: Double(duration) / 1000.0) {
                    self.mapView.setCenter(coordinate, animated: false)
                    self.mapView.zoomLevel = CGFloat(zoom)
                    self.mapView.cameraDegree = tilt
                    self.mapView.rotationDegree = bearing
                }
            } else {
                mapView.setCenter(coordinate, animated: false)
                mapView.zoomLevel = CGFloat(zoom)
                mapView.cameraDegree = tilt
                mapView.rotationDegree = bearing
            }
            
            result(nil)
            
        case "getCameraPosition":
            result(cameraPositionToMap())
            
        case "setZoom":
            guard let args = call.arguments as? [String: Any],
                  let zoom = args["zoom"] as? NSNumber else {
                result(FlutterError(code: "INVALID_PARAMS", message: "Zoom is required", details: nil))
                return
            }
            
            let animated = args["animated"] as? Bool ?? true
            mapView.setZoomLevel(CGFloat(zoom.floatValue), animated: animated)
            result(nil)
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
