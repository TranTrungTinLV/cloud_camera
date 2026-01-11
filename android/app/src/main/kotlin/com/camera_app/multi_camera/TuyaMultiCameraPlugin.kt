package com.camera_app.multi_camera

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Flutter Plugin for multi-camera support
 * Handles MethodChannel and EventChannel communication with Flutter
 * Pattern follows iOS TuyaMultiCameraPlugin
 */
class TuyaMultiCameraPlugin : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        private const val TAG = "TuyaMultiCameraPlugin"
        const val METHOD_CHANNEL_NAME = "tuya_multi_camera"
        const val EVENT_CHANNEL_NAME = "tuya_multi_camera_events"
        const val VIEW_TYPE = "tuya_multi_camera_view"

        private var eventSink: EventChannel.EventSink? = null
        private val mainHandler = Handler(Looper.getMainLooper())

        /**
         * Broadcast event to Flutter
         */
        fun broadcastEvent(event: String, deviceId: String, data: Map<String, Any> = emptyMap()) {
            val sink = eventSink ?: run {
                Log.w(TAG, "⚠️ Event sink is null, cannot broadcast: $event")
                return
            }

            val eventData = mutableMapOf<String, Any>(
                "event" to event,
                "deviceId" to deviceId
            )
            eventData.putAll(data)

            mainHandler.post {
                try {
                    sink.success(eventData)
                    Log.d(TAG, "📤 Broadcast event: $event for $deviceId")
                } catch (e: Exception) {
                    Log.e(TAG, "❌ Failed to send event: ${e.message}")
                }
            }
        }
    }

    private var context: Context? = null
    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null

    fun setup(context: Context, methodChannel: MethodChannel, eventChannel: EventChannel) {
        this.context = context
        this.methodChannel = methodChannel
        this.eventChannel = eventChannel

        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)

        Log.d(TAG, "✅ TuyaMultiCameraPlugin setup complete")
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        Log.d(TAG, "📥 [LIVE_STREAMING] Method call: ${call.method}")

        val ctx = context
        if (ctx == null) {
            Log.e(TAG, "❌ [LIVE_STREAMING] Context is null for ${call.method}")
            result.error("NO_CONTEXT", "Context is null", null)
            return
        }

        when (call.method) {
            "initializeMultiCamera" -> handleInitializeMultiCamera(call, result, ctx)
            "connectMultiCamera" -> handleConnectMultiCamera(call, result, ctx)
            "startMultiPreview" -> handleStartMultiPreview(call, result)
            "stopMultiPreview" -> handleStopMultiPreview(call, result)
            "disconnectMultiCamera" -> handleDisconnectMultiCamera(call, result)
            "disconnectAll" -> handleDisconnectAll(result)
            "createCamera" -> handleCreateCamera(call, result, ctx)
            "removeCamera" -> handleRemoveCamera(call, result)
            "registerVideoViews" -> handleRegisterVideoViews(call, result)
            "unregisterVideoViews" -> handleUnregisterVideoViews(result)
            "swapVideoViews" -> handleSwapVideoViews(call, result)
            "checkVideoSplittingSupport" -> handleCheckVideoSplittingSupport(call, result)
            "getCameraVideoSegmentationModel" -> handleGetCameraVideoSegmentationModel(call, result)
            "getCameraState" -> handleGetCameraState(call, result)
            // "getPreviewStatus" -> handleGetPreviewStatus(result)
            else -> {
                Log.w(TAG, "⚠️ [LIVE_STREAMING] Method not implemented: ${call.method}")
                result.notImplemented()
            }
        }
    }

    private fun handleInitializeMultiCamera(call: MethodCall, result: MethodChannel.Result, ctx: Context) {
        val deviceId = call.argument<String>("deviceId")
        if (deviceId.isNullOrEmpty()) {
            Log.e(TAG, "❌ [LIVE_STREAMING] initializeMultiCamera: Missing deviceId")
            result.error("INVALID_ARGS", "Missing deviceId", null)
            return
        }

        Log.i(TAG, "🚀 [LIVE_STREAMING] initializeMultiCamera: $deviceId")

        val cameraInstance = TuyaMultiCameraManager.getOrCreateCamera(deviceId, ctx)

        // Check if device supports video splitting
        val supportsVideoSplitting = checkVideoSplittingSupport(deviceId)

        val response = mapOf(
            "success" to true,
            "deviceId" to deviceId,
            "supportsVideoSplitting" to supportsVideoSplitting,
            "maxViews" to 4
        )
        Log.d(TAG, "✅ [LIVE_STREAMING] initializeMultiCamera response: $response")
        result.success(response)
    }

    private fun handleConnectMultiCamera(call: MethodCall, result: MethodChannel.Result, ctx: Context) {
        val deviceId = call.argument<String>("deviceId")
        if (deviceId.isNullOrEmpty()) {
            Log.e(TAG, "❌ [LIVE_STREAMING] connectMultiCamera: Missing deviceId")
            result.error("INVALID_ARGS", "Missing deviceId", null)
            return
        }

        Log.i(TAG, "🔌 [LIVE_STREAMING] connectMultiCamera: $deviceId")

        // Camera connection is handled in getOrCreateCamera
        TuyaMultiCameraManager.getOrCreateCamera(deviceId, ctx)

        result.success(mapOf("success" to true))
    }

    private fun handleStartMultiPreview(call: MethodCall, result: MethodChannel.Result) {
        val deviceId = call.argument<String>("deviceId")
        if (deviceId.isNullOrEmpty()) {
            Log.e(TAG, "❌ [LIVE_STREAMING] startMultiPreview: Missing deviceId")
            result.error("INVALID_ARGS", "Missing deviceId", null)
            return
        }

        Log.i(TAG, "▶️ [LIVE_STREAMING] startMultiPreview: $deviceId")

        val instance = TuyaMultiCameraManager.getCamera(deviceId)
        if (instance == null) {
            Log.e(TAG, "❌ [LIVE_STREAMING] startMultiPreview: Camera not found for $deviceId")
            result.error("NOT_FOUND", "Camera not found: $deviceId", null)
            return
        }

        Log.d(TAG, "   ├── isConnected: ${instance.isConnected}")
        Log.d(TAG, "   └── isPreviewing: ${instance.isPreviewing}")

        if (!instance.isConnected) {
            Log.e(TAG, "❌ [LIVE_STREAMING] startMultiPreview: Camera not connected for $deviceId")
            result.error("NOT_CONNECTED", "Camera not connected: $deviceId", null)
            return
        }

        instance.resumePreview()
        result.success(mapOf("success" to true))
    }

    private fun handleStopMultiPreview(call: MethodCall, result: MethodChannel.Result) {
        val deviceId = call.argument<String>("deviceId")
        if (deviceId.isNullOrEmpty()) {
            Log.e(TAG, "❌ [LIVE_STREAMING] stopMultiPreview: Missing deviceId")
            result.error("INVALID_ARGS", "Missing deviceId", null)
            return
        }

        Log.i(TAG, "⏹️ [LIVE_STREAMING] stopMultiPreview: $deviceId")

        val instance = TuyaMultiCameraManager.getCamera(deviceId)
        if (instance == null) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] stopMultiPreview: Camera not found for $deviceId")
            result.success(
                mapOf(
                    "success" to true,
                    "found" to false
                )
            )
            return
        }

        instance.stopPreview()
        result.success(
            mapOf(
                "success" to true,
                "found" to true
            )
        )
    }

    // private fun handleGetPreviewStatus(result: MethodChannel.Result) {
    //     val cameraCount = TuyaMultiCameraManager.getCameraCount()
    //     val previewingCount = TuyaMultiCameraManager.getPreviewingCount()
    //     result.success(
    //         mapOf(
    //             "success" to true,
    //             "cameraCount" to cameraCount,
    //             "previewingCount" to previewingCount
    //         )
    //     )
    // }

    private fun handleDisconnectMultiCamera(call: MethodCall, result: MethodChannel.Result) {
        val deviceId = call.argument<String>("deviceId")
        if (deviceId.isNullOrEmpty()) {
            Log.e(TAG, "❌ [LIVE_STREAMING] disconnectMultiCamera: Missing deviceId")
            result.error("INVALID_ARGS", "Missing deviceId", null)
            return
        }

        Log.i(TAG, "🔌 [LIVE_STREAMING] disconnectMultiCamera: $deviceId")
        // Ensure stopPreview before removing camera (to avoid leaks)
        val instance = TuyaMultiCameraManager.getCamera(deviceId)
        instance?.stopPreview()
        TuyaMultiCameraManager.removeCamera(deviceId)
        result.success(mapOf("success" to true))
    }

    private fun handleDisconnectAll(result: MethodChannel.Result) {
        val cameraCount = TuyaMultiCameraManager.getCameraCount()
        val cameraIds = TuyaMultiCameraManager.getAllCameraIds()
        Log.i(TAG, "🧹 [LIVE_STREAMING] disconnectAll: $cameraCount cameras ($cameraIds)")
        TuyaMultiCameraManager.disconnectAll()
        result.success(mapOf("success" to true, "disconnectedCount" to cameraCount))
    }

    private fun handleCreateCamera(call: MethodCall, result: MethodChannel.Result, ctx: Context) {
        val deviceId = call.argument<String>("deviceId")
        if (deviceId.isNullOrEmpty()) {
            Log.e(TAG, "❌ [LIVE_STREAMING] createCamera: Missing deviceId")
            result.error("INVALID_ARGS", "Missing deviceId", null)
            return
        }

        Log.i(TAG, "🎥 [LIVE_STREAMING] createCamera: $deviceId")
        TuyaMultiCameraManager.getOrCreateCamera(deviceId, ctx)
        result.success(mapOf("success" to true))
    }

    private fun handleRemoveCamera(call: MethodCall, result: MethodChannel.Result) {
        val deviceId = call.argument<String>("deviceId")
        if (deviceId.isNullOrEmpty()) {
            Log.e(TAG, "❌ [LIVE_STREAMING] removeCamera: Missing deviceId")
            result.error("INVALID_ARGS", "Missing deviceId", null)
            return
        }

        Log.i(TAG, "🗑️ [LIVE_STREAMING] removeCamera: $deviceId")
        TuyaMultiCameraManager.removeCamera(deviceId)
        result.success(mapOf("success" to true))
    }

    private fun handleRegisterVideoViews(call: MethodCall, result: MethodChannel.Result) {
        @Suppress("UNCHECKED_CAST")
        val viewIndexPairs = call.argument<List<Map<String, Any>>>("viewIndexPairs")
        Log.d(TAG, "📹 [LIVE_STREAMING] registerVideoViews: ${viewIndexPairs?.size ?: 0} views")
        result.success(mapOf("success" to true))
    }

    private fun handleUnregisterVideoViews(result: MethodChannel.Result) {
        Log.d(TAG, "🗑️ [LIVE_STREAMING] unregisterVideoViews")
        result.success(mapOf("success" to true))
    }

    private fun handleSwapVideoViews(call: MethodCall, result: MethodChannel.Result) {
        val videoIndex1 = call.argument<Int>("videoIndex1") ?: -1
        val videoIndex2 = call.argument<Int>("videoIndex2") ?: -1
        Log.d(TAG, "🔄 [LIVE_STREAMING] swapVideoViews: $videoIndex1 <-> $videoIndex2")
        result.success(mapOf("success" to true))
    }

    private fun handleCheckVideoSplittingSupport(call: MethodCall, result: MethodChannel.Result) {
        val deviceId = call.argument<String>("deviceId")
        if (deviceId.isNullOrEmpty()) {
            Log.e(TAG, "❌ [LIVE_STREAMING] checkVideoSplittingSupport: Missing deviceId")
            result.error("INVALID_ARGS", "Missing deviceId", null)
            return
        }

        val isSupported = checkVideoSplittingSupport(deviceId)
        Log.d(TAG, "📊 [LIVE_STREAMING] checkVideoSplittingSupport($deviceId): $isSupported")
        result.success(mapOf(
            "supported" to isSupported,
            "deviceId" to deviceId
        ))
    }

    private fun handleGetCameraState(call: MethodCall, result: MethodChannel.Result) {
        val deviceId = call.argument<String>("deviceId")
        if (deviceId.isNullOrEmpty()) {
            Log.e(TAG, "❌ [LIVE_STREAMING] getCameraState: Missing deviceId")
            result.error("INVALID_ARGS", "Missing deviceId", null)
            return
        }

        val instance = TuyaMultiCameraManager.getCamera(deviceId)
        if (instance == null) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] getCameraState: Camera not found for $deviceId")
            result.success(mapOf("found" to false, "deviceId" to deviceId))
            return
        }

        val state = instance.getState()
        Log.d(TAG, "📊 [LIVE_STREAMING] getCameraState($deviceId): $state")
        result.success(state + mapOf("found" to true))
    }

    private fun checkVideoSplittingSupport(deviceId: String): Boolean {
        // ✅ Use centralized VideoSplitUtils
        return com.camera_app.utils.VideoSplitUtils.isSupportVideoSegmentation(deviceId)
    }

    /**
     * Get camera video segmentation model (multi-lens split info)
     * Returns JSON protocol with split_info for each lens
     */
    private fun handleGetCameraVideoSegmentationModel(call: MethodCall, result: MethodChannel.Result) {
        val deviceId = call.argument<String>("deviceId")
        if (deviceId.isNullOrEmpty()) {
            Log.e(TAG, "❌ [LIVE_STREAMING] getCameraVideoSegmentationModel: Missing deviceId")
            result.error("INVALID_ARGS", "Missing deviceId", null)
            return
        }

        try {
            val cameraInstance = ThingIPCSdk.getCameraInstance()
            val config = cameraInstance?.getCameraConfig(deviceId)

            if (config == null) {
                Log.w(TAG, "⚠️ [LIVE_STREAMING] getCameraVideoSegmentationModel: Config not found for $deviceId")
                result.success(mapOf(
                    "supported" to false,
                    "deviceId" to deviceId,
                    "splitInfo" to null
                ))
                return
            }

            val isSupported = config.isSupportVideoSegmentation
            val segmentationModel = config.cameraVideoSegmentationModel

            Log.d(TAG, "📊 [LIVE_STREAMING] Video segmentation for $deviceId:")
            Log.d(TAG, "   ├── supported: $isSupported")
            Log.d(TAG, "   └── model: $segmentationModel")

            if (!isSupported || segmentationModel == null) {
                result.success(mapOf(
                    "supported" to isSupported,
                    "deviceId" to deviceId,
                    "splitInfo" to null,
                    "totalSplitNum" to 0
                ))
                return
            }

            // Parse ThingVideoSplitInfo to map
            val splitInfoList = segmentationModel.split_info?.map { info ->
                mapOf(
                    "index" to info.index,
                    "type" to info.type,
                    "resPos" to info.res_pos
                )
            } ?: emptyList()

            val alignInfo = segmentationModel.align_info?.let { align ->
                mapOf(
                    "alignType" to align.align_type,
                    "alignGroup" to align.align_group,
                    "localizerGroup" to align.localizer_group
                )
            }

            val responseData = mapOf(
                "supported" to true,
                "deviceId" to deviceId,
                "totalSplitNum" to (segmentationModel.total_split_num ?: splitInfoList.size),
                "splitInfo" to splitInfoList,
                "alignInfo" to alignInfo
            )

            Log.d(TAG, "✅ [LIVE_STREAMING] getCameraVideoSegmentationModel response: $responseData")
            result.success(responseData)

        } catch (e: Exception) {
            Log.e(TAG, "❌ [LIVE_STREAMING] getCameraVideoSegmentationModel exception: ${e.message}")
            result.error("GET_SEGMENTATION_FAILED", e.message, null)
        }
    }

    // EventChannel.StreamHandler implementation
    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
        Log.d(TAG, "📡 Event channel listener started")
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
        Log.d(TAG, "📡 Event channel listener cancelled")
    }

    /**
     * Dispose plugin and release all camera resources and event channels.
     * Call this when Flutter engine is destroyed.
     */
    fun dispose() {
        Log.d(TAG, "🧹 [LIVE_STREAMING] dispose plugin")

        // Stop & disconnect all cameras (same as Swift)
        TuyaMultiCameraManager.disconnectAll()

        // Clear channels and event sink
        methodChannel?.setMethodCallHandler(null)
        eventChannel?.setStreamHandler(null)
        eventSink = null

        context = null
    }

}
