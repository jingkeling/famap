package com.yesxno.famap

import android.app.Activity
import android.content.Context
import android.os.Handler
import android.os.Looper
import com.amap.api.location.AMapLocationClient
import com.amap.api.location.AMapLocationClientOption
import com.amap.api.maps.MapsInitializer
import com.amap.api.services.core.LatLonPoint
import com.amap.api.services.core.ServiceSettings
import com.amap.api.services.geocoder.GeocodeSearch
import com.amap.api.services.geocoder.RegeocodeQuery
import com.amap.api.services.geocoder.RegeocodeResult
import com.amap.api.services.poisearch.PoiSearch
import com.amap.api.services.poisearch.PoiResult
import com.amap.api.services.help.Inputtips
import com.amap.api.services.help.InputtipsQuery
import com.amap.api.services.help.Tip
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class FamapPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private var activity: Activity? = null
    private var locationClient: AMapLocationClient? = null
    private lateinit var flutterPluginBinding: FlutterPlugin.FlutterPluginBinding
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        flutterPluginBinding = binding
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "famap")
        channel.setMethodCallHandler(this)

        // 注册 PlatformView 工厂
        binding.platformViewRegistry.registerViewFactory(
            "com.yesxno.famap/mapview",
            AMapViewFactory(binding.binaryMessenger)
        )
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "init" -> {
                val key = call.argument<String>("key")
                if (key != null) {
                    // 只设置 API Key，不设置隐私合规状态
                    // 隐私合规状态需要通过 updatePrivacyShow 和 updatePrivacyAgree 单独设置
                    MapsInitializer.setApiKey(key)
                    AMapLocationClient.setApiKey(key)
                    ServiceSettings.getInstance().setApiKey(key)
                    result.success(null)
                } else {
                    result.error("INVALID_KEY", "API Key is required", null)
                }
            }

            "updatePrivacyShow" -> {
                val hasShow = call.argument<Boolean>("hasShow") ?: false
                val hasContain = call.argument<Boolean>("hasContain") ?: false
                // 设置高德地图隐私合规展示状态
                MapsInitializer.updatePrivacyShow(context, hasShow, hasContain)
                AMapLocationClient.updatePrivacyShow(context, hasShow, hasContain)
                ServiceSettings.updatePrivacyShow(context, hasShow, hasContain)
                result.success(null)
            }

            "updatePrivacyAgree" -> {
                val hasAgree = call.argument<Boolean>("hasAgree") ?: false
                // 设置高德地图隐私合规同意状态
                MapsInitializer.updatePrivacyAgree(context, hasAgree)
                AMapLocationClient.updatePrivacyAgree(context, hasAgree)
                ServiceSettings.updatePrivacyAgree(context, hasAgree)
                result.success(null)
            }

            "getLocation" -> {
                getLocation(result)
            }

            "reGeocode" -> {
                val latitude = call.argument<Double>("latitude")
                val longitude = call.argument<Double>("longitude")
                if (latitude != null && longitude != null) {
                    reGeocode(latitude, longitude, result)
                } else {
                    result.error("INVALID_PARAMS", "latitude and longitude are required", null)
                }
            }

            "searchPoiByKeyword" -> {
                val keyword = call.argument<String>("keyword")
                val city = call.argument<String>("city")
                val types = call.argument<String>("types")
                val page = call.argument<Int>("page") ?: 1
                val pageSize = call.argument<Int>("pageSize") ?: 20
                if (keyword != null) {
                    searchPoiByKeyword(keyword, city, types, page, pageSize, result)
                } else {
                    result.error("INVALID_PARAMS", "keyword is required", null)
                }
            }

            "searchPoiAround" -> {
                val keyword = call.argument<String>("keyword")
                val latitude = call.argument<Double>("latitude")
                val longitude = call.argument<Double>("longitude")
                val radius = call.argument<Int>("radius") ?: 3000
                val types = call.argument<String>("types")
                val page = call.argument<Int>("page") ?: 1
                val pageSize = call.argument<Int>("pageSize") ?: 20
                if (latitude != null && longitude != null) {
                    searchPoiAround(keyword, latitude, longitude, radius, types, page, pageSize, result)
                } else {
                    result.error("INVALID_PARAMS", "latitude and longitude are required", null)
                }
            }

            "searchInputTips" -> {
                val keyword = call.argument<String>("keyword")
                val city = call.argument<String>("city")
                val types = call.argument<String>("types")
                if (keyword != null) {
                    searchInputTips(keyword, city, types, result)
                } else {
                    result.error("INVALID_PARAMS", "keyword is required", null)
                }
            }

            else -> result.notImplemented()
        }
    }

    private fun getLocation(result: Result) {
        try {
            locationClient = AMapLocationClient(context)
            val option = AMapLocationClientOption()
            option.isOnceLocation = true
            option.locationMode = AMapLocationClientOption.AMapLocationMode.Hight_Accuracy
            // 不获取地址信息（isNeedAddress = false），只获取经纬度，更快
            // 如果需要地址信息，可以后续调用 reGeocode API
            option.isNeedAddress = false
            option.httpTimeOut = 30000

            locationClient?.setLocationOption(option)
            locationClient?.setLocationListener { location ->
                mainHandler.post {
                    if (location != null) {
                        if (location.errorCode == 0) {
                            // 只返回基本定位信息（经纬度、精度），不返回地址
                            // 地址信息可以通过后续调用 reGeocode API 获取
                            val locationMap = mapOf(
                                "latitude" to location.latitude,
                                "longitude" to location.longitude,
                                "accuracy" to location.accuracy.toDouble()
                            )
                            result.success(locationMap)
                        } else {
                            result.error(
                                "LOCATION_ERROR",
                                "Location error: ${location.errorCode} - ${location.errorInfo}",
                                null
                            )
                        }
                    } else {
                        result.error("LOCATION_ERROR", "Location is null", null)
                    }
                    locationClient?.stopLocation()
                    locationClient?.onDestroy()
                    locationClient = null
                }
            }
            locationClient?.startLocation()
        } catch (e: Exception) {
            result.error("LOCATION_ERROR", e.message, null)
        }
    }

    private fun reGeocode(latitude: Double, longitude: Double, result: Result) {
        try {
            val geocodeSearch = GeocodeSearch(context)
            geocodeSearch.setOnGeocodeSearchListener(object : GeocodeSearch.OnGeocodeSearchListener {
                override fun onRegeocodeSearched(regeocodeResult: RegeocodeResult?, resultCode: Int) {
                    mainHandler.post {
                        if (resultCode == 1000 && regeocodeResult?.regeocodeAddress != null) {
                            val address = regeocodeResult.regeocodeAddress

                            // 转换 POI 列表
                            val pois = address.pois?.map { poi ->
                                mapOf(
                                    "id" to (poi.poiId ?: ""),
                                    "name" to (poi.title ?: ""),
                                    "type" to poi.typeDes,
                                    "address" to poi.snippet,
                                    "location" to mapOf(
                                        "latitude" to poi.latLonPoint.latitude,
                                        "longitude" to poi.latLonPoint.longitude
                                    ),
                                    "distance" to poi.distance.toDouble()
                                )
                            } ?: emptyList()

                            val resultMap = mapOf(
                                "address" to address.formatAddress,
                                "country" to address.country,
                                "province" to address.province,
                                "city" to address.city,
                                "district" to address.district,
                                "adcode" to address.adCode,
                                "citycode" to address.cityCode,
                                "street" to address.streetNumber?.street,
                                "streetNumber" to address.streetNumber?.number,
                                "township" to address.township,
                                "towncode" to address.towncode,
                                "building" to address.building,
                                "neighborhood" to address.neighborhood,
                                "pois" to pois
                            )
                            result.success(resultMap)
                        } else {
                            result.error("REGEOCODE_ERROR", "ReGeocode failed: $resultCode", null)
                        }
                    }
                }

                override fun onGeocodeSearched(p0: com.amap.api.services.geocoder.GeocodeResult?, p1: Int) {
                    // 地理编码回调，这里不处理
                }
            })

            val query = RegeocodeQuery(
                LatLonPoint(latitude, longitude),
                1000f, // 搜索半径 1000 米
                "" // POI 类型，空字符串表示所有类型
            )
            query.setLatLonType(GeocodeSearch.AMAP)
            query.extensions = "all" // 返回完整信息（包含 POI）
            geocodeSearch.getFromLocationAsyn(query)
        } catch (e: Exception) {
            result.error("REGEOCODE_ERROR", e.message, null)
        }
    }

    private fun searchPoiByKeyword(
        keyword: String,
        city: String?,
        types: String?,
        page: Int,
        pageSize: Int,
        result: Result
    ) {
        try {
            // 使用 PoiSearch.Query 构建查询
            val query = PoiSearch.Query(keyword, types ?: "", city ?: "")
            query.pageNum = page
            query.pageSize = pageSize
            
            val poiSearch = PoiSearch(context, query)
            poiSearch.setOnPoiSearchListener(object : PoiSearch.OnPoiSearchListener {
                override fun onPoiSearched(poiResult: PoiResult?, resultCode: Int) {
                    mainHandler.post {
                        if (resultCode == 1000 && poiResult != null) {
                            val pois = poiResult.pois?.map { poi ->
                                mapOf(
                                    "id" to (poi.poiId ?: ""),
                                    "name" to (poi.title ?: ""),
                                    "type" to poi.typeDes,
                                    "address" to poi.snippet,
                                    "location" to mapOf(
                                        "latitude" to poi.latLonPoint.latitude,
                                        "longitude" to poi.latLonPoint.longitude
                                    ),
                                    "distance" to poi.distance.toDouble()
                                )
                            } ?: emptyList()

                            val totalCount = poiResult.pageCount * pageSize
                            val actualPageCount = poiResult.pageCount
                            val resultMap = mapOf(
                                "pois" to pois,
                                "totalCount" to totalCount,
                                "pageCount" to actualPageCount,
                                "currentPage" to page
                            )
                            result.success(resultMap)
                        } else {
                            result.error("POI_SEARCH_ERROR", "POI search failed: $resultCode", null)
                        }
                    }
                }

                override fun onPoiItemSearched(p0: com.amap.api.services.core.PoiItem?, p1: Int) {
                    // POI 详情搜索回调，这里不使用
                }
            })

            poiSearch.searchPOIAsyn()
        } catch (e: Exception) {
            result.error("POI_SEARCH_ERROR", e.message, null)
        }
    }

    private fun searchPoiAround(
        keyword: String?,
        latitude: Double,
        longitude: Double,
        radius: Int,
        types: String?,
        page: Int,
        pageSize: Int,
        result: Result
    ) {
        try {
            // 使用 PoiSearch.Query 构建查询
            val query = PoiSearch.Query(keyword ?: "", types ?: "")
            query.location = LatLonPoint(latitude, longitude)
            query.pageNum = page
            query.pageSize = pageSize

            val poiSearch = PoiSearch(context, query)
            // 使用 SearchBound 设置搜索半径（在 PoiSearch 对象上设置，而不是 query）
            val bound = PoiSearch.SearchBound(LatLonPoint(latitude, longitude), radius)
            poiSearch.bound = bound
            poiSearch.setOnPoiSearchListener(object : PoiSearch.OnPoiSearchListener {
                override fun onPoiSearched(poiResult: PoiResult?, resultCode: Int) {
                    mainHandler.post {
                        if (resultCode == 1000 && poiResult != null) {
                            val pois = poiResult.pois?.map { poi ->
                                mapOf(
                                    "id" to (poi.poiId ?: ""),
                                    "name" to (poi.title ?: ""),
                                    "type" to poi.typeDes,
                                    "address" to poi.snippet,
                                    "location" to mapOf(
                                        "latitude" to poi.latLonPoint.latitude,
                                        "longitude" to poi.latLonPoint.longitude
                                    ),
                                    "distance" to poi.distance.toDouble()
                                )
                            } ?: emptyList()

                            val totalCount = poiResult.pageCount * pageSize
                            val actualPageCount = poiResult.pageCount
                            val resultMap = mapOf(
                                "pois" to pois,
                                "totalCount" to totalCount,
                                "pageCount" to actualPageCount,
                                "currentPage" to page
                            )
                            result.success(resultMap)
                        } else {
                            result.error("POI_SEARCH_ERROR", "POI search failed: $resultCode", null)
                        }
                    }
                }

                override fun onPoiItemSearched(p0: com.amap.api.services.core.PoiItem?, p1: Int) {
                    // POI 详情搜索回调，这里不使用
                }
            })

            poiSearch.searchPOIAsyn()
        } catch (e: Exception) {
            result.error("POI_SEARCH_ERROR", e.message, null)
        }
    }

    private fun searchInputTips(keyword: String, city: String?, types: String?, result: Result) {
        try {
            val query = InputtipsQuery(keyword, city ?: "")
            query.cityLimit = city != null
            // InputtipsQuery 可能不支持 types 参数，先注释掉
            // if (types != null) {
            //     query.types = types
            // }

            val inputtips = Inputtips(context, query)
            inputtips.setInputtipsListener { tips, resultCode ->
                mainHandler.post {
                    if (resultCode == 1000 && tips != null) {
                        val tipsList = tips.map { tip ->
                            val tipMap = mutableMapOf<String, Any>(
                                "name" to (tip.name ?: "")
                            )
                            tip.address?.let { tipMap["address"] = it }
                            tip.district?.let { tipMap["district"] = it }
                            tip.adcode?.let { tipMap["adcode"] = it }
                            tip.point?.let {
                                tipMap["location"] = mapOf(
                                    "latitude" to it.latitude,
                                    "longitude" to it.longitude
                                )
                            }
                            tip.poiID?.let { tipMap["poiId"] = it }
                            tipMap
                        }
                        result.success(tipsList)
                    } else {
                        result.error("INPUT_TIPS_ERROR", "Input tips search failed: $resultCode", null)
                    }
                }
            }
            inputtips.requestInputtipsAsyn()
        } catch (e: Exception) {
            result.error("INPUT_TIPS_ERROR", e.message, null)
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        locationClient?.onDestroy()
        locationClient = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }
}
