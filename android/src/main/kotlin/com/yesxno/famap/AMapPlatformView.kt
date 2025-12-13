package com.yesxno.famap

import android.content.Context
import android.view.View
import com.amap.api.maps.AMap
import com.amap.api.maps.CameraUpdateFactory
import com.amap.api.maps.MapView
import com.amap.api.maps.model.CameraPosition
import com.amap.api.maps.model.LatLng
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

            else -> result.notImplemented()
        }
    }
}
