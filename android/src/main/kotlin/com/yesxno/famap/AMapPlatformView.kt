package com.yesxno.famap

import android.content.Context
import android.graphics.Color
import android.view.View
import com.amap.api.maps.AMap
import com.amap.api.maps.CameraUpdateFactory
import com.amap.api.maps.MapView
import com.amap.api.maps.model.BitmapDescriptorFactory
import com.amap.api.maps.model.CameraPosition
import com.amap.api.maps.model.CircleOptions
import com.amap.api.maps.model.LatLng
import com.amap.api.maps.model.Marker
import com.amap.api.maps.model.MarkerOptions
import com.amap.api.maps.model.MyLocationStyle
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView

class AMapPlatformView(
    private val context: Context,
    private val viewId: Int,
    messenger: BinaryMessenger,
    creationParams: Map<*, *>?
) : PlatformView, MethodChannel.MethodCallHandler, AMap.OnCameraChangeListener {

    private val mapView: MapView = MapView(context)
    private val aMap: AMap
    private val methodChannel: MethodChannel
    private val poiMarkers = mutableListOf<Marker>()

    init {
        // 创建地图
        mapView.onCreate(null)
        aMap = mapView.map

        // 设置 MethodChannel
        methodChannel = MethodChannel(messenger, "famap/map_$viewId")
        methodChannel.setMethodCallHandler(this)

        // 监听相机变化
        aMap.setOnCameraChangeListener(this)

        // 应用创建参数
        creationParams?.let { params ->
            // 设置初始相机位置
            (params["initialCameraPosition"] as? Map<*, *>)?.let { position ->
                val target = position["target"] as? Map<*, *>
                if (target != null) {
                    val lat = (target["latitude"] as? Number)?.toDouble() ?: 39.9
                    val lng = (target["longitude"] as? Number)?.toDouble() ?: 116.4
                    val zoom = (position["zoom"] as? Number)?.toFloat() ?: 10f
                    val tilt = (position["tilt"] as? Number)?.toFloat() ?: 0f
                    val bearing = (position["bearing"] as? Number)?.toFloat() ?: 0f

                    val cameraPosition = CameraPosition.Builder()
                        .target(LatLng(lat, lng))
                        .zoom(zoom)
                        .tilt(tilt)
                        .bearing(bearing)
                        .build()
                    aMap.moveCamera(CameraUpdateFactory.newCameraPosition(cameraPosition))
                }
            }

            // 设置是否显示定位蓝点
            val myLocationEnabled = params["myLocationEnabled"] as? Boolean ?: false
            if (myLocationEnabled) {
                val myLocationStyle = MyLocationStyle()
                myLocationStyle.myLocationType(MyLocationStyle.LOCATION_TYPE_LOCATION_ROTATE_NO_CENTER)
                aMap.myLocationStyle = myLocationStyle
                aMap.isMyLocationEnabled = true
            }

            // 设置是否显示缩放控件
            val zoomControlsEnabled = params["zoomControlsEnabled"] as? Boolean ?: true
            aMap.uiSettings.isZoomControlsEnabled = zoomControlsEnabled

            // 设置是否显示指南针
            val compassEnabled = params["compassEnabled"] as? Boolean ?: false
            aMap.uiSettings.isCompassEnabled = compassEnabled

            // 设置是否显示比例尺
            val scaleControlsEnabled = params["scaleControlsEnabled"] as? Boolean ?: true
            aMap.uiSettings.isScaleControlsEnabled = scaleControlsEnabled
        }
    }

    override fun getView(): View = mapView

    override fun dispose() {
        methodChannel.setMethodCallHandler(null)
        aMap.setOnCameraChangeListener(null)
        mapView.onDestroy()
    }

    // 相机开始移动
    override fun onCameraChange(position: CameraPosition?) {
        position?.let {
            methodChannel.invokeMethod("onCameraMove", cameraPositionToMap(it))
        }
    }

    // 相机停止移动
    override fun onCameraChangeFinish(position: CameraPosition?) {
        position?.let {
            methodChannel.invokeMethod("onCameraIdle", cameraPositionToMap(it))
        }
    }

    private fun cameraPositionToMap(position: CameraPosition): Map<String, Any> {
        return mapOf(
            "target" to mapOf(
                "latitude" to position.target.latitude,
                "longitude" to position.target.longitude
            ),
            "zoom" to position.zoom.toDouble(),
            "tilt" to position.tilt.toDouble(),
            "bearing" to position.bearing.toDouble()
        )
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "moveCamera" -> {
                val positionMap = call.argument<Map<*, *>>("position")
                val animated = call.argument<Boolean>("animated") ?: true
                val duration = call.argument<Int>("duration") ?: 250

                if (positionMap != null) {
                    val target = positionMap["target"] as? Map<*, *>
                    if (target != null) {
                        val lat = (target["latitude"] as? Number)?.toDouble() ?: 39.9
                        val lng = (target["longitude"] as? Number)?.toDouble() ?: 116.4
                        val zoom = (positionMap["zoom"] as? Number)?.toFloat() ?: aMap.cameraPosition.zoom
                        val tilt = (positionMap["tilt"] as? Number)?.toFloat() ?: aMap.cameraPosition.tilt
                        val bearing = (positionMap["bearing"] as? Number)?.toFloat() ?: aMap.cameraPosition.bearing

                        val cameraPosition = CameraPosition.Builder()
                            .target(LatLng(lat, lng))
                            .zoom(zoom)
                            .tilt(tilt)
                            .bearing(bearing)
                            .build()

                        val cameraUpdate = CameraUpdateFactory.newCameraPosition(cameraPosition)

                        if (animated) {
                            aMap.animateCamera(cameraUpdate, duration.toLong(), null)
                        } else {
                            aMap.moveCamera(cameraUpdate)
                        }
                        result.success(null)
                    } else {
                        result.error("INVALID_PARAMS", "Target is required", null)
                    }
                } else {
                    result.error("INVALID_PARAMS", "Position is required", null)
                }
            }

            "getCameraPosition" -> {
                val position = aMap.cameraPosition
                result.success(cameraPositionToMap(position))
            }

            "setZoom" -> {
                val zoom = call.argument<Double>("zoom")?.toFloat()
                val animated = call.argument<Boolean>("animated") ?: true

                if (zoom != null) {
                    val cameraUpdate = CameraUpdateFactory.zoomTo(zoom)
                    if (animated) {
                        aMap.animateCamera(cameraUpdate)
                    } else {
                        aMap.moveCamera(cameraUpdate)
                    }
                    result.success(null)
                } else {
                    result.error("INVALID_PARAMS", "Zoom is required", null)
                }
            }

            "setPoiMarkers" -> {
                val positions = call.argument<List<Map<*, *>>>("positions")
                val selectedIndex = call.argument<Int>("selectedIndex")
                
                if (positions != null) {
                    setPoiMarkers(positions, selectedIndex)
                    result.success(null)
                } else {
                    result.error("INVALID_PARAMS", "Positions is required", null)
                }
            }

            "clearPoiMarkers" -> {
                clearPoiMarkers()
                result.success(null)
            }

            else -> result.notImplemented()
        }
    }

    private fun setPoiMarkers(positions: List<Map<*, *>>, selectedIndex: Int?) {
        // 先清除旧的标记
        clearPoiMarkers()

        positions.forEachIndexed { index, pos ->
            val lat = (pos["latitude"] as? Number)?.toDouble() ?: return@forEachIndexed
            val lng = (pos["longitude"] as? Number)?.toDouble() ?: return@forEachIndexed
            val latLng = LatLng(lat, lng)
            val isSelected = index == selectedIndex

            // 创建自定义标记图标（带白色边框的黑圆点）
            val icon = createPoiMarkerIcon(isSelected)
            
            val markerOptions = MarkerOptions()
                .position(latLng)
                .icon(icon)
                .anchor(0.5f, 0.5f)
                .zIndex(if (isSelected) 1f else 0f)

            val marker = aMap.addMarker(markerOptions)
            poiMarkers.add(marker)
        }
    }

    private fun createPoiMarkerIcon(isSelected: Boolean): com.amap.api.maps.model.BitmapDescriptor {
        // 根据屏幕密度调整尺寸
        val density = context.resources.displayMetrics.density
        val sizeDp = if (isSelected) 10f else 6f
        val strokeDp = 2f
        
        val size = (sizeDp * density).toInt()
        val strokeWidth = (strokeDp * density).toInt()
        val totalSize = size + strokeWidth * 2
        
        val bitmap = android.graphics.Bitmap.createBitmap(totalSize, totalSize, android.graphics.Bitmap.Config.ARGB_8888)
        val canvas = android.graphics.Canvas(bitmap)
        val paint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG)

        // 白色边框
        paint.color = Color.WHITE
        paint.style = android.graphics.Paint.Style.FILL
        canvas.drawCircle(totalSize / 2f, totalSize / 2f, totalSize / 2f, paint)

        // 黑色圆点
        paint.color = Color.BLACK
        canvas.drawCircle(totalSize / 2f, totalSize / 2f, size / 2f, paint)

        return BitmapDescriptorFactory.fromBitmap(bitmap)
    }

    private fun clearPoiMarkers() {
        poiMarkers.forEach { it.remove() }
        poiMarkers.clear()
    }
}
