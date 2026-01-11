package com.camera_app.cloud_playback
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.home.sdk.callback.IThingResultCallback
import com.thingclips.smart.android.camera.sdk.bean.CloudStatusBean
import com.thingclips.smart.camera.middleware.cloud.bean.CloudDayBean
import com.thingclips.smart.camera.middleware.cloud.bean.TimePieceBean
import com.thingclips.smart.camera.middleware.cloud.bean.TimeRangeBean
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.OperationCallBack
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.OperationDelegateCallBack
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.ProgressCallBack
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.AbsP2pCameraListener
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.IRegistorIOTCListener
import com.thingclips.smart.camera.ipccamerasdk.cloud.IThingCloudCamera
import com.thingclips.smart.android.network.Business
import com.thingclips.smart.android.network.http.BusinessResponse
import com.thingclips.smart.camera.ipccamerasdk.cloud.CloudBusiness
import com.alibaba.fastjson.JSONObject
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

/**
 * Tuya Cloud Playback Plugin - Full Implementation
 * Based on Tuya Cloud Storage documentation
 */
class TuyaCloudPlaybackPlugin(
    private val context: Context,
    messenger: BinaryMessenger
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        private const val TAG = "TuyaCloudPlayback"
        private const val METHOD_CHANNEL = "tuya_cloud_playback"
        private const val EVENT_CHANNEL = "tuya_cloud_playback_event"

        // Cloud status codes
        const val STATUS_NOT_PURCHASED = 10001
        const val STATUS_ACTIVE = 10010
        const val STATUS_EXPIRED = 10011
    }

    private val methodChannel = MethodChannel(messenger, METHOD_CHANNEL)
    private val eventChannel = EventChannel(messenger, EVENT_CHANNEL)
    private var eventSink: EventChannel.EventSink? = null

    // Use shared cloud camera from manager
    private val cloudCamera: IThingCloudCamera?
        get() = CloudCameraManager.cloudCamera

    var cloudRenderViewFactory: CloudRenderViewFactory? = null
    private var currentDevId: String? = null
    private var isPlaying = false
    private var isPaused = false

    // Progress timer for sending tick events (like iOS)
    private var progressTimer: java.util.Timer? = null
    private var playbackStartTime: Long = 0
    private var playbackZeroClock: Long = 0
    private var systemStartTime: Long = 0

    // 🔥 AUTO-RECONNECT: Saved position and state for cloud playback
    private var savedCloudPlaybackPosition: Long = 0L
    private var savedCloudPlaybackEndTime: Long = 0L
    private var savedCloudPlaybackIsEvent: Boolean = false
    private var cloudReconnectAttempts = 0
    private val MAX_CLOUD_RECONNECT_ATTEMPTS = 5
    private val reconnectHandler = Handler(Looper.getMainLooper())

    // Handler for main thread UI operations
    private val mainHandler = Handler(Looper.getMainLooper())

    // Retryable cloud session errors (same as P2P)
    private val retryableCloudErrors = setOf(-3, -105, -12, -13, -14, -19, -33, -38, -39, -100)

    init {
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
        Log.d(TAG, "🌩 TuyaCloudPlaybackPlugin initialized")
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            // Cloud status - with iOS aliases
            "checkCloudSupport" -> handleIsSupportCloudStorage(call, result)
            "queryCloudServiceStatus", "fetchCloudState" -> handleQueryCloudServiceStatus(call, result)
            "getCloudDays", "loadCloudData", "reloadCloudDays" -> handleGetCloudDays(call, result)
            "getTimeLineInfo", "getCloudTimeline" -> handleGetTimeLineInfo(call, result)
            "getMotionDetectionInfo", "getCloudTimeEvents" -> handleGetMotionDetectionInfo(call, result)

            // Cloud device management
            "createCloudDevice" -> handleCreateCloudDevice(call, result)
            "deinitCloudCamera" -> handleDeinitCloudCamera(result)
            "destroyCloudCamera", "destroy" -> handleDestroyCloudCamera(result)
            "destroyAll" -> {
                handleDestroyCloudCamera(result)
            }
            "startCloudRecordLocalMP4" -> startCloudRecordLocalMP4(call,result)
            "stopCloudRecordLocalMP4" -> stopCloudRecordLocalMP4(result)

            // Playback controls
            "playCloudVideo" -> handlePlayCloudVideo(call, result)
            "pauseCloudVideo" -> handlePauseCloudVideo(result)
            "resumeCloudVideo" -> handleResumeCloudVideo(result)
            "stopCloudVideo" -> handleStopCloudVideo(result)

            // Audio & Speed - with iOS aliases
            "setCloudMute", "setMute" -> handleSetCloudMute(call, result)
            "getCloudMute", "isMuted" -> handleGetCloudMute(result)
            "setPlayCloudDataSpeed", "setPlaybackSpeed" -> handleSetPlayCloudDataSpeed(call, result)

            // Screenshot - with iOS aliases
            "snapshot", "takeSnapshot" -> handleSnapshot(call, result)

            // Download (Basic implementation)
            "downloadCloudVideo" -> handleDownloadCloudVideo(call, result)
            "cancelDownload" -> handleStopDownloadCloudVideo(call, result)
            "pauseDownload", "resumeDownload" -> result.notImplemented() // TODO

            // Delete
            "deleteCloudVideo" -> handleDeleteCloudVideo(call, result)
            "deleteAllDayCloudVideo" -> result.notImplemented() // TODO

            else -> result.notImplemented()
        }
    }

    // ==================== Cloud Storage Status ====================

    private fun handleIsSupportCloudStorage(call: MethodCall, result: MethodChannel.Result) {
        val devId = call.argument<String>("devId")
            ?: return result.error("ARGS", "devId required", null)

        val cloud = ThingIPCSdk.getCloud()
        if (cloud == null) {
            result.error("SDK_ERROR", "Cloud SDK not initialized", null)
            return
        }

        val isSupported = cloud.isSupportCloudStorage(devId)
        Log.d(TAG, "🌩 Device $devId supports cloud: $isSupported")
        // Return Map matching iOS format
        result.success(mapOf(
            "isSupported" to isSupported,
            "deviceId" to devId
        ))
    }


    private fun bindCloudRenderViewOrThrow() {
        val factory = cloudRenderViewFactory
            ?: throw IllegalStateException("cloudRenderViewFactory chưa được gán từ MainActivity")

        val renderView = factory.lastRenderView
            ?: throw IllegalStateException("Cloud render view chưa được tạo. Flutter phải build AndroidView trước.")

        // IMPORTANT: renderView phải implement IRegistorIOTCListener
        // generateCloudCameraView nhận IRegistorIOTCListener, nhưng Kotlin type ở đây là View,
        // nên ta cast runtime để bắt lỗi sớm.
        try {
            val iotcListener = renderView as IRegistorIOTCListener
            cloudCamera?.generateCloudCameraView(iotcListener)
            Log.d(TAG, "✅ generateCloudCameraView OK: ${renderView.javaClass.name}")
        } catch (e: Throwable) {
            throw IllegalStateException(
                "Render view (${renderView.javaClass.name}) không implement IRegistorIOTCListener. " +
                        "Bạn phải chọn đúng view của Tuya SDK implement interface này.",
                e
            )
        }
    }

    private fun handleQueryCloudServiceStatus(call: MethodCall, result: MethodChannel.Result) {
        val devId = call.argument<String>("devId")
            ?: return result.error("ARGS", "devId required", null)

        ensureCloudCamera()

        cloudCamera?.queryCloudServiceStatus(devId, object : IThingResultCallback<CloudStatusBean> {
            override fun onSuccess(statusBean: CloudStatusBean?) {
                val status = statusBean?.status ?: -1
                val stateString = cloudStatusToString(status)
                Log.d(TAG, "✅ Cloud status for $devId: $status -> $stateString")

                // Return Map matching iOS format (state, stateCode, deviceId)
                val statusMap = mapOf(
                    "state" to stateString,
                    "stateCode" to status,
                    "deviceId" to devId
                )
                result.success(statusMap)
            }

            override fun onError(errorCode: String?, errorMessage: String?) {
                Log.e(TAG, "❌ Query cloud status error: $errorCode - $errorMessage")
                result.error("QUERY_ERROR", errorMessage, errorCode)
            }
        })
    }

    // ==================== Cloud Days & Timeline ====================

    private fun handleGetCloudDays(call: MethodCall, result: MethodChannel.Result) {
        val devId = call.argument<String>("devId")
            ?: return result.error("ARGS", "devId required", null)
        val timezoneId = call.argument<String>("timezoneId")
            ?: TimeZone.getDefault().id

        ensureCloudCamera()

        // 🔥 Ensure cloud device is created before any cloud operations
        if (currentDevId != devId) {
            Log.d(TAG, "📦 Creating cloud device for $devId before query")
            val cachePath = context.cacheDir.absolutePath
            cloudCamera?.createCloudDevice(cachePath, devId)
            currentDevId = devId
            CloudCameraManager.markInitialized(devId)
        }

        // First query cloud status to get correct state
        cloudCamera?.queryCloudServiceStatus(devId, object : IThingResultCallback<CloudStatusBean> {
            override fun onSuccess(statusBean: CloudStatusBean?) {
                val statusCode = statusBean?.status ?: -1
                val stateString = cloudStatusToString(statusCode)

                // Then get cloud days
                cloudCamera?.getCloudDays(devId, timezoneId, object : IThingResultCallback<MutableList<CloudDayBean>> {
                    override fun onSuccess(days: MutableList<CloudDayBean>?) {
                        Log.d(TAG, "✅ Cloud days for $devId: ${days?.size ?: 0} days (status: $statusCode)")

                        val daysList = days?.map { day: CloudDayBean ->
                            // Log all available fields for debugging
                            Log.d(TAG, "📅 Day: ${day.uploadDay}")
                            Log.d(TAG, "   - currentStartDayTime: ${day.currentStartDayTime}")
                            Log.d(TAG, "   - currentDayEndTime: ${day.currentDayEndTime}")

                            // Calculate timestamp from uploadDay string (format: yyyy-MM-dd)
                            val timestamp = try {
                                val sdf = java.text.SimpleDateFormat("yyyy-MM-dd", java.util.Locale.getDefault())
                                sdf.timeZone = TimeZone.getDefault()
                                val date = sdf.parse(day.uploadDay ?: "")
                                (date?.time ?: 0L) / 1000  // Convert ms to seconds
                            } catch (e: Exception) {
                                Log.e(TAG, "   ❌ Failed to parse uploadDay: ${e.message}")
                                0L
                            }

                            Log.d(TAG, "   - calculated timestamp: $timestamp")

                            mapOf<String, Any>(
                                "uploadDay" to (day.uploadDay ?: ""),
                                "timestamp" to timestamp,
                                "currentDayStart" to (day.currentStartDayTime ?: 0L),
                                "currentDayEnd" to (day.currentDayEndTime ?: 0L),
                                "sumDuration" to 0
                            )
                        } ?: emptyList()

                        // Return Map matching iOS format
                        result.success(mapOf(
                            "state" to stateString,
                            "stateCode" to statusCode,
                            "cloudDays" to daysList,
                            "deviceId" to devId
                        ))
                    }

                    override fun onError(errorCode: String?, errorMessage: String?) {
                        Log.e(TAG, "❌ Get cloud days error: $errorCode - $errorMessage")
                        result.error("DAYS_ERROR", errorMessage, errorCode)
                    }
                })
            }

            override fun onError(errorCode: String?, errorMessage: String?) {
                Log.e(TAG, "❌ Query cloud status error: $errorCode - $errorMessage")
                result.error("STATUS_ERROR", errorMessage, errorCode)
            }
        })
    }

    /**
     * Convert Android cloud status code to iOS-compatible state string
     * iOS returns: valid_data, no_service, no_data, expired_data, expired_no_data
     */
    private fun cloudStatusToString(statusCode: Int): String {
        return when (statusCode) {
            STATUS_ACTIVE -> "valid_data"
            STATUS_NOT_PURCHASED -> "no_service"
            STATUS_EXPIRED -> "expired_data"
            else -> "unknown"
        }
    }

    private fun handleGetTimeLineInfo(call: MethodCall, result: MethodChannel.Result) {
        val devId = call.argument<String>("devId")
            ?: return result.error("ARGS", "devId required", null)

        // Accept iOS style (dayTimestamp) or Android style (timeGT/timeLT)
        val dayTimestamp = call.argument<Number>("dayTimestamp")?.toLong()
        val timeGT: Long
        val timeLT: Long

        if (dayTimestamp != null) {
            // iOS style: dayTimestamp is start of day Unix timestamp
            // Calculate start and end of that day
            timeGT = dayTimestamp
            timeLT = dayTimestamp + 86400 // + 24 hours in seconds
        } else {
            // Android style: explicit timeGT and timeLT
            timeGT = call.argument<Number>("timeGT")?.toLong()
                ?: return result.error("ARGS", "dayTimestamp or timeGT required", null)
            timeLT = call.argument<Number>("timeLT")?.toLong()
                ?: return result.error("ARGS", "dayTimestamp or timeLT required", null)
        }

        ensureCloudCamera()

        // 🔥 CRITICAL: Ensure cloud device is created before querying timeline
        // Error -1360 means "configCloudDataTags error" - device not initialized
        if (currentDevId != devId) {
            Log.d(TAG, "📦 Creating cloud device for $devId before timeline query")
            val cachePath = context.cacheDir.absolutePath
            cloudCamera?.createCloudDevice(cachePath, devId)
            currentDevId = devId
        }

        Log.d(TAG, "📅 Getting timeline for $devId from $timeGT to $timeLT")

        cloudCamera?.getTimeLineInfo(devId, timeGT, timeLT, object : IThingResultCallback<MutableList<TimePieceBean>> {
            override fun onSuccess(pieces: MutableList<TimePieceBean>?) {
                Log.d(TAG, "✅ Timeline info for $devId: ${pieces?.size ?: 0} pieces")

                val piecesList = pieces?.mapIndexed { index, piece: TimePieceBean ->
                    // 🔍 DEBUG: Log each piece's raw values
                    Log.d(TAG, "📦 Piece[$index]: startTime=${piece.startTime}, endTime=${piece.endTime}")

                    mapOf<String, Any>(
                        "startTime" to (piece.startTime ?: 0L),
                        "endTime" to (piece.endTime ?: 0L),
                        "playTime" to 0
                    )
                } ?: emptyList()

                // Return Map matching iOS format
                result.success(mapOf(
                    "timePieces" to piecesList,
                    "deviceId" to devId
                ))
            }

            override fun onError(errorCode: String?, errorMessage: String?) {
                Log.e(TAG, "❌ Get timeline error: $errorCode - $errorMessage")
                result.error("TIMELINE_ERROR", errorMessage, errorCode)
            }
        })
    }

    private fun handleGetMotionDetectionInfo(call: MethodCall, result: MethodChannel.Result) {
        val devId = call.argument<String>("devId")
            ?: return result.error("ARGS", "devId required", null)

        // Accept iOS style (dayTimestamp) or Android style (timeGT/timeLT)
        val dayTimestamp = call.argument<Number>("dayTimestamp")?.toLong()
        val timeGT: Long
        val timeLT: Long

        if (dayTimestamp != null) {
            timeGT = dayTimestamp
            timeLT = dayTimestamp + 86400
        } else {
            timeGT = call.argument<Number>("timeGT")?.toLong()
                ?: return result.error("ARGS", "dayTimestamp or timeGT required", null)
            timeLT = call.argument<Number>("timeLT")?.toLong()
                ?: return result.error("ARGS", "dayTimestamp or timeLT required", null)
        }

        val offset = call.argument<Int>("offset") ?: 0
        val limit = call.argument<Int>("limit") ?: -1

        ensureCloudCamera()

        if (currentDevId != devId) {
            val cachePath = context.cacheDir.absolutePath
            cloudCamera?.createCloudDevice(cachePath, devId)
            currentDevId = devId
        }

        // Get Cloud Secret Key first to support EncryptedImage
        val cloudBusiness = CloudBusiness()
        cloudBusiness.getCloudSecret(devId, object : Business.ResultListener<JSONObject> {
            override fun onSuccess(bizResponse: BusinessResponse?, bizResult: JSONObject?, apiName: String?) {
                val encryptKey = bizResult?.getString("encryptKey") ?: ""
                Log.d(TAG, "🔑 Got cloud secret for events: ${encryptKey.take(5)}...")

                queryMotionEvents(devId, timeGT, timeLT, offset, limit, encryptKey, result)
            }

            override fun onFailure(bizResponse: BusinessResponse?, bizResult: JSONObject?, apiName: String?) {
                Log.e(TAG, "❌ Failed to get cloud secret for events: ${bizResponse?.errorMsg}")
                // Try query anyway without key (images might fail to load)
                queryMotionEvents(devId, timeGT, timeLT, offset, limit, "", result)
            }
        })
    }

    private fun queryMotionEvents(
        devId: String,
        timeGT: Long,
        timeLT: Long,
        offset: Int,
        limit: Int,
        encryptKey: String,
        result: MethodChannel.Result
    ) {
        cloudCamera?.getMotionDetectionInfo(devId, timeGT, timeLT, offset, limit,
            object : IThingResultCallback<MutableList<TimeRangeBean>> {
                override fun onSuccess(events: MutableList<TimeRangeBean>?) {
                    Log.d(TAG, "✅ Motion events for $devId: ${events?.size ?: 0} events")

                    val eventsList = events?.map { event: TimeRangeBean ->
                        // Append key to URL for EncryptedImage widget: url@key
                        val snapshotUrl = if (event.snapshotUrl != null && encryptKey.isNotEmpty()) {
                            "${event.snapshotUrl}@$encryptKey"
                        } else {
                            event.snapshotUrl
                        }
                        mapOf<String, Any?>(
                            "describe" to event.describe,
                            "startTime" to event.startTime,
                            "endTime" to event.endTime,
                            "snapshotUrl" to snapshotUrl,
                            "isEncrypted" to (encryptKey.isNotEmpty() && event.snapshotUrl != null)
                        )
                    } ?: emptyList()

                    result.success(mapOf(
                        "timeEvents" to eventsList,
                        "deviceId" to devId
                    ))
                }

                override fun onError(errorCode: String?, errorMessage: String?) {
                    Log.e(TAG, "❌ Get motion events error: $errorCode - $errorMessage")
                    result.error("MOTION_ERROR", errorMessage, errorCode)
                }
            })
    }

    // ==================== Cloud Device Management ====================

    private fun handleCreateCloudDevice(call: MethodCall, result: MethodChannel.Result) {
        val devId = call.argument<String>("devId")
            ?: return result.error("ARGS", "devId required", null)
        val cachePath = call.argument<String>("cachePath")
            ?: context.cacheDir.absolutePath

        ensureCloudCamera()

        try {
            // Create cloud device
            cloudCamera?.createCloudDevice(cachePath, devId)
            currentDevId = devId

            // Register P2P listener for video frames with auto-reconnect support
            cloudCamera?.registorOnP2PCameraListener(object : AbsP2pCameraListener() {
                override fun onSessionStatusChanged(camera: Any?, sessionId: Int, sessionStatus: Int) {
                    super.onSessionStatusChanged(camera, sessionId, sessionStatus)
                    Log.d(TAG, "📡 Cloud session status: $sessionStatus for devId=$devId")

                    when {
                        sessionStatus == 0 -> {
                            Log.d(TAG, "✅ Cloud session connected")
                            sendEvent("cloud_session_connected", mapOf("deviceId" to devId))
                        }
                        sessionStatus in retryableCloudErrors -> {
                            // 🔥 AUTO-RECONNECT: Handle retryable errors
                            Log.w(TAG, "⚠️ Cloud session error $sessionStatus - triggering auto-reconnect")

                            // Save current playback position
                            saveCloudPlaybackPosition()

                            // Stop timer and reset state
                            stopProgressTimer()
                            isPlaying = false
                            isPaused = false

                            // Notify Flutter
                            sendEvent("cloud_reconnecting", mapOf(
                                "deviceId" to devId,
                                "reason" to getSessionErrorMessage(sessionStatus)
                            ))

                            // Attempt reconnect
                            attemptCloudReconnect(devId)
                        }
                        sessionStatus < 0 -> {
                            // Non-retryable error
                            Log.e(TAG, "❌ Cloud session error (non-retryable): $sessionStatus")
                            sendEvent("cloud_session_error", mapOf(
                                "deviceId" to devId,
                                "code" to sessionStatus,
                                "message" to getSessionErrorMessage(sessionStatus)
                            ))
                        }
                    }
                }
            })

            bindCloudRenderViewOrThrow()

            Log.d(TAG, "✅ Cloud device created for $devId")
            result.success(mapOf("success" to true, "deviceId" to devId))
        } catch (e: Exception) {
            Log.e(TAG, "❌ Create cloud device error: ${e.message}")
            result.error("CREATE_ERROR", e.message, null)
        }
    }

    private fun handleDeinitCloudCamera(result: MethodChannel.Result) {
        try {
            cloudCamera?.removeOnP2PCameraListener()
            cloudCamera?.deinitCloudCamera()

            // 🔥 CRITICAL: Reset state for re-entry without destroying
            CloudCameraManager.resetForReentry()

            Log.d(TAG, "♻️ Cloud camera deinitialized and ready for re-entry")
            result.success(mapOf("success" to true))
        } catch (e: Exception) {
            Log.e(TAG, "❌ Deinit error: ${e.message}")
            result.error("DEINIT_ERROR", e.message, null)
        }
    }

    private fun handleDestroyCloudCamera(result: MethodChannel.Result) {
        try {
            CloudCameraManager.destroy()
            currentDevId = null
            isPlaying = false
            isPaused = false
            Log.d(TAG, "🗑 Cloud camera destroyed")
            result.success(mapOf("success" to true))
        } catch (e: Exception) {
            Log.e(TAG, "❌ Destroy error: ${e.message}")
            result.error("DESTROY_ERROR", e.message, null)
        }
    }

    // ==================== Cloud Playback Control ====================

    private fun handlePlayCloudVideo(call: MethodCall, result: MethodChannel.Result) {
        val devId = call.argument<String>("devId")
            ?: call.argument<String>("deviceId")
            ?: return result.error("ARGS", "devId required", null)
        val startTime = call.argument<Number>("startTime")?.toLong()
            ?: return result.error("ARGS", "startTime required", null)
        val endTime = call.argument<Number>("endTime")?.toLong()
            ?: return result.error("ARGS", "endTime required", null)
        val isEvent = call.argument<Boolean>("isEvent") ?: false

        ensureCloudCamera()

        if (cloudCamera == null) {
            result.error("NOT_INIT", "Cloud camera not initialized.", null)
            return
        }

        // 🔥 Ensure cloud device is created (same as query methods)
        if (currentDevId != devId) {
            Log.d(TAG, "📦 Creating cloud device for $devId before playback")
            val cachePath = context.cacheDir.absolutePath
            cloudCamera?.createCloudDevice(cachePath, devId)

            // Register P2P listener for playback events
            cloudCamera?.registorOnP2PCameraListener(object : AbsP2pCameraListener() {
                override fun onSessionStatusChanged(camera: Any?, sessionId: Int, sessionStatus: Int) {
                    super.onSessionStatusChanged(camera, sessionId, sessionStatus)
                    Log.d(TAG, "📡 Cloud session status changed: $sessionStatus")
                    sendEvent("session_status", mapOf("status" to sessionStatus))
                }
            })

            currentDevId = devId
        }

        // Log view bound status (informational only, not blocking)
        Log.d(TAG, "📊 View status - isViewBound: ${CloudCameraManager.isViewBound}")

        // Update current device ID tracking
        currentDevId = devId

        // Get cloud secret then play
        // Error -2001 means "authentication information for cloud storage is empty"
        val cloudBusiness = CloudBusiness()
        cloudBusiness.getCloudSecret(devId, object : Business.ResultListener<JSONObject> {
            override fun onFailure(bizResponse: BusinessResponse?, bizResult: JSONObject?, apiName: String?) {
                Log.e(TAG, "❌ Failed to get cloud secret: ${bizResponse?.errorMsg}")
                // Try to play anyway, might work if already authenticated
                startCloudPlayback(devId, startTime, endTime, isEvent, result)
            }

            override fun onSuccess(bizResponse: BusinessResponse?, bizResult: JSONObject?, apiName: String?) {
                val encryptKey = bizResult?.getString("encryptKey") ?: ""
                Log.d(TAG, "✅ Got cloud secret, encryptKey: ${encryptKey.take(10)}...")
                startCloudPlayback(devId, startTime, endTime, isEvent, result)
            }
        })
    }

    private fun startCloudPlayback(
        devId: String,
        startTime: Long,
        endTime: Long,
        isEvent: Boolean,
        result: MethodChannel.Result,
        retryCount: Int = 0
    ) {
        val maxRetries = 5
        val retryDelayMs = 500L

        // 🔥 CRITICAL: Wait for view to be bound before playback
        // View's generateCloudCameraView must complete for video to render
        if (!CloudCameraManager.isViewBound) {
            if (retryCount < maxRetries) {
                Log.w(TAG, "⏳ View not bound yet, retrying in ${retryDelayMs}ms (attempt ${retryCount + 1}/$maxRetries)")
                mainHandler.postDelayed({
                    startCloudPlayback(devId, startTime, endTime, isEvent, result, retryCount + 1)
                }, retryDelayMs)
                return
            } else {
                Log.e(TAG, "❌ View still not bound after $maxRetries retries, trying to play anyway...")
            }
        }

        // Debug: Log play parameters
        Log.d(TAG, "▶️ Playing cloud video:")
        Log.d(TAG, "   - devId: $devId")
        Log.d(TAG, "   - startTime: $startTime (${java.util.Date(startTime * 1000)})")
        Log.d(TAG, "   - endTime: $endTime (${java.util.Date(endTime * 1000)})")
        Log.d(TAG, "   - isEvent: $isEvent")
        Log.d(TAG, "   - cloudCamera: $cloudCamera")
        Log.d(TAG, "   - isViewBound: ${CloudCameraManager.isViewBound}")

        // Validate startTime/endTime
        if (startTime <= 0 || endTime <= 0) {
            Log.e(TAG, "❌ Invalid startTime/endTime! Cannot play with 0 timestamps")
            result.error("INVALID_TIME", "startTime and endTime must be > 0. Got: startTime=$startTime, endTime=$endTime", null)
            return
        }

        // 🔥 Store playback info for progress timer (like iOS)
        playbackStartTime = startTime
        // Calculate zeroClock (midnight of the day in seconds)
        val calendar = java.util.Calendar.getInstance()
        calendar.timeInMillis = startTime * 1000
        calendar.set(java.util.Calendar.HOUR_OF_DAY, 0)
        calendar.set(java.util.Calendar.MINUTE, 0)
        calendar.set(java.util.Calendar.SECOND, 0)
        calendar.set(java.util.Calendar.MILLISECOND, 0)
        playbackZeroClock = calendar.timeInMillis / 1000

        // 🔥 AUTO-RECONNECT: Save playback info for resume after reconnect
        savedCloudPlaybackEndTime = endTime
        savedCloudPlaybackIsEvent = isEvent

        cloudCamera?.playCloudDataWithStartTime(startTime, endTime, isEvent,
            // Play callback
            object : OperationCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?, camera: Any?) {
                    Log.d(TAG, "✅ Cloud playback started: $data")
                    isPlaying = true
                    isPaused = false
                    startProgressTimer() // 🔥 Start sending tick events

                    sendEvent("cloud_playback_response", mapOf(
                        "deviceId" to currentDevId,
                        "success" to true
                    ))
                    result.success(mapOf("success" to true, "deviceId" to currentDevId))
                }

                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int, camera: Any?) {
                    Log.e(TAG, "❌ Cloud playback failed: $errCode")
                    sendEvent("cloud_playback_response", mapOf(
                        "deviceId" to currentDevId,
                        "success" to false,
                        "errorCode" to errCode
                    ))
                    result.error("PLAY_FAILED", "Không thể phát video cloud. Error code: $errCode", null)
                }
            },
            // Play finished callback
            object : OperationCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?, camera: Any?) {
                    Log.d(TAG, "✅ Cloud playback completed")
                    isPlaying = false
                    stopProgressTimer() // 🔥 Stop tick events
                    sendEvent("cloud_playback_finished", mapOf(
                        "deviceId" to currentDevId,
                        "finishCode" to 0
                    ))
                }

                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int, camera: Any?) {
                    Log.e(TAG, "❌ Cloud playback completion error: $errCode")
                    sendEvent("cloud_playback_finished", mapOf(
                        "deviceId" to currentDevId,
                        "finishCode" to errCode
                    ))
                }
            })
    }

    private fun handlePauseCloudVideo(result: MethodChannel.Result) {
        if (cloudCamera == null) {
            result.error("NOT_INIT", "Cloud camera not initialized", null)
            return
        }

        cloudCamera?.pausePlayCloudVideo(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d(TAG, "⏸ Cloud video paused")
                isPaused = true
                stopProgressTimer() // 🔥 Stop tick events while paused
                sendEvent("cloud_playback_paused", mapOf("deviceId" to currentDevId))
                result.success(mapOf("success" to true))
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e(TAG, "❌ Pause error: $errCode")
                result.error("PAUSE_FAILED", "Không thể tạm dừng. Error code: $errCode", null)
            }
        })
    }

    private fun handleResumeCloudVideo(result: MethodChannel.Result) {
        if (cloudCamera == null) {
            result.error("NOT_INIT", "Cloud camera not initialized", null)
            return
        }

        cloudCamera?.resumePlayCloudVideo(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d(TAG, "▶️ Cloud video resumed")
                isPaused = false
                startProgressTimer() // 🔥 Resume tick events
                sendEvent("cloud_playback_resumed", mapOf("deviceId" to currentDevId))
                result.success(mapOf("success" to true))
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e(TAG, "❌ Resume error: $errCode")
                result.error("RESUME_FAILED", "Không thể tiếp tục. Error code: $errCode", null)
            }
        })
    }

    private fun handleStopCloudVideo(result: MethodChannel.Result) {
        if (cloudCamera == null) {
            result.error("NOT_INIT", "Cloud camera not initialized", null)
            return
        }
        cloudCamera?.stopPlayCloudVideo(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d(TAG, "⏹ Cloud video stopped")
                isPlaying = false
                isPaused = false
                stopProgressTimer() // 🔥 Stop tick events
                sendEvent("cloud_playback_stopped", mapOf("deviceId" to currentDevId))
                result.success(mapOf("success" to true))
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e(TAG, "❌ Stop error: $errCode")
                result.error("STOP_FAILED", "Không thể dừng. Error code: $errCode", null)
            }
        })
    }

    // ==================== Audio & Speed Control ====================

    private fun handleSetCloudMute(call: MethodCall, result: MethodChannel.Result) {
        // Support both Int (0/1) and Boolean (false/true) from Flutter
        // iOS uses boolean, Tuya Android SDK uses Int (1=Mute, 0=Unmute)
        val muteVal = call.argument<Any>("mute")
        val muteInt = when (muteVal) {
            is Boolean -> if (muteVal) 1 else 0
            is Int -> muteVal
            else -> 0
        }

        if (cloudCamera == null) {
            result.error("NOT_INIT", "Cloud camera not initialized", null)
            return
        }

        cloudCamera?.setCloudMute(muteInt, object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d(TAG, "🔇 Cloud mute set to: $muteInt")
                sendEvent("cloud_mute_changed", mapOf(
                    "deviceId" to currentDevId,
                    "isMuted" to (muteInt == 1)
                ))
                result.success(mapOf("success" to true, "isMuted" to (muteInt == 1)))
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e(TAG, "❌ Set mute error: $errCode")
                result.error("MUTE_FAILED", "Không thể thiết lập mute. Error code: $errCode", null)
            }
        })
    }

    private fun handleGetCloudMute(result: MethodChannel.Result) {
        val mute = cloudCamera?.cloudMute ?: 0
        result.success(mapOf("isMuted" to (mute == 1)))
    }

    private fun handleSetPlayCloudDataSpeed(call: MethodCall, result: MethodChannel.Result) {
        val speed = call.argument<Int>("speed") ?: 1

        if (cloudCamera == null) {
            result.error("NOT_INIT", "Cloud camera not initialized", null)
            return
        }

        // Speed values: 1 = 1x, 2 = 2x, 4 = 4x
        Log.d(TAG, "⏩ Setting cloud speed to: ${speed}x")

        cloudCamera?.setPlayCloudDataSpeed(speed, object : OperationCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?, camera: Any?) {
                Log.d(TAG, "✅ Cloud speed set to: ${speed}x")
                sendEvent("cloud_speed_changed", mapOf(
                    "deviceId" to currentDevId,
                    "speed" to speed
                ))
                result.success(mapOf("success" to true, "speed" to speed))
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int, camera: Any?) {
                Log.e(TAG, "❌ Set speed error: $errCode")
                result.error("SPEED_FAILED", "Không thể chỉnh tốc độ. Error code: $errCode", null)
            }
        })
    }

    // ==================== Screenshot ====================

    private fun handleSnapshot(call: MethodCall, result: MethodChannel.Result) {
        // 🔥 FIX: Make filePath optional - auto-generate if not provided (like iOS)
        val filePath = call.argument<String>("filePath") ?: run {
            // Use getExternalFilesDir like live view to avoid permission issues
            val appDir = context.getExternalFilesDir(android.os.Environment.DIRECTORY_PICTURES)
            if (!appDir!!.exists()) appDir.mkdirs()
            "${appDir.absolutePath}/cloud_snapshot_${System.currentTimeMillis()}.jpg"
        }

        if (cloudCamera == null) {
            result.error("NOT_INIT", "Cloud camera not initialized", null)
            return
        }

        // 🔥 CRITICAL FIX: Add context parameter like live view
        // SDK signature: snapshot(path: String, context: Context, callback: OperationDelegateCallBack)
        cloudCamera?.snapshot(filePath,  object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                if (data.isNullOrEmpty()) {
                    Log.e(TAG, "❌ Snapshot returned null/empty path")
                    result.error("INVALID_PATH", "Snapshot returned null/empty path", null)
                    return
                }

                Log.d(TAG, "📸 Snapshot saved to: $data")

                // 🔥 Scan file to gallery
                android.media.MediaScannerConnection.scanFile(
                    context,
                    arrayOf(data),
                    null,
                    null
                )

                sendEvent("cloud_snapshot_taken", mapOf(
                    "deviceId" to currentDevId,
                    "filePath" to data  // Return actual path from SDK
                ))
                result.success(mapOf("success" to true, "filePath" to data))
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e(TAG, "❌ Snapshot error: $errCode")
                result.error("SNAPSHOT_FAILED", "Không thể chụp ảnh. Error code: $errCode", null)
            }
        })
    }

    // ==================== Recording ====================

    private fun startCloudRecordLocalMP4(call: MethodCall, result: MethodChannel.Result) {
        // 🔥 CRITICAL: Auto-generate path like live view if not provided
        val filePath = call.argument<String>("filePath") ?: run {
            // Auto-generate path in ADALibrary folder (same as live view)
            val videoDir = android.os.Environment.getExternalStoragePublicDirectory(android.os.Environment.DIRECTORY_MOVIES)
            val appDir = java.io.File(videoDir, "ADALibrary")
            if (!appDir.exists()) appDir.mkdirs()
            appDir.absolutePath
        }

        if (cloudCamera == null) {
            result.error("NOT_INIT", "Cloud camera not initialized", null)
            return
        }

        // rotateMode 0: Normal, 2: 180 flip. Default to 0 if unknown.
        // We can get this from DP if needed, but for now default 0.
        val rotateMode = 0
        val fileName = "cloud_${System.currentTimeMillis()}.mp4"

        try {
            // startRecordLocalMp4 saves directly to a file path
            // Params: folderPath, fileName, callback
            cloudCamera?.startRecordLocalMp4(filePath, fileName, object : OperationDelegateCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                    Log.d(TAG, "🎥 Cloud record started to: $filePath/$fileName")
                    sendEvent("cloud_record_started", mapOf(
                        "deviceId" to currentDevId,
                        "filePath" to "$filePath/$fileName"
                    ))
                    result.success(mapOf("success" to true, "filePath" to "$filePath/$fileName"))
                }

                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                    Log.e(TAG, "❌ Start record error: $errCode")
                    result.error("RECORD_ERROR", "Cannot start recording. Code: $errCode", null)
                }
            })
        } catch (e: Exception) {
             Log.e(TAG, "❌ Start record exception: ${e.message}")
             result.error("RECORD_EXCEPTION", e.message, null)
        }
    }

    private fun stopCloudRecordLocalMP4(result: MethodChannel.Result) {
        if (cloudCamera == null) {
            result.error("NOT_INIT", "Cloud camera not initialized", null)
            return
        }

        cloudCamera?.stopRecordLocalMp4(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d(TAG, "⏹ Cloud record stopped. File: $data")

                // 🔥 Scan file to gallery like live view
                if (!data.isNullOrEmpty()) {
                    android.media.MediaScannerConnection.scanFile(
                        context,
                        arrayOf(data),
                        null,
                        null
                    )
                    Log.d(TAG, "✅ Recording scanned to gallery: $data")
                }

                sendEvent("cloud_record_stopped", mapOf(
                    "deviceId" to currentDevId,
                    "filePath" to (data ?: "")
                ))
                result.success(mapOf("success" to true, "filePath" to (data ?: "")))
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                // Handle edge cases like live view
                if (errCode == -30011 || errCode == -30012) {
                    Log.w(TAG, "⚠️ Stop record returned $errCode, likely already stopped")
                    result.success(mapOf("success" to true, "filePath" to ""))
                } else {
                    Log.e(TAG, "❌ Stop record error: $errCode")
                    result.error("STOP_RECORD_ERROR", "Cannot stop recording. Code: $errCode", null)
                }
            }
        })
    }

    // ==================== Download ====================

    private fun handleDownloadCloudVideo(call: MethodCall, result: MethodChannel.Result) {
        val devId = call.argument<String>("devId") ?: return result.error("ARGS", "devId required", null)
        val startTime = call.argument<Number>("startTime")?.toLong() ?: return result.error("ARGS", "startTime required", null)
        val duration = call.argument<Number>("duration")?.toInt() ?: 60
        val filePath = call.argument<String>("filePath") ?: ""

        Log.d(TAG, "📥 [Download] Request received:")
        Log.d(TAG, "   - devId: $devId")
        Log.d(TAG, "   - startTime: $startTime (${java.util.Date(startTime * 1000)})")
        Log.d(TAG, "   - duration: $duration seconds")
        Log.d(TAG, "   - isPlaying: $isPlaying, isPaused: $isPaused")

        ensureCloudCamera()

        if (cloudCamera == null) {
            return result.error("NOT_INIT", "Cloud camera not initialized", null)
        }

        // 🔥 FIX: Save to public Movies folder like local playback
        val downloadDir = if (filePath.isNotEmpty()) {
            java.io.File(filePath).parent ?: run {
                val videoDir = android.os.Environment.getExternalStoragePublicDirectory(android.os.Environment.DIRECTORY_MOVIES)
                if (!videoDir.exists()) videoDir.mkdirs()
                videoDir.absolutePath
            }        } else {
            val videoDir = android.os.Environment.getExternalStoragePublicDirectory(android.os.Environment.DIRECTORY_MOVIES)
            if (!videoDir.exists()) videoDir.mkdirs()
            videoDir.absolutePath
        }

        // 🔥 FIX: Don't include .mp4 in fileName - SDK automatically appends it!
        val fileName = if (filePath.isNotEmpty()) {
            // Remove .mp4 extension if present since SDK will add it
            java.io.File(filePath).name.replace(".mp4", "")
        } else {
            "cloud_${devId}_${startTime}_${duration}"  // No .mp4 - SDK adds it
        }

        val endTime = startTime + duration
        // Final path will have .mp4 added by SDK
        val finalFilePath = "$downloadDir/$fileName.mp4"

        Log.d(TAG, "📥 [Download] Parameters:")
        Log.d(TAG, "   - startTime: $startTime")
        Log.d(TAG, "   - endTime: $endTime")
        Log.d(TAG, "   - folder: $downloadDir")
        Log.d(TAG, "   - fileName (without .mp4): $fileName")
        Log.d(TAG, "   - finalFilePath: $finalFilePath")

        try {
            cloudCamera?.startCloudDataDownload(
                startTime,
                endTime,
                downloadDir,
                fileName,
                object : OperationCallBack {
                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?, camera: Any?) {
                        Log.d(TAG, "📥 Cloud download started successfully")
                    }

                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int, camera: Any?) {
                        Log.e(TAG, "❌ Cloud download start failed: $errCode")
                        sendEvent("cloud_download_failed", mapOf(
                            "deviceId" to devId,
                            "error" to "Download start failed with code: $errCode"
                        ))
                        result.error("DOWNLOAD_FAILED", "Download start failed with code: $errCode", null)
                    }
                },
                object : ProgressCallBack {
                    override fun onProgress(
                        sessionId: Int,
                        requestId: Int,
                        pos: Int,
                        camera: Any?
                    ) {
                        sendEvent("cloud_download_progress", mapOf(
                            "deviceId" to devId,
                            "progress" to pos
                        ))
                    }
                },
                object : OperationCallBack {
                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?, camera: Any?) {
                        Log.d(TAG, "✅ Cloud download completed callback")
                        Log.d(TAG, "   - SDK callback data (ignored - malformed): $data")
                        Log.d(TAG, "   - Using our calculated path: $finalFilePath")

                        // 🔥 FIX: SDK callback path is malformed (missing '/' separator)
                        // Always use our calculated finalFilePath instead
                        val actualFilePath = finalFilePath

                        // Verify file exists
                        val downloadedFile = java.io.File(actualFilePath)
                        if (downloadedFile.exists()) {
                            Log.d(TAG, "✅ File verified: ${downloadedFile.absolutePath} (${downloadedFile.length()} bytes)")

                            // Scan file to gallery with MIME type
                            android.media.MediaScannerConnection.scanFile(
                                context,
                                arrayOf(actualFilePath),
                                arrayOf("video/mp4")
                            ) { path, uri ->
                                if (uri != null) {
                                    Log.d(TAG, "✅ Media scanned successfully: $uri")
                                } else {
                                    Log.w(TAG, "⚠️ Media scan returned null URI for: $path")
                                }
                            }

                            sendEvent("cloud_download_completed", mapOf(
                                "deviceId" to devId,
                                "filePath" to actualFilePath
                            ))
                            result.success(mapOf("success" to true, "filePath" to actualFilePath))
                        } else {
                            // File doesn't exist at expected path - try to find it
                            Log.e(TAG, "❌ File NOT found at: $actualFilePath")
                            Log.d(TAG, "   - Checking download directory: $downloadDir")

                            // List files in download directory to debug
                            val dirFile = java.io.File(downloadDir)
                            if (dirFile.exists() && dirFile.isDirectory) {
                                val files = dirFile.listFiles()?.filter { it.name.contains(devId) }
                                Log.d(TAG, "   - Files matching devId in dir: ${files?.map { it.name }}")
                            }

                            sendEvent("cloud_download_failed", mapOf(
                                "deviceId" to devId,
                                "error" to "File not found after download"
                            ))
                            result.error("FILE_NOT_FOUND", "Downloaded file not found at: $actualFilePath", null)
                        }
                    }

                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int, camera: Any?) {
                        Log.e(TAG, "❌ Cloud download finished with error: $errCode")
                        sendEvent("cloud_download_failed", mapOf(
                            "deviceId" to devId,
                            "error" to "Download failed with code: $errCode"
                        ))
                        result.error("DOWNLOAD_FAILED", "Download failed with code: $errCode", null)
                    }
                }
            )
        } catch (e: Exception) {
            Log.e(TAG, "❌ Cloud download exception: ${e.message}")
            result.error("DOWNLOAD_ERROR", e.message, null)
        }
    }



    private fun handleStopDownloadCloudVideo(call: MethodCall, result: MethodChannel.Result) {
        try {
            cloudCamera?.stopCloudDataDownload(object : OperationCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String, camera: Any) {
                    Log.d(TAG, "✅ Cloud download stopped")
                    // Send event to reset download state in Flutter
                    sendEvent("cloud_download_failed", mapOf("error" to "Download cancelled by user"))
                    result.success(true)
                }
                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int, camera: Any) {
                    Log.w(TAG, "⚠️ Stop download returned error: $errCode")
                    // Still send event to reset state
                    sendEvent("cloud_download_failed", mapOf("error" to "Download cancelled"))
                    result.success(true)
                }
            })
        } catch (e: Exception) {
            Log.e(TAG, "❌ Stop Cloud download exception: ${e.message}")
            sendEvent("cloud_download_failed", mapOf("error" to "Download cancelled"))
            result.error("STOP_DOWNLOAD_ERROR", e.message, null)
        }
    }

    // ==================== Delete ====================

    private fun handleDeleteCloudVideo(call: MethodCall, result: MethodChannel.Result) {
        val devId = call.argument<String>("devId") ?: return result.error("ARGS", "devId required", null)
        val startTime = call.argument<Number>("startTime")?.toLong()
            ?: return result.error("ARGS", "startTime required", null)
        val duration = call.argument<Number>("duration")?.toInt() ?: 60
        val isAllDay = call.argument<Boolean>("isAllDay") ?: false
        ensureCloudCamera()
        if (cloudCamera == null) {
            return result.error("NOT_INIT", "Cloud camera not initialized", null)
        }

        val endTime = startTime + duration
        val timeZone = TimeZone.getDefault().id
        Log.d(TAG, "🗑️ Deleting cloud video: startTime=$startTime, endTime=$endTime, timeZone=$timeZone")
        try {
            cloudCamera?.deleteCloudVideo(
                devId,
                startTime,
                endTime,
                isAllDay,
                timeZone,
                object : IThingResultCallback<String> {
                    override fun onSuccess(data: String?) {
                        Log.d(TAG, "✅ Cloud video deleted successfully: $data")
                        sendEvent("cloud_video_deleted", mapOf(
                            "deviceId" to devId,
                            "startTime" to startTime,
                            "duration" to duration
                        ))
                        result.success(mapOf("success" to true))
                    }
                    override fun onError(errorCode: String?, errorMessage: String?) {
                        Log.e(TAG, "❌ Delete cloud video failed: $errorCode - $errorMessage")
                        result.error("DELETE_FAILED", errorMessage ?: "Cannot delete video", errorCode)
                    }
                }
            )
        } catch (e: Exception) {
            Log.e(TAG, "❌ Delete cloud video exception: ${e.message}")
            result.error("DELETE_ERROR", e.message, null)
        }
    }

    // ==================== Progress Timer (matching iOS) ====================

    private fun startProgressTimer() {
        stopProgressTimer()
        systemStartTime = System.currentTimeMillis()

        progressTimer = java.util.Timer().apply {
            scheduleAtFixedRate(object : java.util.TimerTask() {
                override fun run() {
                    updatePlaybackProgress()
                }
            }, 1000, 1000) // Start after 1s, repeat every 1s
        }
        Log.d(TAG, "⏱️ Progress timer started")
    }

    private fun stopProgressTimer() {
        progressTimer?.cancel()
        progressTimer = null
        Log.d(TAG, "⏱️ Progress timer stopped")
    }

    private fun updatePlaybackProgress() {
        val deviceId = currentDevId ?: return
        if (!isPlaying || isPaused) return

        val elapsedSeconds = (System.currentTimeMillis() - systemStartTime) / 1000
        val currentTimestamp = playbackStartTime + elapsedSeconds

        sendEvent("cloud_playback_tick", mapOf(
            "timestamp" to currentTimestamp,
            "zeroClock" to playbackZeroClock,
            "deviceId" to deviceId
        ))
    }

    private fun ensureCloudCamera() {
        if (cloudCamera == null) {
            CloudCameraManager.getOrCreateCloudCamera()
            Log.d(TAG, "🌩 Cloud camera instance via manager")
        }
    }

    private fun sendEvent(event: String, data: Map<String, Any?>?) {
        val eventData = mutableMapOf<String, Any?>("event" to event)
        data?.let { eventData.putAll(it) }
        // Post to main thread to avoid crash from SDK callback threads
        mainHandler.post {
            eventSink?.success(eventData)
        }
    }

    // ==================== Event Channel ====================

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
        Log.d(TAG, "📡 Event channel connected")
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
        Log.d(TAG, "📡 Event channel disconnected")
    }

    fun dispose() {
        CloudCameraManager.destroy()
        methodChannel.setMethodCallHandler(null)
        Log.d(TAG, "🗑 Plugin disposed")
    }

    // ==================== AUTO-RECONNECT Helper Methods ====================

    private fun getSessionErrorMessage(errorCode: Int): String {
        return when (errorCode) {
            -3 -> "Connection timeout"
            -105 -> "Authentication failed"
            -12, -13, -14 -> "Session closed"
            -19 -> "Connection interrupted"
            -33 -> "Token timeout"
            -38 -> "DTLS handshake timeout"
            -39, -100 -> "Device not responding"
            else -> "Connection error ($errorCode)"
        }
    }

    private fun saveCloudPlaybackPosition() {
        if (isPlaying && systemStartTime > 0) {
            val elapsedMs = System.currentTimeMillis() - systemStartTime
            val elapsedSeconds = elapsedMs / 1000
            savedCloudPlaybackPosition = playbackStartTime + elapsedSeconds
            Log.d(TAG, "💾 Saved cloud playback position: $savedCloudPlaybackPosition")
        } else {
            savedCloudPlaybackPosition = playbackStartTime
            Log.d(TAG, "💾 Saved cloud playback position (fallback): $savedCloudPlaybackPosition")
        }
    }

    private fun attemptCloudReconnect(devId: String) {
        if (cloudReconnectAttempts >= MAX_CLOUD_RECONNECT_ATTEMPTS) {
            Log.e(TAG, "❌ Max cloud reconnect attempts reached")
            cloudReconnectAttempts = 0
            sendEvent("cloud_connection_failed", mapOf(
                "deviceId" to devId,
                "message" to "Max reconnection attempts reached"
            ))
            return
        }

        cloudReconnectAttempts++
        val delayMs = (1500L * cloudReconnectAttempts) // Exponential backoff

        Log.d(TAG, "🔄 Scheduling cloud reconnect attempt $cloudReconnectAttempts/$MAX_CLOUD_RECONNECT_ATTEMPTS in ${delayMs}ms")

        sendEvent("cloud_reconnecting", mapOf(
            "deviceId" to devId,
            "attempt" to cloudReconnectAttempts,
            "maxAttempts" to MAX_CLOUD_RECONNECT_ATTEMPTS
        ))

        reconnectHandler.postDelayed({
            Log.d(TAG, "🔄 Attempting cloud reconnect (attempt $cloudReconnectAttempts)")

            try {
                // Re-create cloud device
                val cachePath = context.cacheDir.absolutePath
                cloudCamera?.createCloudDevice(cachePath, devId)
                currentDevId = devId

                // Try to bind render view again
                bindCloudRenderViewOrThrow()

                // Resume playback
                resumeCloudPlaybackAfterReconnect()

            } catch (e: Exception) {
                Log.e(TAG, "❌ Cloud reconnect failed: ${e.message}")
                // Schedule next attempt
                attemptCloudReconnect(devId)
            }
        }, delayMs)
    }

    private fun resumeCloudPlaybackAfterReconnect() {
        val devId = currentDevId ?: return
        val resumePosition = savedCloudPlaybackPosition
        val endTime = savedCloudPlaybackEndTime
        val isEvent = savedCloudPlaybackIsEvent

        if (resumePosition <= 0 || endTime <= 0) {
            Log.w(TAG, "⚠️ No saved cloud playback position to resume")
            cloudReconnectAttempts = 0
            sendEvent("cloud_reconnected", mapOf(
                "deviceId" to devId,
                "resumed" to false
            ))
            return
        }

        Log.d(TAG, "▶️ Resuming cloud playback at position $resumePosition → $endTime")

        cloudCamera?.playCloudDataWithStartTime(
            resumePosition,
            endTime,
            isEvent,
            object : OperationCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?, camera: Any?) {
                    Log.d(TAG, "✅ Cloud playback resumed after reconnect")
                    isPlaying = true
                    isPaused = false
                    cloudReconnectAttempts = 0

                    playbackStartTime = resumePosition
                    systemStartTime = System.currentTimeMillis()
                    startProgressTimer()

                    sendEvent("cloud_reconnected", mapOf(
                        "deviceId" to devId,
                        "resumed" to true,
                        "position" to resumePosition
                    ))
                }

                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int, camera: Any?) {
                    Log.e(TAG, "❌ Failed to resume cloud playback: $errCode")
                    sendEvent("cloud_reconnected", mapOf(
                        "deviceId" to devId,
                        "resumed" to false,
                        "error" to "Resume failed: $errCode"
                    ))
                }
            },
            object : OperationCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?, camera: Any?) {}
                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int, camera: Any?) {}
            }
        )
    }
}
