package com.camera_app

import android.content.Context
import android.os.Bundle
import android.util.Log
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.android.camera.sdk.api.IThingIPCCloud
import com.thingclips.smart.android.camera.sdk.bean.CameraVASInspectionParams
import com.thingclips.smart.android.camera.sdk.bean.CameraVASParams
import com.thingclips.smart.android.camera.sdk.constant.ThingIPCConstant
import com.thingclips.smart.api.router.UrlBuilder
import com.thingclips.smart.api.router.UrlRouter
import com.thingclips.smart.camera.base.utils.FamilyManagerUtils
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.OperationCallBack
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class TuyaCloudStorageHandler(
    private val context: Context,
    messenger: BinaryMessenger
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val methodChannel = MethodChannel(messenger, "tuya_cloud_storage")
    private val eventChannel = EventChannel(messenger, "tuya_cloud_storage_event")
    private var eventSink: EventChannel.EventSink? = null

    init {

        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "openPurchasePage" -> {
                val devId = call.argument<String>("deviceId") ?: return result.error("ARGS", "deviceId required", null)
                val homeId = call.argument<Int>("homeId") ?: return result.error("ARGS", "homeId required", null)
                val language = call.argument<String>("language") ?: "en"
                val categoryCode = call.argument<String>("categoryCode") ?: "cloud"

                val cloud: IThingIPCCloud? = ThingIPCSdk.getCloud()
                if (cloud == null) {
                    Log.e("TuyaCloudStorage", "❌ IPC Cloud SDK chưa init.")
                    result.error("CLOUD_SDK_NOT_INIT", "IPC Cloud SDK not initialized", null)
                    return
                }

                // 🔍 Check thiết bị có hỗ trợ Cloud Storage không
                val isSupported = cloud.isSupportCloudStorage(devId)
                Log.d("TuyaCloudStorage", "🌩 Device $devId support cloud? $isSupported")
                if (!isSupported) {
                    eventSink?.success(mapOf("event" to "not_supported", "deviceId" to devId))
                    result.error("NOT_SUPPORT_CLOUD", "Device does not support cloud storage", null)
                    return
                }

                // ✅ Build đúng params theo doc Tuya VAS v2.0
                val categoryCodeConstant = when (categoryCode.lowercase()) {
                    "cloud" -> ThingIPCConstant.CATEGORY_CODE_SECURITY_CLOUD_SERVICE
                    "ai" -> ThingIPCConstant.CATEGORY_CODE_AI_SERVICE
                    "inspection" -> ThingIPCConstant.CATEGORY_CODE_AI_INSPECTION_SERVICE
                    "traffic" -> ThingIPCConstant.CATEGORY_CODE_TRAFFIC_SERVICE
                    else -> ThingIPCConstant.CATEGORY_CODE_SECURITY_CLOUD_SERVICE
                }

                val params = CameraVASParams().apply {
                    this.devId = devId
                    this.spaceId = homeId.toString()
                    this.languageCode = language
                    this.categoryCode = categoryCodeConstant
                    this.hybridType = ThingIPCConstant.HYBRID_TYPE_MINI_APP // ✅ miniapp UI
                }

                Log.d("TuyaCloudStorage", "🛒 Fetching VAS URL for devId=$devId, homeId=$homeId, lang=$language, code=$categoryCodeConstant")

                ThingIPCSdk.getIPCVAS().fetchValueAddedServiceUrl(params, object : OperationCallBack {
                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?, camera: Any?) {
                        Log.d("TuyaCloudStorage", "✅ VAS URL fetched: $data")
                        if (data.isNullOrEmpty()) {
                            result.error("EMPTY_URL", "VAS returned empty URL", null)
                            return
                        }

                        val bundle = Bundle().apply { putString("url", data) }
                        val builder = UrlBuilder(context, "miniApp").putExtras(bundle)
                        UrlRouter.execute(builder)

                        eventSink?.success(mapOf(
                            "event" to "purchase_page_opened",
                            "deviceId" to devId,
                            "url" to data
                        ))
                        result.success(mapOf("success" to true, "url" to data))
                    }

                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int, camera: Any?) {
                        Log.e("TuyaCloudStorage", "❌ Fetch VAS URL failed: code=$errCode")
                        eventSink?.success(mapOf(
                            "event" to "error",
                            "deviceId" to devId,
                            "message" to "VAS fetch failed: $errCode"
                        ))
                        result.error("VAS_FAILED", "code=$errCode", null)
                    }
                })
            }

            "openInspectionReport" -> {
                val devId = call.argument<String>("deviceId") ?: return result.error("ARGS", "deviceId required", null)
                val homeId = call.argument<Long>("homeId") ?: return result.error("ARGS", "homeId required", null)
                val reportId = call.argument<String>("reportId") ?: return result.error("ARGS", "reportId required", null)
                val time = call.argument<Long>("time") ?: 0L
                val language = call.argument<String>("language") ?: "en"

                val params = CameraVASInspectionParams().apply {
                    this.devId = devId
                    this.spaceId = homeId.toString()
                    this.languageCode = language
                    this.time = time
                    this.reportId = reportId
                    this.hybridType = ThingIPCConstant.HYBRID_TYPE_MINI_APP
                }

                ThingIPCSdk.getIPCVAS().fetchInspectionDetailUrl(params, object :
                    OperationCallBack {
                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?, camera: Any?) {
                        val builder = UrlBuilder(context, "miniApp").putExtras(Bundle().apply { putString("url", data) })
                        UrlRouter.execute(builder)
                        eventSink?.success(mapOf("event" to "inspection_page_opened", "deviceId" to devId, "url" to data))
                        result.success(null)
                    }

                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int, camera: Any?) {
                        eventSink?.success(mapOf("event" to "error", "deviceId" to devId, "message" to "Inspection fetch failed: $errCode"))
                        result.error("INSPECTION_FAILED", "code=$errCode", null)
                    }
                })
            }

            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }
}
