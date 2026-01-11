package com.camera_app.presentation

import android.content.Context
import android.util.Log
import com.alibaba.fastjson.JSONObject
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.camera.camerasdk.bean.ThingVideoFrameInfo
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.AbsP2pCameraListener
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.OperationDelegateCallBack
import com.thingclips.smart.camera.ipccamerasdk.bean.MonthDays
import com.thingclips.smart.ipc.camera.autotesting.excute.bean.RecordInfoBean
import com.thingclips.smart.ipc.camera.autotesting.excute.bean.TimePieceBean
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.GlobalScope
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import android.media.MediaScannerConnection
import java.nio.ByteBuffer
import java.util.Calendar
import java.util.Timer
import java.util.TimerTask
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.ProgressCallBack
import android.os.Environment
import com.camera_app.multi_camera.TuyaCameraConnectionService

class PlaybackCameraPlatformView(
    context: Context,
    messenger: BinaryMessenger,
    id: Int,
    creationParams: Map<String, Any>?
) : BaseCameraPlatformView(context, messenger, id, creationParams) {

    // Playback-specific properties
    private var playbackTimer: Timer? = null
    private var p2pCameraListener: AbsP2pCameraListener? = null
    private var playbackStartTime = 0L  // ✅ Actual start time in seconds (for timer calculation)
    private var systemStartTime: Long? = null  // 🔥 System time when playback started (like Swift)
    private var zeroClock: Long = 0L
    private var playbackItems: List<TimePieceBean>? = null
    private var currentIndex = 0
    private var isManuallyPaused = false
    private var hasLoadedSegments = false
    private var currentTimerId = 0  // ✅ Track timer ID to ignore old timers

    // 🔥 Query ID system to prevent event mixing from different date queries
    @Volatile
    private var currentQueryId = 0  // Incremented each time queryRecordTimeSliceByDay is called

    // 🔥 Track if first frame has been sent (like Swift)
    private var hasReceivedFirstFrame = false

    // Synchronization for playback operations
    private val playbackLock = Any()
    var isPlaybackActive = false
    private var isProgressTimerRunning = false  // 🔥 Flag to track timer state (like Swift)

    // Flag to prevent operations during dispose
    @Volatile
    private var isDisposing = false

    // Flag to prevent duplicate playback_stopped events
    @Volatile
    private var hasStoppedEventSent = false

    // Flag to prevent overlapping seek operations
    @Volatile
    private var isSeekInProgress = false
    private var lastSeekTimestamp = 0L

    // Selected date info for seek operations (like Swift)
    private var selectedDate: Triple<Int, Int, Int>? = null  // year, month, day

    val year = (creationParams?.get("year") as? Int) ?: 2025
    val month = (creationParams?.get("month") as? Int) ?: 7
    val day = (creationParams?.get("day") as? Int) ?: 1
    private val autoStart = when (val value = creationParams?.get("autoStart")) {
        is Boolean -> value
        is String -> value.toBooleanStrictOrNull() ?: true
        is Int -> value != 0
        else -> true
    }

    init {
        Log.d("PlaybackCameraView", "🧪 creationParams = $creationParams")
        Log.d("PlaybackCameraView", "📼 Init PLAYBACK camera view for $year-$month-$day")
        TuyaCameraPlatformViewRegistry.registerPlayback(devId, this)

        // Stop live session if active
        if (LiveCameraPlatformView.isLiveSessionActive) {
            Log.w("PlaybackCameraView", "⚠️ Stopping live session before playback")
            LiveCameraPlatformView.isLiveSessionActive = false
        }
    }

    override fun onViewCreated(view: Any) {
        Log.d("PlaybackCameraView", "📱 Playback view created")

        if (autoStart) {
            Log.d("PlaybackCameraView", "🧩 Delay playSegment until view is created")
        }
    }

    override fun createP2pListener(): AbsP2pCameraListener {
        p2pCameraListener = object : AbsP2pCameraListener() {
            override fun onSessionStatusChanged(camera: Any?, sessionId: Int, sessionStatus: Int) {
                Log.d("PlaybackCameraView", "🔄 Session changed: $sessionStatus for devId=$devId")

                when {
                    sessionStatus == 0 -> {
                        isConnected = true
                        Log.d("PlaybackCameraView", "✅ P2P session connected")
                    }
                    TuyaCameraConnectionService.isRetryableError(sessionStatus) -> {
                        // 🔥 AUTO-RECONNECT: Handle retryable errors (-3 timeout, -105 auth failed, etc.)
                        isConnected = false
                        Log.w("PlaybackCameraView", "⚠️ P2P session error $sessionStatus - triggering auto-reconnect")

                        // Save current playback position before reconnecting
                        saveCurrentPlaybackPosition()

                        // Stop playback state but keep position saved
                        synchronized(playbackLock) {
                            isPlaybackActive = false
                        }
                        stopPlaybackTimer()

                        // Notify Flutter that reconnection is starting
                        android.os.Handler(android.os.Looper.getMainLooper()).post {
                            PlaybackEventBus.eventSink?.success(
                                mapOf(
                                    "event" to "playback_reconnecting",
                                    "deviceId" to devId,
                                    "reason" to TuyaCameraConnectionService.getErrorMessage(sessionStatus)
                                )
                            )
                        }

                        // Attempt auto-reconnect
                        attemptAutoReconnect()
                    }
                    sessionStatus < 0 -> {
                        // Non-retryable error
                        isConnected = false
                        Log.e("PlaybackCameraView", "❌ P2P session error (non-retryable): $sessionStatus")

                        synchronized(playbackLock) {
                            isPlaybackActive = false
                        }
                        stopPlaybackTimer()
                        continuousPlayCount = 0

                        android.os.Handler(android.os.Looper.getMainLooper()).post {
                            PlaybackEventBus.eventSink?.success(
                                mapOf(
                                    "event" to "playback_failed",
                                    "deviceId" to devId,
                                    "errCode" to sessionStatus,
                                    "reason" to TuyaCameraConnectionService.getErrorMessage(sessionStatus)
                                )
                            )
                        }
                    }
                }
            }

            override fun onReceiveFrameYUVData(
                sessionId: Int,
                y: ByteBuffer?,
                u: ByteBuffer?,
                v: ByteBuffer?,
                videoFrameInfo: ThingVideoFrameInfo?,
                camera: Any?
            ) {
                if (!isPreviewReady) {
                    isPreviewReady = true
                    flushPending()
                    Log.d("PlaybackCameraView", "✅ First frame → flushPending chạy ${pendingCalls.size} lệnh")
                }

                // 🔥 Send first frame event only once per playback session (like Swift)
                if (!hasReceivedFirstFrame && isPlaybackActive) {
                    hasReceivedFirstFrame = true
                    Log.d("PlaybackCameraView", "✅ First frame received for playback")

                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                        PlaybackEventBus.eventSink?.success(
                            mapOf(
                                "event" to "first_frame_rendered",
                                "deviceId" to devId
                            )
                        )
                        Log.d("PlaybackCameraView", "📤 Sent first_frame_rendered event to Flutter")
                    }
                }
            }
        }
        return p2pCameraListener!!
    }

    // 🔥 AUTO-RECONNECT: Saved position for resuming after reconnect
    private var savedPlaybackPosition: Long = 0L
    private var savedPlaybackSegment: TimePieceBean? = null

    /**
     * 🔥 Save current playback position for resume after reconnect
     */
    private fun saveCurrentPlaybackPosition() {
        // Calculate current position based on elapsed time
        val systemTime = systemStartTime
        if (systemTime != null && playbackStartTime > 0) {
            val elapsedMs = System.currentTimeMillis() - systemTime
            val elapsedSeconds = elapsedMs / 1000
            savedPlaybackPosition = playbackStartTime + elapsedSeconds
            Log.d("PlaybackCameraView", "💾 Saved playback position: $savedPlaybackPosition (start=$playbackStartTime + elapsed=${elapsedSeconds}s)")
        } else {
            savedPlaybackPosition = playbackStartTime
            Log.d("PlaybackCameraView", "💾 Saved playback position (fallback): $savedPlaybackPosition")
        }

        // Save current segment if available
        val items = playbackItems
        if (items != null && currentIndex < items.size) {
            savedPlaybackSegment = items[currentIndex]
            Log.d("PlaybackCameraView", "💾 Saved segment: ${savedPlaybackSegment?.startTime} → ${savedPlaybackSegment?.endTime}")
        }
    }

    /**
     * 🔥 AUTO-RECONNECT: Attempt to reconnect after connection loss
     */
    private fun attemptAutoReconnect() {
        val p2p = mCameraP2P ?: run {
            Log.e("PlaybackCameraView", "❌ Cannot reconnect: mCameraP2P is null")
            return
        }

        // Skip if already reconnecting
        if (TuyaCameraConnectionService.isDeviceReconnecting(devId)) {
            Log.d("PlaybackCameraView", "⏭️ Already reconnecting, skipping duplicate attempt")
            return
        }

        val connectMode = TuyaCameraConnectionService.getConnectMode(devId)

        @Suppress("UNCHECKED_CAST")
        TuyaCameraConnectionService.scheduleReconnect(
            p2p as com.thingclips.smart.camera.middleware.p2p.IThingSmartCameraP2P<Any>,
            devId,
            connectMode,
            object : TuyaCameraConnectionService.ReconnectionListener {
                override fun onReconnecting(attempt: Int, maxAttempts: Int) {
                    Log.d("PlaybackCameraView", "🔄 Reconnecting attempt $attempt/$maxAttempts")
                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                        PlaybackEventBus.eventSink?.success(
                            mapOf(
                                "event" to "playback_reconnecting",
                                "deviceId" to devId,
                                "attempt" to attempt,
                                "maxAttempts" to maxAttempts
                            )
                        )
                    }
                }

                override fun onReconnected() {
                    Log.d("PlaybackCameraView", "✅ Reconnected successfully")
                    isConnected = true

                    // Resume playback from saved position
                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                        resumePlaybackAfterReconnect()
                    }
                }

                override fun onReconnectFailed(errorCode: Int, errorMessage: String) {
                    Log.e("PlaybackCameraView", "❌ Reconnection failed: $errorMessage")
                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                        PlaybackEventBus.eventSink?.success(
                            mapOf(
                                "event" to "playback_connection_failed",
                                "deviceId" to devId,
                                "code" to errorCode,
                                "message" to errorMessage
                            )
                        )
                    }
                }
            }
        )
    }

    /**
     * 🔥 Resume playback from saved position after successful reconnect
     */
    private fun resumePlaybackAfterReconnect() {
        val segment = savedPlaybackSegment
        if (segment == null) {
            Log.w("PlaybackCameraView", "⚠️ No saved segment to resume")
            // 🔥 FIX: Ensure event is sent on main thread
            android.os.Handler(android.os.Looper.getMainLooper()).post {
                PlaybackEventBus.eventSink?.success(
                    mapOf("event" to "playback_reconnected", "deviceId" to devId, "resumed" to false)
                )
            }
            return
        }

        val resumePosition = savedPlaybackPosition.coerceIn(segment.startTime.toLong(), segment.endTime.toLong())
        Log.d("PlaybackCameraView", "▶️ Resuming playback at position $resumePosition (segment: ${segment.startTime} → ${segment.endTime})")

        // Reset state
        hasReceivedFirstFrame = false
        hasStoppedEventSent = false
        isManuallyPaused = false

        // Regenerate camera view
        mCameraP2P?.generateCameraView(mVideoView.createdView())

        // Start playback from saved position
        mCameraP2P?.startPlayBack(
            segment.startTime,
            segment.endTime,
            resumePosition.toInt(),
            object : OperationDelegateCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                    Log.d("PlaybackCameraView", "✅ Playback resumed after reconnect at $resumePosition")
                    synchronized(playbackLock) {
                        isPlaybackActive = true
                    }
                    playbackStartTime = resumePosition
                    systemStartTime = System.currentTimeMillis()

                    // 🔥 FIX: Ensure event is sent on main thread
                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                        PlaybackEventBus.eventSink?.success(
                            mapOf(
                                "event" to "playback_reconnected",
                                "deviceId" to devId,
                                "resumed" to true,
                                "position" to resumePosition
                            )
                        )
                    }
                }

                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                    Log.e("PlaybackCameraView", "❌ Failed to resume playback after reconnect: $errCode")
                    // 🔥 FIX: Ensure event is sent on main thread
                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                        PlaybackEventBus.eventSink?.success(
                            mapOf(
                                "event" to "playback_reconnected",
                                "deviceId" to devId,
                                "resumed" to false,
                                "error" to "Failed to resume playback: $errCode"
                            )
                        )
                    }
                }
            },
            object : OperationDelegateCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                    Log.d("PlaybackCameraView", "📼 Resumed segment finished")
                }
                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {}
            }
        )
    }

    override fun connectToCamera() {
        GlobalScope.launch(Dispatchers.IO) {
            withContext(Dispatchers.Main) {
                mCameraP2P?.connect(devId, 0, object : OperationDelegateCallBack {
                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                        Log.d("PlaybackCameraView", "✅ P2P connected for PLAYBACK")
                        hasConnected = true
                        isConnected = true

                        // Save selected date (like Swift)
                        selectedDate = Triple(year, month, day)
                        Log.d("PlaybackCameraView", "✅ selectedDate set to: $year-$month-$day")

                        Log.d("PlaybackCameraView", "📼 Querying playback segments for $year-$month-$day")
                        mCameraP2P?.queryRecordTimeSliceByDay(year, month, day, object : OperationDelegateCallBack {
                            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                                Log.d("PlaybackCameraView", "📦 Got playback segments: $data")
                                val recordInfoBean = JSONObject.parseObject(data, RecordInfoBean::class.java)
                                if (recordInfoBean.count != 0 && recordInfoBean.items != null) {
                                    playbackItems = recordInfoBean.items
                                    hasLoadedSegments = true

                                    // 🔥 Use consistent auto-play logic
                                    val currentItems = playbackItems // Capture locally to avoid race condition
                                    if (!isDisposing && currentItems != null && currentItems.isNotEmpty()) {
                                        Log.d("PlaybackCameraView", "🧹 Stop old playback before starting new date playback")
                                        // ✅ Bắt buộc stop playback trước khi play ngày mới
                                        mCameraP2P?.stopPlayBack(object : OperationDelegateCallBack {
                                            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                                                Log.d("PlaybackCameraView", "✅ stopPlayBack success before auto-play new segment")
                                                if (!isDisposing && currentItems.isNotEmpty()) {
                                                    currentIndex = 0
                                                    playSegment(currentItems[0])
                                                }
                                            }

                                            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                                                Log.w("PlaybackCameraView", "⚠️ stopPlayBack failed ($errCode) → still trying to play new segment")
                                                if (!isDisposing && currentItems.isNotEmpty()) {
                                                    currentIndex = 0
                                                    playSegment(currentItems[0])
                                                }
                                            }
                                        })
                                    } else {
                                        Log.d("PlaybackCameraView", "⏸️ Skip auto-play (autoStart=$autoStart)")
                                    }

                                    val segmentList = playbackItems!!.map {
                                        mapOf("startTime" to it.startTime, "endTime" to it.endTime, "videoType" to 0)
                                    }
                                    zeroClock = Calendar.getInstance().apply {
                                        set(Calendar.YEAR, year)
                                        set(Calendar.MONTH, month - 1)
                                        set(Calendar.DAY_OF_MONTH, day)
                                        set(Calendar.HOUR_OF_DAY, 0)
                                        set(Calendar.MINUTE, 0)
                                        set(Calendar.SECOND, 0)
                                        set(Calendar.MILLISECOND, 0)
                                    }.timeInMillis / 1000
                                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                                        PlaybackEventBus.eventSink?.success(
                                            mapOf("event" to "onPlaybackSegments", "segments" to segmentList, "zeroClock" to zeroClock)
                                        )
                                    }
                                } else {
                                    Log.w("PlaybackCameraView", "⚠️ No playback items for date $year-$month-$day")

                                    // 🔥 FIX: Send empty segments event to Flutter to turn off loading
                                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                                        PlaybackEventBus.eventSink?.success(
                                            mapOf(
                                                "event" to "onPlaybackSegments",
                                                "segments" to emptyList<Map<String, Any>>(),
                                                "zeroClock" to 0L,
                                                "isEmpty" to true
                                            )
                                        )
                                        Log.d("PlaybackCameraView", "📤 Sent empty segments event to Flutter (no recordings)")
                                    }
                                }
                            }
                            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                                Log.e("PlaybackCameraView", "❌ Failed to query time slices: $errCode")
                            }
                        })
                    }

                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                        Log.e("PlaybackCameraView", "❌ Failed to connect P2P: $errCode")
                        android.os.Handler(android.os.Looper.getMainLooper()).post {
                            PlaybackEventBus.eventSink?.success(
                                mapOf("event" to "playback_failed", "errCode" to errCode)
                            )
                        }
                    }
                })
            }
        }
    }

     // 🔥 DEPRECATED: No longer used - replaced with direct playSegment() calls
     // Kept for reference only - can be removed in future
     @Deprecated("Use direct playSegment() call instead")
     fun tryAutoPlaySegment() {
        // Check if disposing
        if (isDisposing) {
            Log.w("PlaybackCameraView", "⚠️ Disposing → skip autoplay")
            return
        }

        Log.d("PlaybackCameraView", "🧠 tryAutoPlaySegment: autoStart=$autoStart, hasConnected=$hasConnected, hasLoaded=$hasLoadedSegments, items=${playbackItems?.size}")
        val items = playbackItems
        if (autoStart && hasConnected && hasLoadedSegments && items != null && items.isNotEmpty()) {
            Log.d("PlaybackCameraView", "▶️ Auto-start playback after both ready")
            playSegment(items[0])
        } else {
            Log.d("PlaybackCameraView", "⏸️ Skip auto-play: autoStart=$autoStart, hasConnected=$hasConnected, hasLoaded=$hasLoadedSegments")
        }
    }

    // 🔥 Track continuous play count to prevent overload
    private var continuousPlayCount = 0
    private val MAX_CONTINUOUS_SEGMENTS = 10  // Limit continuous play to prevent memory issues

    // 🔥 FIX: Track playback request to prevent duplicate calls
    private var lastPlaybackRequestTime = 0L
    private val MIN_PLAYBACK_INTERVAL = 500L // Minimum 500ms between playSegment calls

    private fun playSegment(item: TimePieceBean) {
        Log.d("PlaybackCameraView", "═══════════════════════════════════════════")
        Log.d("PlaybackCameraView", "🎬 playSegment() CALLED")
        Log.d("PlaybackCameraView", "   Segment: ${item.startTime} → ${item.endTime}")
        Log.d("PlaybackCameraView", "   mCameraP2P: ${mCameraP2P != null}")
        Log.d("PlaybackCameraView", "   isDisposing: $isDisposing")
        Log.d("PlaybackCameraView", "   continuousPlayCount: $continuousPlayCount")
        Log.d("PlaybackCameraView", "═══════════════════════════════════════════")

        // 🔥 FIX: Prevent duplicate playSegment calls
        val now = System.currentTimeMillis()
        if (now - lastPlaybackRequestTime < MIN_PLAYBACK_INTERVAL) {
            Log.w("PlaybackCameraView", "⚠️ Duplicate playSegment call ignored (too soon)")
            return
        }
        lastPlaybackRequestTime = now

        // 🔥 CRITICAL: Check disposing flag before starting new segment
        if (isDisposing) {
            Log.w("PlaybackCameraView", "⚠️ Disposing → skip playSegment")
            return
        }

        // 🔥 FIX: Check P2P health before playing segment
        if (!isConnected || mCameraP2P == null) {
            Log.e("PlaybackCameraView", "❌ P2P not ready for playSegment")
            synchronized(playbackLock) {
                isPlaybackActive = false
            }
            android.os.Handler(android.os.Looper.getMainLooper()).post {
                PlaybackEventBus.eventSink?.success(
                    mapOf(
                        "event" to "playback_failed",
                        "deviceId" to devId,
                        "errCode" to -3001,
                        "reason" to "p2p_not_ready"
                    )
                )
            }
            return
        }

        // 🔥 FIX: Check if too many continuous segments
        if (continuousPlayCount >= MAX_CONTINUOUS_SEGMENTS) {
            Log.w("PlaybackCameraView", "⚠️ Reached max continuous segments limit, pausing auto-play")
            continuousPlayCount = 0

            // Stop and notify Flutter to refresh
            synchronized(playbackLock) {
                isPlaybackActive = false
            }

            android.os.Handler(android.os.Looper.getMainLooper()).post {
                PlaybackEventBus.eventSink?.success(
                    mapOf(
                        "event" to "continuous_play_limit_reached",
                        "deviceId" to devId,
                        "message" to "Auto-play paused after $MAX_CONTINUOUS_SEGMENTS segments to prevent overload"
                    )
                )
            }
            return
        }

        // 🔥 CRITICAL: Stop timer BEFORE any other operations to prevent race condition
        stopPlaybackTimer()

        synchronized(playbackLock) {
            val startTime = item.startTime
            val endTime = item.endTime
            val playTime = startTime

            // Setup progress tracking - DO NOT set systemStartTime here
            // It will be set in startPlaybackTimer() after SDK callback succeeds
            playbackStartTime = playTime.toLong()
            hasReceivedFirstFrame = false  // Reset first frame flag

            // Calculate zeroClock from selectedDate (like Swift)
            selectedDate?.let { (year, month, day) ->
                val calendar = Calendar.getInstance().apply {
                    set(Calendar.YEAR, year)
                    set(Calendar.MONTH, month - 1)  // Calendar month is 0-based
                    set(Calendar.DAY_OF_MONTH, day)
                    set(Calendar.HOUR_OF_DAY, 0)
                    set(Calendar.MINUTE, 0)
                    set(Calendar.SECOND, 0)
                    set(Calendar.MILLISECOND, 0)
                }
                zeroClock = calendar.timeInMillis / 1000
            } ?: run {
                // Fallback if selectedDate is not set
                zeroClock = startTime.toLong()
            }

            Log.d("PlaybackCameraView", "🎬 playSegment: $startTime → $endTime, playFrom=$playTime, zeroClock=$zeroClock")

            // 🔥 FIX: Track if callback was received
            var callbackReceived = false

            // 🔥 FIX: Set timeout handler to detect SDK hang
            val timeoutHandler = android.os.Handler(android.os.Looper.getMainLooper())
            val timeoutRunnable = Runnable {
                if (!callbackReceived && !isDisposing) {
                    Log.e("PlaybackCameraView", "❌ TIMEOUT: startPlayBack no callback after 5s for segment $startTime→$endTime")
                    synchronized(playbackLock) {
                        isPlaybackActive = false
                    }
                    stopPlaybackTimer()

                    // Send error to Flutter
                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                        PlaybackEventBus.eventSink?.success(
                            mapOf(
                                "event" to "playback_timeout",
                                "deviceId" to devId,
                                "segment" to "$startTime-$endTime",
                                "message" to "SDK không phản hồi sau 5s"
                            )
                        )
                    }

                    // 🔥 FIX: Try to recover by restarting P2P
                    Log.w("PlaybackCameraView", "⚠️ Attempting recovery by reinitializing P2P...")
                    tryRecoverP2P()
                }
            }
            timeoutHandler.postDelayed(timeoutRunnable, 5000) // 5 second timeout

            mCameraP2P?.startPlayBack(
                startTime,
                endTime,
                playTime,
                object : OperationDelegateCallBack {
                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                        callbackReceived = true
                        timeoutHandler.removeCallbacks(timeoutRunnable)

                        // 🔥 CRITICAL: Check disposing flag again in callback
                        if (isDisposing) {
                            Log.w("PlaybackCameraView", "⚠️ Disposing in startPlayBack callback → skip timer")
                            return
                        }

                        Log.d("PlaybackCameraView", "═══════════════════════════════════════════")
                        Log.d("PlaybackCameraView", "✅ startPlayBack SUCCESS!")
                        Log.d("PlaybackCameraView", "   sessionId: $sessionId, requestId: $requestId")
                        Log.d("PlaybackCameraView", "   Starting timer...")
                        Log.d("PlaybackCameraView", "═══════════════════════════════════════════")
                        synchronized(playbackLock) {
                            isPlaybackActive = true
                            // 🔥 Increment continuous play counter
                            continuousPlayCount++
                        }
                        // 🔥 Timer will set systemStartTime = System.currentTimeMillis()
                        startPlaybackTimer()
                    }

                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                        callbackReceived = true
                        timeoutHandler.removeCallbacks(timeoutRunnable)

                        Log.e("PlaybackCameraView", "═══════════════════════════════════════════")
                        Log.e("PlaybackCameraView", "❌ startPlayBack FAILED!")
                        Log.e("PlaybackCameraView", "   Error code: $errCode")
                        Log.e("PlaybackCameraView", "   sessionId: $sessionId, requestId: $requestId")
                        Log.e("PlaybackCameraView", "═══════════════════════════════════════════")
                        synchronized(playbackLock) {
                            isPlaybackActive = false
                        }

                        // 🔥 FIX: Handle specific error codes
                        when (errCode) {
                            -41001 -> {
                                Log.e("PlaybackCameraView", "❌ SDK Error -41001: Segment data có vấn đề")
                                tryRecoverP2P()
                            }
                            -3, -105 -> {
                                Log.e("PlaybackCameraView", "❌ P2P session lost ($errCode)")
                                tryRecoverP2P()
                            }
                        }
                    }
                },
                object : OperationDelegateCallBack {
                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                        Log.d("PlaybackCameraView", "⏭ Finished segment, index=$currentIndex")

                        // 🔥 CRITICAL: Stop timer when segment finishes to prevent stale updates
                        stopPlaybackTimer()

                        if (isDisposing) {
                            Log.w("PlaybackCameraView", "⚠️ Disposing → skip auto next segment")
                            return
                        }

                        if (isManuallyPaused) {
                            Log.d("PlaybackCameraView", "⏸️ Stop auto next vì đang pause")
                            return
                        }

                        playbackItems?.let {
                            if (++currentIndex < it.size) {
                                Log.d("PlaybackCameraView", "▶️ Auto-playing next segment: index=$currentIndex")

                                // 🔥 FIX: Add delay and health check before playing next segment
                                android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                                    if (!isDisposing && !isManuallyPaused) {
                                        // Check P2P health before continuing
                                        if (!isConnected || mCameraP2P == null) {
                                            Log.e("PlaybackCameraView", "❌ P2P lost during auto-play, stopping")
                                            synchronized(playbackLock) {
                                                isPlaybackActive = false
                                            }
                                            android.os.Handler(android.os.Looper.getMainLooper()).post {
                                                PlaybackEventBus.eventSink?.success(
                                                    mapOf(
                                                        "event" to "playback_failed",
                                                        "deviceId" to devId,
                                                        "errCode" to -3001,
                                                        "reason" to "p2p_lost_during_playback"
                                                    )
                                                )
                                            }
                                            return@postDelayed
                                        }

                                        // 🔥 FIX: Clear any pending operations before starting new segment
                                        synchronized(playbackLock) {
                                            playbackStartTime = 0L
                                            systemStartTime = null
                                            hasReceivedFirstFrame = false
                                        }

                                        // Play next segment with fresh state
                                        playSegment(it[currentIndex])
                                    }
                                }, 500)  // 500ms delay between segments to let SDK stabilize
                            } else {
                                Log.d("PlaybackCameraView", "✅ Finished all segments")
                                synchronized(playbackLock) {
                                    isPlaybackActive = false
                                }

                                android.os.Handler(android.os.Looper.getMainLooper()).post {
                                    PlaybackEventBus.eventSink?.success(mapOf("event" to "playback_finished"))
                                    Log.d("PlaybackCameraView", "📤 Sent playback_finished event to Flutter")
                                }
                            }
                        }
                    }

                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                        Log.e("PlaybackCameraView", "❌ Segment finish callback failed: $errCode")
                        stopPlaybackTimer()
                        synchronized(playbackLock) {
                            isPlaybackActive = false
                        }
                    }
                }
            )
        }
    }
    fun startPlaybackTimer() {
        // Check if disposing
        if (isDisposing) {
            Log.w("PlaybackCameraView", "⚠️ Disposing → skip starting timer")
            return
        }

        // ✅ CRITICAL FIX: Always stop old timer first to prevent multiple timers (like Swift)
        stopPlaybackTimer()

        // Record system start time for accurate calculation (like Swift)
        systemStartTime = System.currentTimeMillis()
        isProgressTimerRunning = true

        // ✅ Increment timer ID to invalidate old timers
        val timerId = ++currentTimerId
        Log.d("PlaybackCameraView", "🔄 Starting new playback timer #$timerId")

        playbackTimer = Timer()
        playbackTimer?.schedule(object : TimerTask() {
            override fun run() {
                updatePlaybackProgress(timerId)
            }
        }, 1000, 1000)
    }

    private fun updatePlaybackProgress(timerId: Int) {
        // ✅ Ignore updates from old timers
        if (timerId != currentTimerId) {
            Log.d("PlaybackCameraView", "⏭️ Ignoring update from old timer #$timerId (current: #$currentTimerId)")
            return
        }

        val startTime = systemStartTime ?: return

        // Calculate elapsed time since playback started (in seconds) - like Swift
        val elapsedSystemTime = (System.currentTimeMillis() - startTime) / 1000

        // Calculate current timestamp based on start time + elapsed
        val currentTimestamp = playbackStartTime + elapsedSystemTime

        // Update timeline tick directly from native
        val timelineView = TuyaCameraPlatformViewRegistry.getTimelineView(devId)
        if (timelineView != null && !isDisposing) {
            try {
                val currentTimeMs = currentTimestamp * 1000
                timelineView.updateCurrentTime(currentTimeMs)
            } catch (e: Exception) {
                Log.e("PlaybackCameraView", "❌ Failed to update timeline: ${e.message}")
            }
        }

        // Send progress event to Flutter
        android.os.Handler(android.os.Looper.getMainLooper()).post {
            val eventData = mapOf(
                "timestamp" to currentTimestamp,
                "zeroClock" to zeroClock,
                "deviceId" to devId
            )
            PlaybackEventBus.eventSink?.success(
                mapOf("event" to "onPlaybackTick", "eventData" to eventData)
            )
        }
    }

    fun stopPlaybackTimer() {
        playbackTimer?.cancel()
        playbackTimer = null
        isProgressTimerRunning = false
    }

    private fun findSegmentForTimestamp(timestamp: Long): TimePieceBean? {
        // First try to find segment containing timestamp
        playbackItems?.firstOrNull {
            timestamp >= it.startTime && timestamp <= it.endTime
        }?.let { return it }

        // Smart fallback logic (like Swift)
        val items = playbackItems
        if (items != null && items.isNotEmpty()) {
            val first = items.first()
            val last = items.last()

            // If timestamp is too far from segments, return first
            if (timestamp > last.endTime + 3600 || timestamp < first.startTime - 3600) {
                return first
            }

            // Find nearest segment
            return items.lastOrNull { it.startTime <= timestamp } ?: first
        }

        return null
    }

    private fun verifyAndUpdateZeroClock() {
        val items = playbackItems
        if (items != null && items.isNotEmpty()) {
            val firstSegmentTime = items[0].startTime.toLong()
            val segmentCalendar = Calendar.getInstance().apply {
                timeInMillis = firstSegmentTime * 1000
            }

            val expectedZeroClock = Calendar.getInstance().apply {
                set(Calendar.YEAR, segmentCalendar.get(Calendar.YEAR))
                set(Calendar.MONTH, segmentCalendar.get(Calendar.MONTH))
                set(Calendar.DAY_OF_MONTH, segmentCalendar.get(Calendar.DAY_OF_MONTH))
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }.timeInMillis / 1000

            if (zeroClock != expectedZeroClock) {
                Log.w("PlaybackCameraView", "⚠️ ZeroClock mismatch! Updating: $zeroClock → $expectedZeroClock")
                zeroClock = expectedZeroClock

                // Update selectedDate to match
                selectedDate = Triple(
                    segmentCalendar.get(Calendar.YEAR),
                    segmentCalendar.get(Calendar.MONTH) + 1, // Calendar month is 0-based
                    segmentCalendar.get(Calendar.DAY_OF_MONTH)
                )
            }

            Log.d("PlaybackCameraView", "✅ ZeroClock verified: $zeroClock")
        }
    }

    // Playback-specific methods
    fun queryRecordDays(year: Int, month: Int, result: MethodChannel.Result) {
        // ✅ Check if disposing
        if (isDisposing) {
            Log.w("PlaybackCameraView", "⚠️ queryRecordDays called during dispose, ignoring")
            result.error("DISPOSING", "View is being disposed", null)
            return
        }

        if (!isConnected || mCameraP2P == null) {
            Log.w("PlaybackCameraView", "⚠️ queryRecordDays called quá sớm, chưa connect")
            result.error("SDK_NOT_READY", "Playback P2P not connected", null)
            return
        }
        mCameraP2P?.queryRecordDaysByMonth(year, month, object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                try {
                    Log.d("PlaybackCameraView", "Raw data from SDK: $data")
                    val monthDays = JSONObject.parseObject(data, MonthDays::class.java)
                    val dayList = monthDays.dataDays
                    val resultMap = hashMapOf<String, Any>("dataDays" to dayList)
                    result.success(resultMap)
                } catch (e: Exception) {
                    Log.e("PlaybackCameraView", "Parse error: ${e.message}")
                    result.error("PARSE_ERROR", "Error parsing MonthDays: ${e.message}", null)
                }
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                result.error("QUERY_DAYS_FAILED", "Code: $errCode", null)
            }
        }) ?: result.error("NULL_P2P", "No camera", null)
    }

    fun queryRecordTimeSliceByDay(year: Int, month: Int, day: Int, result: MethodChannel.Result? = null) {
        if (isDisposing) {
            Log.w("PlaybackCameraView", "⚠️ Disposing → skip queryRecordTimeSliceByDay")
            result?.error("DISPOSING", "View is being disposed", null)
            return
        }

        if (mCameraP2P == null) {
            Log.e("PlaybackCameraView", "❌ queryRecordTimeSliceByDay failed: mCameraP2P is null")
            result?.error("NULL_P2P", "Camera P2P not initialized", null)
            return
        }

        // 🔥 Reset flags for new date query
        hasReceivedFirstFrame = false
        hasStoppedEventSent = false  // Reset so we can send playback_stopped for this new session
        Log.d("PlaybackCameraView", "🔄 Reset hasReceivedFirstFrame and hasStoppedEventSent for new date query")

        // 🔥 Send loading start event to Flutter immediately
        android.os.Handler(android.os.Looper.getMainLooper()).post {
            PlaybackEventBus.eventSink?.success(
                mapOf(
                    "event" to "date_change_loading",
                    "deviceId" to devId,
                    "loading" to true
                )
            )
            Log.d("PlaybackCameraView", "📤 Sent date_change_loading event to Flutter")
        }

        // 🔥 Tăng queryId để đánh dấu query mới
        currentQueryId++
        val queryId = currentQueryId
        Log.d("PlaybackCameraView", "📅 [queryRecordTimeSliceByDay] year=$year, month=$month, day=$day (queryId=$queryId)")

        // ✅ Luôn chạy việc query này trong background thread
        GlobalScope.launch(Dispatchers.IO) {
            // ✅ Stop playback cũ trước khi query ngày mới
            if (isPlaybackActive) {
                Log.d("PlaybackCameraView", "🛑 Stopping old playback before querying new day")

                val stopCompleted = kotlinx.coroutines.CompletableDeferred<Boolean>()
                try {
                    mCameraP2P?.stopPlayBack(object : OperationDelegateCallBack {
                        override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                            Log.d("PlaybackCameraView", "✅ stopPlayBack success before query new day")
                            synchronized(playbackLock) { isPlaybackActive = false }
                            stopPlaybackTimer()
                            stopCompleted.complete(true)
                        }

                        override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                            Log.w("PlaybackCameraView", "⚠️ stopPlayBack failed ($errCode), still query new day")
                            synchronized(playbackLock) { isPlaybackActive = false }
                            stopPlaybackTimer()
                            stopCompleted.complete(true)
                        }
                    })
                } catch (e: Exception) {
                    Log.e("PlaybackCameraView", "❌ stopPlayBack exception: ${e.message}")
                    stopCompleted.complete(true)
                }
                stopCompleted.await()
            } else {
                stopPlaybackTimer()
            }

            // ✅ Sau khi stop xong thì query ngày mới
            queryNewDay(year, month, day, queryId, result)
        }
    }

    private fun queryNewDay(year: Int, month: Int, day: Int, queryId: Int, result: MethodChannel.Result?) {
        Log.d("PlaybackCameraView", "📼 Querying new day's segments ($year-$month-$day) [queryId=$queryId]")

        mCameraP2P?.queryRecordTimeSliceByDay(year, month, day, object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                if (isDisposing) {
                    Log.w("PlaybackCameraView", "⚠️ Disposing → skip onSuccess for queryId=$queryId")
                    result?.error("DISPOSING", "View disposed during query", null)
                    return
                }

                Log.d("PlaybackCameraView", "📦 Got playback data (queryId=$queryId): $data")
                try {
                    val recordInfoBean = JSONObject.parseObject(data, RecordInfoBean::class.java)
                    if (recordInfoBean.count != 0 && recordInfoBean.items != null && recordInfoBean.items.isNotEmpty()) {
                        playbackItems = recordInfoBean.items
                        hasLoadedSegments = true

                        // Reset current index
                        currentIndex = 0

                        // ✅ Prepare segments to send to Flutter
                        val segmentList = playbackItems!!.map {
                            mapOf(
                                "startTime" to it.startTime,
                                "endTime" to it.endTime,
                                "videoType" to 0
                            )
                        }

                        // ✅ Calculate zeroClock for that day
                        zeroClock = Calendar.getInstance().apply {
                            set(Calendar.YEAR, year)
                            set(Calendar.MONTH, month - 1)
                            set(Calendar.DAY_OF_MONTH, day)
                            set(Calendar.HOUR_OF_DAY, 0)
                            set(Calendar.MINUTE, 0)
                            set(Calendar.SECOND, 0)
                            set(Calendar.MILLISECOND, 0)
                        }.timeInMillis / 1000

                        Log.d("PlaybackCameraView", "🕒 zeroClock = $zeroClock, segment count=${segmentList.size}")

                        // ✅ Send result back to Flutter
                        android.os.Handler(android.os.Looper.getMainLooper()).post {
                            PlaybackEventBus.eventSink?.success(
                                mapOf(
                                    "event" to "onPlaybackSegments",
                                    "segments" to segmentList,
                                    "zeroClock" to zeroClock,
                                    "queryId" to queryId
                                )
                            )
                        }

                        // ✅ Auto-play first segment (if available)
                        val currentItems = playbackItems
                        if (!isDisposing && currentItems != null && currentItems.isNotEmpty()) {
                            Log.d("PlaybackCameraView", "▶️ Auto-playing first segment for $year-$month-$day [queryId=$queryId]")
                            playSegment(currentItems[0])
                        }

                        result?.success(mapOf("status" to "success", "segments" to segmentList))
                    } else {
                        Log.w("PlaybackCameraView", "⚠️ No playback items for $year-$month-$day [queryId=$queryId]")
                        hasLoadedSegments = false
                        playbackItems = emptyList()
                        result?.success(mapOf("status" to "empty"))
                    }
                } catch (e: Exception) {
                    Log.e("PlaybackCameraView", "❌ Parse error (queryId=$queryId): ${e.message}")
                    result?.error("PARSE_ERROR", e.message, null)
                }
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e("PlaybackCameraView", "❌ queryRecordTimeSliceByDay failed: $errCode [queryId=$queryId]")
                result?.error("QUERY_FAILED", "Error code: $errCode", null)
            }
        })
    }

    fun startPlayback(start: Int, end: Int, play: Int, result: MethodChannel.Result) {
        // ✅ Check if disposing
        if (isDisposing) {
            Log.w("PlaybackCameraView", "⚠️ startPlayback called during dispose, ignoring")
            result.error("DISPOSING", "View is being disposed", null)
            return
        }

        mCameraP2P?.startPlayBack(start, end, play,
            object : OperationDelegateCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                    Log.d("PlaybackCameraView", "Data: $data")
                    result.success("started")
//                    startPlaybackTimer()
                }

                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                    result.error("START_PLAYBACK_FAILED", "Error: $errCode", null)
                }
            },
            object : OperationDelegateCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {}
                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {}
            }
        ) ?: result.error("NULL_P2P", "No camera", null)
    }

    fun pausePlayback(result: MethodChannel.Result) {
        if (isDisposing) {
            Log.w("PlaybackCameraView", "⚠️ Disposing → skip pause")
            result.error("DISPOSING", "View is being disposed", null)
            return
        }

        Log.d("PlaybackCameraView", "⏸️ Pause playback SDK for devId=$devId")

        mCameraP2P?.pausePlayBack(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                stopPlaybackTimer()
                isManuallyPaused = true
                continuousPlayCount = 0  // Reset continuous counter on manual pause
                Log.d("PlaybackCameraView", "✅ Pause success → timer stopped")
                result.success("paused")
            }
            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e("PlaybackCameraView", "❌ Pause failed: $errCode")
                result.error("PAUSE_FAILED", "Error: $errCode", null)
            }
        }) ?: result.error("NULL_P2P", "Camera is null", null)
    }

    fun resumePlayback(result: MethodChannel.Result) {
        // ✅ Check if disposing
        if (isDisposing) {
            Log.w("PlaybackCameraView", "⚠️ resumePlayback called during dispose, ignoring")
            result.error("DISPOSING", "View is being disposed", null)
            return
        }

        Log.d("PlaybackCameraView", "▶️ Resume playback SDK for devId=$devId")

        mCameraP2P?.resumePlayBack(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
//                startPlaybackTimer()
                Log.d("PlaybackCameraView", "✅ Resume success → timer started")
                isManuallyPaused = false
                result.success("resumed")
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e("PlaybackCameraView", "❌ Resume failed: $errCode")
                result.error("RESUME_FAILED", "Error: $errCode", null)
            }
        }) ?: run {
            Log.e("PlaybackCameraView", "❌ resumePlayBack: mCameraP2P is null")
            result.error("NULL_P2P", "Camera is null", null)
        }
    }

    fun downloadPlaybackVideo(startTime: Int, duration: Int, result: MethodChannel.Result) {
        // ✅ Check if disposing
        if (isDisposing) {
            Log.w("PlaybackCameraView", "⚠️ downloadPlaybackVideo called during dispose, ignoring")
            result.error("DISPOSING", "View is being disposed", null)
            return
        }

        Log.d("PlaybackCameraView", "📥 downloadPlaybackVideo start=$startTime, duration=$duration")

        val devId = this.devId
        val endTime = startTime + duration

        // ✅ Kiểm tra thiết bị có hỗ trợ download không
        val cameraInstance = ThingIPCSdk.getCameraInstance()
        val cameraConfig = cameraInstance?.getCameraConfig(devId)
        val supportDownload = cameraConfig?.isSupportPlaybackDownload ?: false
        if (!supportDownload) {
            result.error("NOT_SUPPORTED", "Thiết bị không hỗ trợ tải video từ SD card", null)
            return
        }

        // ✅ Tìm và điều chỉnh range download phù hợp với segments (giống iOS)
        val adjustedRange = findAndAdjustDownloadRange(startTime, endTime)
        if (adjustedRange == null) {
            Log.e("PlaybackCameraView", "❌ No video data in range $startTime - $endTime")
            result.error("NO_VIDEO_DATA",
                "Không có video trong khoảng thời gian đã chọn. Vui lòng chọn đoạn có video (màu xanh trên timeline).",
                null)
            return
        }

        val finalStartTime = adjustedRange.first
        val finalEndTime = adjustedRange.second
        val finalDuration = finalEndTime - finalStartTime

        Log.d("PlaybackCameraView", "📊 Adjusted download range: $finalStartTime → $finalEndTime (duration: $finalDuration)")

        // ✅ Kiểm tra playback state (giống iOS)
        val isPlaying = synchronized(playbackLock) { isPlaybackActive }
        val isPaused = isManuallyPaused

        if (!isPlaying || isPaused) {
            Log.d("PlaybackCameraView", "⚠️ Playback not active, starting playback first before download")

            // Tìm segment chứa start time để bắt đầu playback
            val segment = findSegmentForTimestamp(finalStartTime.toLong())
            if (segment == null) {
                result.error("SEGMENT_NOT_FOUND", "Không tìm thấy segment phù hợp", null)
                return
            }

            // Start playback tại vị trí download
            playbackStartTime = finalStartTime.toLong()
            systemStartTime = System.currentTimeMillis()
            hasReceivedFirstFrame = false

            mCameraP2P?.startPlayBack(
                segment.startTime,
                segment.endTime,
                finalStartTime,
                object : OperationDelegateCallBack {
                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                        Log.d("PlaybackCameraView", "✅ Playback started for download")
                        synchronized(playbackLock) { isPlaybackActive = true }
                        isManuallyPaused = false

                        // ✅ Delay 1.5s như iOS để đợi playback ổn định
                        android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                            performDownload(finalStartTime, finalEndTime, result)
                        }, 1500)
                    }

                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                        Log.e("PlaybackCameraView", "❌ Failed to start playback for download: $errCode")
                        result.error("PLAYBACK_START_FAILED", "Không thể khởi động playback: Code $errCode", null)
                    }
                },
                null // Không cần finish callback cho download case
            )
        } else {
            // Playback đang chạy, tiến hành download luôn
            performDownload(finalStartTime, finalEndTime, result)
        }
    }

    // ✅ Hàm mới: Tìm và điều chỉnh range download (giống iOS)
    private fun findAndAdjustDownloadRange(startTime: Int, endTime: Int): Pair<Int, Int>? {
        val items = playbackItems
        if (items.isNullOrEmpty()) {
            return null
        }
        val overlappingSegments = mutableListOf<TimePieceBean>()
        // Tìm tất cả segments có overlap với download range
        for (segment in items) {
            val segmentStart = segment.startTime
            val segmentEnd = segment.endTime

            // Kiểm tra overlap giữa [startTime, endTime] và [segmentStart, segmentEnd]
            val hasOverlap = !(endTime < segmentStart || startTime > segmentEnd)

            if (hasOverlap) {
                overlappingSegments.add(segment)
            }
        }

        // Không có segment nào overlap
        if (overlappingSegments.isEmpty()) {
            Log.w("PlaybackCameraView", "⚠️ No segments found in range $startTime - $endTime")
            return null
        }
        // Tìm start sớm nhất và end muộn nhất trong overlapping segments
        var minStart = Int.MAX_VALUE
        var maxEnd = Int.MIN_VALUE

        for (segment in overlappingSegments) {
            minStart = kotlin.math.min(minStart, segment.startTime)
            maxEnd = kotlin.math.max(maxEnd, segment.endTime)
        }

        // Giới hạn theo range ban đầu
        val adjustedStart = kotlin.math.max(minStart, startTime)
        val adjustedEnd = kotlin.math.min(maxEnd, endTime)

        Log.d("PlaybackCameraView", "📊 Found ${overlappingSegments.size} overlapping segments")
        Log.d("PlaybackCameraView", "📊 Adjusted range: $adjustedStart → $adjustedEnd")

        return Pair(adjustedStart, adjustedEnd)
    }

    // ✅ Hàm mới: Thực hiện download thực tế
    private fun performDownload(startTime: Int, endTime: Int, result: MethodChannel.Result) {
        val publicDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_MOVIES)
        if (!publicDir.exists()) {
            publicDir.mkdirs()  // Tạo thư mục nếu chưa có
        }
        val folderPath = publicDir.absolutePath
        val fileName = "playback_${devId}_${startTime}_${endTime - startTime}.mp4"
        val fullPath = "$folderPath/$fileName"

        Log.d("PlaybackCameraView", "💾 Starting download to $fullPath")
        Log.d("PlaybackCameraView", "📊 Download params: start=$startTime, end=$endTime")

        // ✅ Flag để đảm bảo chỉ reply 1 lần
        var hasReplied = false
        var downloadProgress = 0
        var retryCount = 0
        val maxRetries = 3

        fun attemptDownload() {
            mCameraP2P?.startPlayBackDownload(
                startTime,
                endTime,
                folderPath,
                fileName,
                object : OperationDelegateCallBack {
                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                        Log.d("PlaybackCameraView", "✅ Download started successfully")
                        if (!hasReplied) {
                            hasReplied = true
                            result.success(mapOf("success" to true, "status" to "started"))
                        }
                    }

                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                        Log.e("PlaybackCameraView", "❌ Download start failed: $errCode (attempt ${retryCount + 1}/$maxRetries)")

                        if (retryCount < maxRetries - 1) {
                            retryCount++
                            Log.d("PlaybackCameraView", "🔄 Retrying download (attempt ${retryCount + 1}/$maxRetries)...")

                            // Delay trước khi retry
                            android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                                attemptDownload()
                            }, 1000L * retryCount) // Tăng delay theo số lần retry
                        } else {
                            if (!hasReplied) {
                                hasReplied = true
                                val errorMsg = when (errCode) {
                                    -3001 -> "Kết nối P2P bị mất"
                                    -3002 -> "Thiết bị không phản hồi"
                                    -3003 -> "Timeout khi gửi lệnh"
                                    else -> "Lỗi không xác định: Code $errCode"
                                }
                                result.error("DOWNLOAD_START_FAILED", errorMsg, null)
                            }
                        }
                    }
                },
                object : ProgressCallBack {
                    override fun onProgress(sessionId: Int, requestId: Int, pos: Int, camera: Any?) {
                        // ✅ Chỉ gửi event nếu progress thay đổi đáng kể
                        if (kotlin.math.abs(pos - downloadProgress) >= 5 || pos == 100) {
                            downloadProgress = pos
                            Log.d("PlaybackCameraView", "⬇️ Download progress: $pos%")
                            android.os.Handler(android.os.Looper.getMainLooper()).post {
                                PlaybackEventBus.eventSink?.success(
                                    mapOf("event" to "download_progress", "progress" to pos)
                                )
                            }
                        }
                    }
                },
                object : OperationDelegateCallBack {
                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                        Log.d("PlaybackCameraView", "✅ Download completed successfully")
                        // ✅ Quét media để file xuất hiện trong Gallery
                        MediaScannerConnection.scanFile(
                            context,
                            arrayOf(fullPath),
                            arrayOf("video/mp4")
                        ) { path, uri ->
                            Log.d("PlaybackCameraView", "📸 Media scanned: $uri (now visible in Gallery)")
                            // Optional: Nếu uri != null, bạn có thể emit uri thay vì fullPath để mở dễ hơn
                        }
                        android.os.Handler(android.os.Looper.getMainLooper()).post {
                            PlaybackEventBus.eventSink?.success(
                                mapOf(
                                    "event" to "download_completed",
                                    "filePath" to fullPath,
                                    "startTime" to startTime,
                                    "duration" to (endTime - startTime)
                                )
                            )
                        }
                    }

                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                        Log.e("PlaybackCameraView", "❌ Download failed during transfer: $errCode")
                        android.os.Handler(android.os.Looper.getMainLooper()).post {
                            val errorMsg = when (errCode) {
                                -4001 -> "Dung lượng lưu trữ không đủ"
                                -4002 -> "Lỗi ghi file"
                                -4003 -> "Download bị hủy"
                                else -> "Lỗi trong quá trình download: Code $errCode"
                            }
                            PlaybackEventBus.eventSink?.success(
                                mapOf("event" to "download_failed", "error" to errorMsg)
                            )
                        }
                    }
                }
            )
        }

        // Bắt đầu download lần đầu
        attemptDownload()
    }

    fun stopPlayback(result: MethodChannel.Result) {
        Log.d("PlaybackCameraView", "🛑 stopPlayback called - stopping timer and clearing state")

        // 🔥 CRITICAL: Stop timer IMMEDIATELY (synchronous)
        stopPlaybackTimer()

        // 🔥 Increment queryId to invalidate all old events
        currentQueryId++
        Log.d("PlaybackCameraView", "🔢 QueryId incremented to $currentQueryId (invalidating old events)")

        // Clear state immediately to prevent conflicts
        synchronized(playbackLock) {
            isPlaybackActive = false
        }
        systemStartTime = null  // Reset system time
        playbackStartTime = 0L
        currentIndex = 0
        hasLoadedSegments = false
        isManuallyPaused = false
        hasReceivedFirstFrame = false  // Reset first frame flag (like Swift)
        continuousPlayCount = 0  // Reset continuous play counter

        mCameraP2P?.stopPlayBack(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d("PlaybackCameraView", "✅ stopPlayback SDK success")
                playbackItems = null // Clear segments after stop

                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    // 🔥 Send playback_stopped event to Flutter (only if not already sent)
                    if (!hasStoppedEventSent) {
                        hasStoppedEventSent = true
                        PlaybackEventBus.eventSink?.success(
                            mapOf("event" to "playback_stopped", "deviceId" to devId)
                        )
                        Log.d("PlaybackCameraView", "📤 Sent playback_stopped event")
                    } else {
                        Log.d("PlaybackCameraView", "⏭️ Skip duplicate playback_stopped event")
                    }
                }
                result.success("stopped")
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e("PlaybackCameraView", "❌ stopPlayback SDK failed: $errCode")
                // Still send stopped event even on failure (only if not already sent)
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    if (!hasStoppedEventSent) {
                        hasStoppedEventSent = true
                        PlaybackEventBus.eventSink?.success(
                            mapOf("event" to "playback_stopped", "deviceId" to devId)
                        )
                        Log.d("PlaybackCameraView", "📤 Sent playback_stopped event (on failure)")
                    } else {
                        Log.d("PlaybackCameraView", "⏭️ Skip duplicate playback_stopped event (on failure)")
                    }
                }
                result.error("STOP_FAILED", "Error: $errCode", null)
            }
        }) ?: result.error("NULL_P2P", "Camera is null", null)
    }

    // ============= SNAPSHOT WITH CONFIG =============







    // ============= VIDEO CLARITY =============
    fun getVideoClarity(result: MethodChannel.Result) {
        mCameraP2P?.getVideoClarity(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                val clarity = data?.toIntOrNull() ?: 2
                val clarityText = when (clarity) {
                    2 -> "SD"
                    4 -> "HD"
                    8 -> "Ultra HD"
                    0xFFFF -> "Audio-only"
                    else -> "Unknown"
                }
                result.success(mapOf("clarity" to clarity, "clarityText" to clarityText))
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                result.error("GET_CLARITY_FAILED", "Error code: $errCode", null)
            }
        }) ?: result.error("NULL_P2P", "Camera P2P not initialized", null)
    }

    fun setVideoClarity(clarity: Int, result: MethodChannel.Result) {
        Log.d("PlaybackCameraView", "📹 Setting video clarity: $clarity")

        mCameraP2P?.setVideoClarity(clarity, object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                val clarityText = when (clarity) {
                    2 -> "SD"
                    4 -> "HD"
                    8 -> "Ultra HD"
                    0xFFFF -> "Audio-only"
                    else -> "Unknown"
                }
                result.success(mapOf("success" to true, "clarity" to clarity, "clarityText" to clarityText))
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                result.error("SET_CLARITY_FAILED", "Error code: $errCode", null)
            }
        }) ?: result.error("NULL_P2P", "Camera P2P not initialized", null)
    }







    fun forceDisconnect(result: MethodChannel.Result) {
        Log.d("PlaybackCameraView", "🔌 forceDisconnect called - cleaning up P2P connection")

        // 🔥 Stop everything first
        stopPlaybackTimer()

        // Increment queryId to invalidate pending operations
        currentQueryId++

        // Clear all state
        synchronized(playbackLock) {
            isPlaybackActive = false
        }
        systemStartTime = null
        playbackStartTime = 0L
        currentIndex = 0
        hasLoadedSegments = false
        isManuallyPaused = false
        hasReceivedFirstFrame = false
        playbackItems = null

        // Try to stop playback first (best effort, no callback wait)
        try {
            mCameraP2P?.stopPlayBack(object : OperationDelegateCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                    Log.d("PlaybackCameraView", "✅ Playback stopped before disconnect")
                }
                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                    Log.w("PlaybackCameraView", "⚠️ Stop failed before disconnect: $errCode")
                }
            })
        } catch (e: Exception) {
            Log.w("PlaybackCameraView", "⚠️ Exception stopping playback: ${e.message}")
        }

        // Disconnect P2P
        try {
            mCameraP2P?.disconnect(object : OperationDelegateCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                    Log.d("PlaybackCameraView", "✅ P2P disconnected")
                    isConnected = false
                    hasConnected = false
                    result.success("disconnected")
                }
                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                    Log.w("PlaybackCameraView", "⚠️ Disconnect failed: $errCode (continuing anyway)")
                    isConnected = false
                    hasConnected = false
                    result.success("disconnected")
                }
            })
        } catch (e: Exception) {
            Log.e("PlaybackCameraView", "❌ Exception during disconnect: ${e.message}")
            isConnected = false
            hasConnected = false
            result.error("DISCONNECT_ERROR", e.message, null)
        }
    }

    fun seekToTimestamp(timestampInDay: Int, result: MethodChannel.Result) {
        val absoluteTimestamp = zeroClock + timestampInDay
        seekToAbsoluteTimestamp(absoluteTimestamp, result)
    }

    fun seekToAbsoluteTimestamp(absoluteTimestamp: Long, result: MethodChannel.Result) {
        if (isDisposing) {
            Log.w("PlaybackCameraView", "⚠️ Disposing → skip seek")
            result.error("DISPOSING", "View is being disposed", null)
            return
        }

        // ✅ Prevent overlapping seek operations
        if (isSeekInProgress) {
            Log.w("PlaybackCameraView", "⚠️ Seek already in progress, ignoring new seek request")
            result.error("SEEK_IN_PROGRESS", "Previous seek operation still in progress", null)
            return
        }

        // Check if we have segments
        if (playbackItems.isNullOrEmpty()) {
            Log.w("PlaybackCameraView", "⚠️ No segments available for seek")
            result.error("NO_SEGMENTS", "No playback segments available", null)
            return
        }

        isSeekInProgress = true
        lastSeekTimestamp = absoluteTimestamp
        continuousPlayCount = 0  // Reset continuous counter on manual seek

        // 🔥 FIX: Stop timer immediately before seeking (like Swift)
        stopPlaybackTimer()
        Log.d("PlaybackCameraView", "🛑 Timer stopped before seek")

        val timelineView = TuyaCameraPlatformViewRegistry.getTimelineView(devId)

        // Run seek operation in background thread
        GlobalScope.launch(Dispatchers.IO) {
            try {
                // 🔥 Verify and update zeroClock if needed (like Swift)
                verifyAndUpdateZeroClock()

                // Recalculate absolute timestamp with correct zeroClock
                val correctedTimestamp = if (selectedDate != null) {
                    val calendar = Calendar.getInstance().apply {
                        set(Calendar.YEAR, selectedDate!!.first)
                        set(Calendar.MONTH, selectedDate!!.second - 1)
                        set(Calendar.DAY_OF_MONTH, selectedDate!!.third)
                        set(Calendar.HOUR_OF_DAY, 0)
                        set(Calendar.MINUTE, 0)
                        set(Calendar.SECOND, 0)
                        set(Calendar.MILLISECOND, 0)
                    }
                    val correctZeroClock = calendar.timeInMillis / 1000
                    correctZeroClock + (absoluteTimestamp - zeroClock)
                } else {
                    absoluteTimestamp
                }

                // Find segment outside synchronized block
                val segment = findSegmentForTimestamp(absoluteTimestamp)
                if (segment == null) {
                    withContext(Dispatchers.Main) {
                        result.error("SEGMENT_NOT_FOUND", "Không có đoạn phù hợp với timestamp=$absoluteTimestamp", null)
                    }
                    return@launch // finally block will reset flag
                }

                // ✅ Check if disposing after finding segment
                if (isDisposing) {
                    Log.w("PlaybackCameraView", "⚠️ Disposing detected during seek, aborting")
                    withContext(Dispatchers.Main) {
                        result.error("DISPOSING", "View is being disposed", null)
                    }
                    return@launch // finally block will reset flag
                }

                Log.d("PlaybackCameraView", "⏩ Seeking to segment: $segment at absoluteTimestamp=$absoluteTimestamp")

                // ✅ CRITICAL FIX: Stop timer IMMEDIATELY before stopping playback
                stopPlaybackTimer()
                Log.d("PlaybackCameraView", "🛑 Timer stopped immediately before seek")

                // Check if playback is active (synchronized read)
                val wasPlaybackActive = synchronized(playbackLock) { isPlaybackActive }

                // Stop current playback first and wait for it to complete
                if (wasPlaybackActive && !isDisposing) {
                    Log.d("PlaybackCameraView", "⏸️ Stopping current playback before seek")
                    val stopLatch = java.util.concurrent.CountDownLatch(1)

                    withContext(Dispatchers.Main) {
                        mCameraP2P?.stopPlayBack(object : OperationDelegateCallBack {
                            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                                Log.d("PlaybackCameraView", "✅ Previous playback stopped")
                                timelineView?.let {
                                    android.os.Handler(android.os.Looper.getMainLooper()).post {
                                        it.updateCurrentTime(absoluteTimestamp * 1000)
                                        it.timelineView.setCanQueryData() // 🟢 Bật lại render
                                    }
                                }
                                synchronized(playbackLock) {
                                    isPlaybackActive = false
                                }
                                stopLatch.countDown()
                            }
                            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                                Log.w("PlaybackCameraView", "⚠️ Stop playback failed: $errCode, continuing anyway")
                                synchronized(playbackLock) {
                                    isPlaybackActive = false
                                }
                                stopLatch.countDown()
                            }
                        })
                    }

                    // Wait up to 3 seconds for stop to complete
                    try {
                        val stopped = stopLatch.await(3000, java.util.concurrent.TimeUnit.MILLISECONDS)
                        if (!stopped) {
                            Log.w("PlaybackCameraView", "⚠️ Stop timeout, forcing continue")
                            synchronized(playbackLock) {
                                isPlaybackActive = false
                            }
                        }
                    } catch (e: InterruptedException) {
                        Log.w("PlaybackCameraView", "⚠️ Interrupted while waiting for stop")
                    }

                    // ✅ Additional delay to ensure SDK is fully ready
                    Thread.sleep(300)
                    Log.d("PlaybackCameraView", "⏳ Waited 300ms for SDK to stabilize")
                }

                // ✅ Final check before starting playback
                if (isDisposing) {
                    Log.w("PlaybackCameraView", "⚠️ Disposing detected before performSeekPlayback, aborting")
                    withContext(Dispatchers.Main) {
                        result.error("DISPOSING", "View is being disposed", null)
                    }
                    isSeekInProgress = false
                    return@launch
                }

                performSeekPlayback(segment, absoluteTimestamp, timelineView, result)

            } catch (e: Exception) {
                Log.e("PlaybackCameraView", "❌ Seek error: ${e.message}", e)
                withContext(Dispatchers.Main) {
                    result.error("SEEK_ERROR", e.message, null)
                }
            } finally {
                // 🔥 CRITICAL: Always reset seek flag in finally block
                isSeekInProgress = false
                Log.d("PlaybackCameraView", "✅ Seek operation completed (flag reset)")
            }
        }
    }

    private var seekRetryCount = 0
    private val MAX_SEEK_RETRIES = 3

    private fun performSeekPlayback(
        segment: TimePieceBean,
        absoluteTimestamp: Long,
        timelineView: TimelinePlatformView?,
        result: MethodChannel.Result
    ) {
        // ✅ Check disposing flag one more time before starting playback
        if (isDisposing) {
            Log.w("PlaybackCameraView", "⚠️ Disposing flag set in performSeekPlayback, aborting")
            result.error("DISPOSING", "View is being disposed", null)
            // Note: isSeekInProgress will be reset by finally block in caller
            return
        }

        synchronized(playbackLock) {
            currentIndex = playbackItems?.indexOf(segment) ?: 0

            val playTime = when {
                absoluteTimestamp < segment.startTime -> {
                    Log.w("PlaybackCameraView", "⚠️ Fallback: timestamp < segment.start → play từ đầu đoạn ${segment.startTime}")
                    segment.startTime.toInt()
                }
                absoluteTimestamp > segment.endTime -> {
                    Log.w("PlaybackCameraView", "⚠️ Fallback: timestamp > segment.end → cũng play từ đầu đoạn ${segment.startTime}")
                    segment.startTime.toInt()
                }
                else -> {
                    Log.d("PlaybackCameraView", "✅ Play trong đoạn hợp lệ")
                    absoluteTimestamp.toInt()
                }
            }

            // ✅ Setup progress tracking - DO NOT set systemStartTime here
            // It will be set in startPlaybackTimer() after SDK callback succeeds
            playbackStartTime = playTime.toLong()
            hasReceivedFirstFrame = false  // Reset first frame flag

            Log.d("PlaybackCameraView", "📍 Seek playback: segment=${segment.startTime}→${segment.endTime}, playTime=$playTime")

            android.os.Handler(android.os.Looper.getMainLooper()).post {
                // ✅ Double check disposing flag right before SDK call
                if (isDisposing) {
                    Log.w("PlaybackCameraView", "⚠️ Disposing during post handler, skipping startPlayBack")
                    isSeekInProgress = false
                    result.error("DISPOSING", "View is being disposed", null)
                    return@post
                }
                mCameraP2P?.startPlayBack(
                    segment.startTime,
                    segment.endTime,
                    playTime,
                    object : OperationDelegateCallBack {
                        override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                            Log.d("PlaybackCameraView", "✅ Seek playback started from $absoluteTimestamp")
                            synchronized(playbackLock) { isPlaybackActive = true }
                            isManuallyPaused = false
                            seekRetryCount = 0  // Reset retry count on success
                            // Note: isSeekInProgress will be reset by finally block

                            // 🟢 Bật lại render timeline
                            timelineView?.let {
                                android.os.Handler(android.os.Looper.getMainLooper()).post {
                                    it.timelineView.setCanQueryData()
                                    it.updateCurrentTime(absoluteTimestamp * 1000)
                                }
                            }

                            // ⏱️ Luôn khởi động lại timer — kể cả khi callback delay
                            startPlaybackTimer()

                            result.success("ok")
                        }

                        override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                            Log.e("PlaybackCameraView", "❌ Seek failed: $errCode - ${getErrorMessage(errCode)}")

                            // 🔥 FIX: Handle -41001 (No response from device) with retry
                            if (errCode == -41001 && seekRetryCount < MAX_SEEK_RETRIES) {
                                seekRetryCount++
                                Log.w("PlaybackCameraView", "🔄 Retrying seek (attempt $seekRetryCount/$MAX_SEEK_RETRIES) after error -41001")

                                // Reconnect P2P if needed
                                android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                                    if (!isDisposing) {
                                        reconnectAndRetrySeek(segment, absoluteTimestamp, timelineView, result)
                                    }
                                }, 1000L * seekRetryCount)  // Exponential backoff
                                return
                            }

                            synchronized(playbackLock) {
                                isPlaybackActive = false
                            }
                            seekRetryCount = 0

                            // Send detailed error to Flutter
                            val errorMessage = when (errCode) {
                                -41001 -> "Device not responding - Please check camera connection"
                                -3 -> "Connection timeout - Please retry"
                                -105 -> "Authentication failed - Please reconnect"
                                else -> "Seek failed with error code: $errCode"
                            }

                            // Note: isSeekInProgress will be reset by finally block
                            result.error("SEEK_FAILED", errorMessage, mapOf("errCode" to errCode))
                        }
                    },
                    object : OperationDelegateCallBack {
                        override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                            Log.d("PlaybackCameraView", "⏭ Finished segment after seek")

                            // 🔥 CRITICAL: Stop timer when segment finishes
                            stopPlaybackTimer()

                            if (isDisposing) {
                                Log.w("PlaybackCameraView", "⚠️ Disposing → skip auto next segment after seek")
                                return
                            }

                            if (isManuallyPaused) {
                                Log.d("PlaybackCameraView", "⏸️ Stop auto next vì đang pause")
                                return
                            }

                            // 🔥 FIX: KHÔNG auto-play khi seek - chỉ gửi event finished
                            // Tránh deadlock khi seek đến cuối segment
                            Log.d("PlaybackCameraView", "✅ Seek finished at end of segment - NOT auto-playing next")
                            synchronized(playbackLock) {
                                isPlaybackActive = false
                            }

                            android.os.Handler(android.os.Looper.getMainLooper()).post {
                                PlaybackEventBus.eventSink?.success(mapOf(
                                    "event" to "playback_finished",
                                    "reason" to "seek_to_segment_end"
                                ))
                                Log.d("PlaybackCameraView", "📤 Sent playback_finished event after seek")
                            }
                        }

                        override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                            Log.e("PlaybackCameraView", "❌ Finish callback failed after seek: $errCode")
                            stopPlaybackTimer()
                            synchronized(playbackLock) {
                                isPlaybackActive = false
                            }
                        }
                    }
                )
            }
        }
    }

    // 🔥 Helper function to get human-readable error message
    private fun getErrorMessage(errCode: Int): String {
        return when (errCode) {
            -41001 -> "No response from device"
            -3 -> "Connection timeout"
            -105 -> "Authentication failed"
            -3001 -> "P2P connection lost"
            -3002 -> "Device offline"
            -3003 -> "Command timeout"
            else -> "Unknown error"
        }
    }

    // 🔥 Reconnect P2P and retry seek operation
    private fun reconnectAndRetrySeek(
        segment: TimePieceBean,
        absoluteTimestamp: Long,
        timelineView: TimelinePlatformView?,
        result: MethodChannel.Result
    ) {
        Log.d("PlaybackCameraView", "🔌 Attempting to reconnect P2P and retry seek...")

        // First check if P2P is still connected
        if (!isConnected || mCameraP2P == null) {
            Log.w("PlaybackCameraView", "⚠️ P2P lost, reconnecting...")

            // Recreate P2P connection
            GlobalScope.launch(Dispatchers.IO) {
                try {
                    // Disconnect old connection if exists
                    mCameraP2P?.disconnect(null)
                    Thread.sleep(500)

                    // Create new P2P connection
                    withContext(Dispatchers.Main) {
                        connectToCamera()  // This will reconnect
                    }

                    // Wait for connection
                    Thread.sleep(2000)

                    // Retry seek after reconnection
                    if (isConnected && !isDisposing) {
                        Log.d("PlaybackCameraView", "✅ P2P reconnected, retrying seek...")
                        withContext(Dispatchers.Main) {
                            performSeekPlayback(segment, absoluteTimestamp, timelineView, result)
                        }
                    } else {
                        Log.e("PlaybackCameraView", "❌ Failed to reconnect P2P")
                        withContext(Dispatchers.Main) {
                            result.error("RECONNECT_FAILED", "Failed to reconnect to camera", null)
                        }
                    }
                } catch (e: Exception) {
                    Log.e("PlaybackCameraView", "❌ Reconnection exception: ${e.message}")
                    withContext(Dispatchers.Main) {
                        result.error("RECONNECT_ERROR", e.message, null)
                    }
                }
            }
        } else {
            // P2P still connected, just retry seek
            Log.d("PlaybackCameraView", "📡 P2P still connected, retrying seek directly...")
            performSeekPlayback(segment, absoluteTimestamp, timelineView, result)
        }
    }

    fun getSupportedPlaybackSpeeds(result: MethodChannel.Result) {
        try {
            val cameraInstance = ThingIPCSdk.getCameraInstance()
            val cameraConfig = cameraInstance?.getCameraConfig(devId)
            if (cameraConfig != null) {
                val supportedSpeeds = cameraConfig.getSupportPlaySpeedList()
                Log.d("PlaybackCameraView", "Supported speeds: $supportedSpeeds")
                result.success(mapOf("supportedSpeeds" to supportedSpeeds))
            } else {
                result.error("NO_CAMERA_CONFIG", "CameraConfig is null", null)
            }
        } catch (e: Exception) {
            result.error("GET_SPEEDS_FAILED", e.message, null)
        }
    }

    // 🔥 FIX: Recovery function when P2P fails
    private fun tryRecoverP2P() {
        if (isDisposing) {
            Log.w("PlaybackCameraView", "⚠️ Disposing, skip recovery")
            return
        }

        GlobalScope.launch(Dispatchers.IO) {
            Log.d("PlaybackCameraView", "🔧 Starting P2P recovery...")

            // Stop current playback
            synchronized(playbackLock) {
                isPlaybackActive = false
            }
            stopPlaybackTimer()

            // Try to disconnect first
            try {
                val disconnectLatch = java.util.concurrent.CountDownLatch(1)
                mCameraP2P?.disconnect(object : OperationDelegateCallBack {
                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                        Log.d("PlaybackCameraView", "✅ Disconnected for recovery")
                        disconnectLatch.countDown()
                    }
                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                        Log.w("PlaybackCameraView", "⚠️ Disconnect failed: $errCode")
                        disconnectLatch.countDown()
                    }
                })
                disconnectLatch.await(2000, java.util.concurrent.TimeUnit.MILLISECONDS)
            } catch (e: Exception) {
                Log.e("PlaybackCameraView", "❌ Recovery disconnect error: ${e.message}")
            }

            isConnected = false
            hasConnected = false

            // Wait a bit for SDK to stabilize
            Thread.sleep(1000)

            // Try to reconnect
            if (!isDisposing) {
                withContext(Dispatchers.Main) {
                    Log.d("PlaybackCameraView", "🔄 Attempting reconnect...")
                    // Reconnect will be handled by Flutter side
                    PlaybackEventBus.eventSink?.success(
                        mapOf(
                            "event" to "p2p_recovery_needed",
                            "deviceId" to devId,
                            "message" to "P2P connection needs recovery"
                        )
                    )
                }
            }
        }
    }

    fun setPlayBackSpeed(speed: Int, result: MethodChannel.Result) {
        if (!hasConnected || mCameraP2P == null) {
            Log.e("PlaybackCameraView", "❌ SDK chưa sẵn sàng: hasConnected=$hasConnected, mCameraP2P=${mCameraP2P != null}")
            result.error("SDK_NOT_READY", "Tuya SDK chưa được khởi tạo", null)
            return
        }

        if (!hasLoadedSegments || playbackItems.isNullOrEmpty()) {
            Log.w("PlaybackCameraView", "⚠️ Chưa có segment hoặc chưa load xong")
            result.error("SEGMENT_NOT_READY", "Chưa sẵn sàng phát lại", null)
            return
        }

        mCameraP2P?.setPlayBackSpeed(speed, object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d("PlaybackCameraView", "✅ setPlayBackSpeed success: $speed")
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    PlaybackEventBus.eventSink?.success(
                        mapOf(
                            "event" to "playback_speed_changed",
                            "deviceId" to devId,
                            "speedText" to "${speed}×"
                        )
                    )
                }
                result.success("success")
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e("PlaybackCameraView", "❌ setPlayBackSpeed failed: $errCode")
                result.error("SET_SPEED_FAILED", "Error: $errCode", null)
            }
        }) ?: result.error("NULL_P2P", "Camera is null", null)
    }

    override fun dispose() {
        Log.d("PlaybackCameraView", "🧹 dispose PLAYBACK camera view - START")
        // ✅ CRITICAL: Set disposing flag FIRST to stop all ongoing operations
        isDisposing = true

        try {
            // ✅ Stop timer IMMEDIATELY (synchronous)
            stopPlaybackTimer()
            Log.d("PlaybackCameraView", "✅ Timer stopped")

            // ✅ Increment queryId to invalidate all pending operations
            currentQueryId++
            Log.d("PlaybackCameraView", "🔢 QueryId incremented to $currentQueryId")

            // ✅ Clear state immediately
            synchronized(playbackLock) {
                isPlaybackActive = false
            }
            systemStartTime = null
            playbackStartTime = 0L
            currentIndex = 0
            hasLoadedSegments = false
            isManuallyPaused = false
            hasReceivedFirstFrame = false
            isProgressTimerRunning = false
            playbackItems = null
            selectedDate = null
            Log.d("PlaybackCameraView", "✅ State cleared")

            // 🔥 CRITICAL FIX: SYNCHRONOUS cleanup - must complete before returning
            // This prevents race condition when LiveCameraPlatformView is created
            val cleanupLatch = java.util.concurrent.CountDownLatch(1)
            val p2pRef = mCameraP2P

            if (p2pRef != null) {
                // Stop playback first (synchronous wait)
                val stopLatch = java.util.concurrent.CountDownLatch(1)
                try {
                    p2pRef.stopPlayBack(object : OperationDelegateCallBack {
                        override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                            Log.d("PlaybackCameraView", "✅ Playback stopped successfully")
                            stopLatch.countDown()
                        }

                        override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                            Log.w("PlaybackCameraView", "⚠️ Stop playback failed: $errCode (continuing anyway)")
                            stopLatch.countDown()
                        }
                    })
                } catch (e: Exception) {
                    Log.w("PlaybackCameraView", "⚠️ stopPlayBack exception: ${e.message}")
                    stopLatch.countDown()
                }

                // Wait for stop playback (max 1 second)
                try {
                    stopLatch.await(1000, java.util.concurrent.TimeUnit.MILLISECONDS)
                } catch (e: InterruptedException) {
                    Log.w("PlaybackCameraView", "⚠️ Interrupted while waiting for stop")
                }

                // Disconnect P2P (synchronous wait)
                val disconnectLatch = java.util.concurrent.CountDownLatch(1)
                try {
                    p2pRef.disconnect(object : OperationDelegateCallBack {
                        override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                            Log.d("PlaybackCameraView", "✅ P2P disconnected successfully")
                            disconnectLatch.countDown()
                        }

                        override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                            Log.w("PlaybackCameraView", "⚠️ P2P disconnect failed: $errCode (continuing anyway)")
                            disconnectLatch.countDown()
                        }
                    })
                } catch (e: Exception) {
                    Log.w("PlaybackCameraView", "⚠️ disconnect exception: ${e.message}")
                    disconnectLatch.countDown()
                }

                // Wait for disconnect (max 1 second)
                try {
                    disconnectLatch.await(1000, java.util.concurrent.TimeUnit.MILLISECONDS)
                } catch (e: InterruptedException) {
                    Log.w("PlaybackCameraView", "⚠️ Interrupted while waiting for disconnect")
                }

                // Destroy P2P object
                try {
                    p2pRef.destroyP2P()
                    Log.d("PlaybackCameraView", "✅ P2P destroyed")
                } catch (e: Exception) {
                    Log.w("PlaybackCameraView", "⚠️ destroyP2P exception: ${e.message}")
                }

                // 🔥 CRITICAL: Remove all listeners before clearing reference
                try {
                    p2pCameraListener?.let { listener ->
                        p2pRef.removeOnP2PCameraListener(listener)
                        Log.d("PlaybackCameraView", "✅ P2P listener removed")
                    }
                } catch (e: Exception) {
                    Log.w("PlaybackCameraView", "⚠️ Remove listener exception: ${e.message}")
                }

                // Clear references
                mCameraP2P = null
                p2pCameraListener = null
            }

            // 🔥 Clear all references to help GC and prevent memory leak
            playbackTimer?.cancel()
            playbackTimer = null
            systemStartTime = null
            continuousPlayCount = 0
            seekRetryCount = 0

            // Unregister from registry

            Log.d("PlaybackCameraView", "✅ Unregistered from registry")

            // Send playback_stopped event (only if not already sent)
            android.os.Handler(android.os.Looper.getMainLooper()).post {
                if (!hasStoppedEventSent) {
                    hasStoppedEventSent = true
                    PlaybackEventBus.eventSink?.success(
                        mapOf("event" to "playback_stopped", "deviceId" to devId)
                    )
                    Log.d("PlaybackCameraView", "📤 Sent playback_stopped event from dispose")
                } else {
                    Log.d("PlaybackCameraView", "⏭️ Skip duplicate playback_stopped event in dispose")
                }
            }

            // ✅ Call parent dispose (skip P2P cleanup since we already did it)
            // Just cleanup view-related resources
            isConnected = false
            hasConnected = false
            isPreviewReady = false
            pendingCalls.clear()

            Log.d("PlaybackCameraView", "✅ dispose PLAYBACK camera view - COMPLETED")

        } catch (t: Throwable) {
            Log.e("PlaybackCameraView", "❌ dispose fatal error: ${t.message}", t)
        }
    }
}
