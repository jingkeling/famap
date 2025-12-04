import Flutter
import UIKit
import MAMapKit

/// POI 标记点 Annotation
class PoiAnnotation: NSObject, MAAnnotation {
    var coordinate: CLLocationCoordinate2D
    var isSelected: Bool
    
    init(coordinate: CLLocationCoordinate2D, isSelected: Bool) {
        self.coordinate = coordinate
        self.isSelected = isSelected
        super.init()
    }
    
    var title: String? { nil }
    var subtitle: String? { nil }
}

class AMapPlatformView: NSObject, FlutterPlatformView, MAMapViewDelegate {
    private let mapView: MAMapView
    private let methodChannel: FlutterMethodChannel
    private var poiAnnotations: [PoiAnnotation] = []
    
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
            
            // 设置是否显示定位蓝点
            if let myLocationEnabled = args["myLocationEnabled"] as? Bool, myLocationEnabled {
                mapView.showsUserLocation = true
                mapView.userTrackingMode = .follow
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
    
    // 自定义标记视图
    func mapView(_ mapView: MAMapView!, viewFor annotation: MAAnnotation!) -> MAAnnotationView! {
        guard let poiAnnotation = annotation as? PoiAnnotation else {
            return nil
        }
        
        let identifier = "PoiAnnotation"
        var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier)
        
        if annotationView == nil {
            annotationView = MAAnnotationView(annotation: annotation, reuseIdentifier: identifier)
        }
        
        annotationView?.annotation = annotation
        annotationView?.image = createPoiMarkerImage(isSelected: poiAnnotation.isSelected)
        annotationView?.centerOffset = CGPoint(x: 0, y: 0)
        
        return annotationView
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
            
        case "setPoiMarkers":
            guard let args = call.arguments as? [String: Any],
                  let positions = args["positions"] as? [[String: Any]] else {
                result(FlutterError(code: "INVALID_PARAMS", message: "Positions is required", details: nil))
                return
            }
            let selectedIndex = args["selectedIndex"] as? Int
            setPoiMarkers(positions: positions, selectedIndex: selectedIndex)
            result(nil)
            
        case "clearPoiMarkers":
            clearPoiMarkers()
            result(nil)
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    // MARK: - POI Markers
    
    private func setPoiMarkers(positions: [[String: Any]], selectedIndex: Int?) {
        // 先清除旧的标记
        clearPoiMarkers()
        
        for (index, pos) in positions.enumerated() {
            guard let lat = (pos["latitude"] as? NSNumber)?.doubleValue,
                  let lng = (pos["longitude"] as? NSNumber)?.doubleValue else {
                continue
            }
            
            let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lng)
            let isSelected = index == selectedIndex
            let annotation = PoiAnnotation(coordinate: coordinate, isSelected: isSelected)
            
            poiAnnotations.append(annotation)
            mapView.addAnnotation(annotation)
        }
    }
    
    private func clearPoiMarkers() {
        mapView.removeAnnotations(poiAnnotations)
        poiAnnotations.removeAll()
    }
    
    private func createPoiMarkerImage(isSelected: Bool) -> UIImage {
        let size: CGFloat = isSelected ? 14 : 10
        let strokeWidth: CGFloat = 2
        let totalSize = size + strokeWidth * 2
        
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: totalSize, height: totalSize))
        return renderer.image { context in
            let rect = CGRect(x: 0, y: 0, width: totalSize, height: totalSize)
            
            // 白色边框
            UIColor.white.setFill()
            context.cgContext.fillEllipse(in: rect)
            
            // 黑色圆点
            UIColor.black.setFill()
            let innerRect = CGRect(x: strokeWidth, y: strokeWidth, width: size, height: size)
            context.cgContext.fillEllipse(in: innerRect)
        }
    }
}
