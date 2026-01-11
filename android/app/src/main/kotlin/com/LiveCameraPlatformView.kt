package com.camera_app.presentation

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.core.app.ActivityCompat
import com.alibaba.fastjson.JSONObject
import com.thingclips.smart.sdk.api.IResultCallback
import androidx.core.content.ContextCompat
import com.camera_app.multi_camera.TuyaMultiCameraPlugin
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.android.camera.sdk.api.IThingCameraMessage
import com.thingclips.smart.android.camera.sdk.api.IThingIPCPTZ
import com.thingclips.smart.camera.camerasdk.bean.ThingVideoFrameInfo
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.AbsP2pCameraListener
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.OperationDelegateCallBack
import com.thingclips.smart.home.sdk.ThingHomeSdk
import com.thingclips.smart.home.sdk.callback.IThingResultCallback
import com.thingclips.smart.ipc.messagecenter.bean.CameraMessageClassifyBean
import com.thingclips.smart.sdk.api.IThingDataCallback
import com.thingclips.smart.sdk.bean.message.MessageListBean
import com.thingclips.smart.sdk.bean.message.MessageType
import com.thingclips.smart.camera.middleware.p2p.IThingSmartCameraP2P
import com.thingclips.smart.camera.middleware.widget.ThingCameraView
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.GlobalScope
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.File
import java.nio.ByteBuffer
import java.util.concurrent.atomic.AtomicBoolean
import com.camera_app.multi_camera.TuyaCameraConnectionService
import com.camera_app.multi_camera.TuyaMultiCameraManager

class LiveCameraPlatformView(
    context: Context,
    messenger: BinaryMessenger,
    id: Int,
    creationParams: Map<String, Any>?
) : BaseCameraPlatformView(context, messenger, id, creationParams) {

    // Live-specific properties
    private val sentLiveStarted = AtomicBoolean(false)
    private var isRecordingNow = false
    private var lastRecordActionAt = 0L
    private var hasReportedFirstFrame = false
    private var cameraMessage: IThingCameraMessage? = null
    public var ptzManager: IThingIPCPTZ? = null

    // Multi-lens properties
    private val isMultiLens: Boolean = creationParams?.get("isMultiLens") as? Boolean ?: false
    private val lensIndex: Int = (creationParams?.get("lensIndex") as? Number)?.toInt() ?: 0
    private val lensType: Int = (creationParams?.get("lensType") as? Number)?.toInt() ?: 0
    private val viewIndex: Int = (creationParams?.get("viewIndex") as? Number)?.toInt() ?: 0
    private var multiLensRetryCount = 0 // ✅ Retry counter for multi-lens P2P connection

    private fun justDid(ms: Long) = System.currentTimeMillis() - lastRecordActionAt < ms

    companion object {
        var isLiveSessionActive = false

        // Multi-lens shared P2P management
        private val multiLensP2PMap = mutableMapOf<String, IThingSmartCameraP2P<Any>>()
        private val multiLensViewCountMap = mutableMapOf<String, Int>()
        private val multiLensExpectedCountMap = mutableMapOf<String, Int>()
        private val multiLensPreviewStartedMap = mutableMapOf<String, Boolean>()

        fun getOrCreateMultiLensP2P(devId: String): IThingSmartCameraP2P<Any>? {
            return multiLensP2PMap.getOrPut(devId) {
                ThingIPCSdk.getCameraInstance()?.createCameraP2P(devId) ?: return null
            }
        }

        fun registerMultiLensView(devId: String, expectedCount: Int) {
            multiLensExpectedCountMap[devId] = expectedCount
            multiLensViewCountMap[devId] = (multiLensViewCountMap[devId] ?: 0) + 1
            Log.d("LiveCameraView", "📸 [MULTI-LENS] Registered view for $devId: ${multiLensViewCountMap[devId]}/$expectedCount")
        }

        fun isAllViewsReady(devId: String): Boolean {
            val current = multiLensViewCountMap[devId] ?: 0
            val expected = multiLensExpectedCountMap[devId] ?: 1
            return current >= expected
        }

        fun isPreviewStarted(devId: String): Boolean {
            return multiLensPreviewStartedMap[devId] ?: false
        }

        fun setPreviewStarted(devId: String, started: Boolean) {
            multiLensPreviewStartedMap[devId] = started
        }

        fun cleanupMultiLens(devId: String) {
            Log.d("LiveCameraView", "🧹 [MULTI-LENS] Cleanup for $devId")
            multiLensViewCountMap.remove(devId)
            multiLensExpectedCountMap.remove(devId)
            multiLensPreviewStartedMap.remove(devId)
            multiLensP2PMap[devId]?.let { p2p ->
                try {
                    p2p.stopPreview(null)
                    p2p.disconnect(null)
                    p2p.destroyP2P()
                } catch (e: Exception) {
                    Log.w("LiveCameraView", "⚠️ Multi-lens cleanup error: ${e.message}")
                }
            }
            multiLensP2PMap.remove(devId)
        }

        /**
         * 🔥 FIX: Check if there are multi-lens views being created for this device
         * Used to detect when single-lens view is being replaced by multi-lens views
         */
        fun hasMultiLensSession(devId: String): Boolean {
            return multiLensP2PMap.containsKey(devId) ||
                   (multiLensViewCountMap[devId] ?: 0) > 0
        }
    }

    init {
        Log.d("LiveCameraView", "📦 creationParams: $creationParams")
        Log.d("LiveCameraView", "🔧 Init LIVE camera view with devId = $devId")

        // 🔥 CRITICAL FIX: Enhanced cleanup to prevent ANR/Crash
        // Force cleanup ANY existing P2P sessions before creating new one
        val existingPlayback = TuyaCameraPlatformViewRegistry.lastPlaybackView
        if (existingPlayback != null && existingPlayback.devId == devId) {
            Log.w("LiveCameraView", "⚠️ Found existing playback view for same device, cleaning up...")

            // Wait for playback cleanup to complete
            val cleanupLatch = java.util.concurrent.CountDownLatch(1)

            GlobalScope.launch(Dispatchers.IO) {
                try {
                    // Force cleanup playback P2P before creating live P2P
                    existingPlayback.mCameraP2P?.let { p2p ->
                        Log.d("LiveCameraView", "🧹 Stopping existing playback P2P")

                        // Stop playback with timeout
                        val stopLatch = java.util.concurrent.CountDownLatch(1)
                        p2p.stopPlayBack(object : OperationDelegateCallBack {
                            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                                Log.d("LiveCameraView", "✅ Playback stopped")
                                stopLatch.countDown()
                            }
                            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                                Log.w("LiveCameraView", "⚠️ Stop playback failed: $errCode")
                                stopLatch.countDown()
                            }
                        })
                        stopLatch.await(2, java.util.concurrent.TimeUnit.SECONDS)

                        // Disconnect with timeout
                        val disconnectLatch = java.util.concurrent.CountDownLatch(1)
                        p2p.disconnect(object : OperationDelegateCallBack {
                            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                                Log.d("LiveCameraView", "✅ P2P disconnected")
                                disconnectLatch.countDown()
                            }
                            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                                Log.w("LiveCameraView", "⚠️ Disconnect failed: $errCode")
                                disconnectLatch.countDown()
                            }
                        })
                        disconnectLatch.await(2, java.util.concurrent.TimeUnit.SECONDS)

                        // Destroy P2P
                        try {
                            p2p.destroyP2P()
                            Log.d("LiveCameraView", "✅ P2P destroyed")
                        } catch (e: Exception) {
                            Log.w("LiveCameraView", "⚠️ destroyP2P exception: ${e.message}")
                        }
                    }

                    // Clear registry
                    TuyaCameraPlatformViewRegistry.unregisterPlayback(devId)
                    Log.d("LiveCameraView", "✅ Cleaned up existing playback view")

                } catch (e: Exception) {
                    Log.e("LiveCameraView", "❌ Cleanup exception: ${e.message}")
                } finally {
                    cleanupLatch.countDown()
                }
            }

            // Wait for cleanup to complete (max 5 seconds)
            try {
                cleanupLatch.await(5, java.util.concurrent.TimeUnit.SECONDS)
                // Add small delay to ensure SDK stabilizes
                Thread.sleep(500)
            } catch (e: Exception) {
                Log.w("LiveCameraView", "⚠️ Cleanup wait interrupted: ${e.message}")
            }
        }

        isLiveSessionActive = true
        resetLiveStartGate()

        // 🔥 Multi-lens: Initialize separately to call setType/setIndex AFTER createVideoView
        if (isMultiLens) {
            Log.d("LiveCameraView", "📸 [MULTI-LENS] Initializing multi-lens camera view")
            initializeMultiLensCamera()
        }
    }

    /**
     * Initialize multi-lens camera with proper setType/setIndex calls
     * Must be called AFTER createVideoView() per Tuya SDK documentation
     */
    private fun initializeMultiLensCamera() {
        Log.d("LiveCameraView", "📸 [MULTI-LENS] Setting up view with type=$lensType, index=$lensIndex")

        // 1. First create the video view
        mVideoView.setViewCallback(object : com.thingclips.smart.camera.middleware.widget.AbsVideoViewCallback() {
            override fun onCreated(view: Any) {
                super.onCreated(view)
                Log.d("LiveCameraView", "📸 [MULTI-LENS] Video view created, now setting type/index")

                // 2. IMPORTANT: setType and setIndex must be called AFTER createVideoView per Tuya docs
                mVideoView.setType(lensType)
                mVideoView.setIndex(lensIndex)
                Log.d("LiveCameraView", "📸 [MULTI-LENS] Set type=$lensType, index=$lensIndex on view")

                // 3. Then call onViewCreated
                onViewCreated(view)
            }
        })
        mVideoView.createVideoView(devId)

        // 4. Connect to camera (shared P2P will be created/reused)
        connectToCamera()
    }


    override fun onViewCreated(view: Any) {
        // Support registering multiple devId if devIdList is provided in creationParams
        if (creationParams?.containsKey("devIdList") == true) {
            val devIdList = creationParams["devIdList"] as? List<*>
            devIdList?.forEach {
                val id = it as? String
                if (!id.isNullOrEmpty()) {
                    TuyaCameraPlatformViewRegistry.registerLive(id, this)
                }
            }
        } else {
            TuyaCameraPlatformViewRegistry.registerLive(devId, this)
        }
        isLiveSessionActive = true
        Log.d("LiveCameraView", "🔁 Re-registered Live after coming back")
    }

    override fun createP2pListener(): AbsP2pCameraListener {
        return object : AbsP2pCameraListener() {
            override fun onSessionStatusChanged(camera: Any?, sessionId: Int, sessionStatus: Int) {
                Log.d("LiveCameraView", "🔄 Session changed: $sessionStatus for devId=$devId")

                when {
                    sessionStatus == 0 -> {
                        // Connected successfully
                        isConnected = true
                        Log.d("LiveCameraView", "✅ P2P session connected")
                    }
                    TuyaCameraConnectionService.isRetryableError(sessionStatus) -> {
                        // 🔥 AUTO-RECONNECT: Handle retryable errors (-3 timeout, -105 auth failed, etc.)
                        isConnected = false
                        Log.w("LiveCameraView", "⚠️ P2P session error $sessionStatus - triggering auto-reconnect")
                        // Notify Flutter that reconnection is starting
                        Handler(Looper.getMainLooper()).post {
                            val sink = LiveStreamEventBus.liveEventSink
                            Log.d("LiveCameraView", "📤 Sending live_reconnecting event, eventSink=${if (sink != null) "ACTIVE" else "NULL"}")
                            sink?.success(
                                mapOf(
                                    "event" to "live_reconnecting",
                                    "devId" to devId,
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
                        Log.e("LiveCameraView", "❌ P2P session error (non-retryable): $sessionStatus")

                        Handler(Looper.getMainLooper()).post {
                            LiveStreamEventBus.liveEventSink?.success(
                                mapOf(
                                    "event" to "live_error",
                                    "devId" to devId,
                                    "code" to sessionStatus,
                                    "message" to TuyaCameraConnectionService.getErrorMessage(sessionStatus)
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
                    Log.d("LiveCameraView", "✅ First frame → flushPending chạy ${pendingCalls.size} lệnh")

                }

                Log.d("LiveCameraView", "🎥 onReceiveFrameYUVData called, hasReportedFirstFrame = $hasReportedFirstFrame - devId = $devId")

                if (!hasReportedFirstFrame) {
                    hasReportedFirstFrame = true
                    isPreviewReady = true
                    flushPending()
                    Log.d("LiveCameraView", "✅ First frame → preview ready, flushed ${pendingCalls.size} calls")

                    if (sentLiveStarted.compareAndSet(false, true)) {
                        Handler(Looper.getMainLooper()).post {
                            LiveStreamEventBus.liveEventSink?.success(
                                mapOf("event" to "live_started", "devId" to devId)
                            )
                            TuyaMultiCameraPlugin.broadcastEvent("live_started",devId)
                        }
                    }
                }
            }
        }
    }

    /**
     * 🔥 AUTO-RECONNECT: Attempt to reconnect after connection loss
     */
    private fun attemptAutoReconnect() {
        val p2p = mCameraP2P ?: return

        // Skip if already reconnecting
        if (TuyaCameraConnectionService.isDeviceReconnecting(devId)) {
            Log.d("LiveCameraView", "⏭️ Already reconnecting, skipping duplicate attempt")
            return
        }

        val connectMode = TuyaCameraConnectionService.getConnectMode(devId)

        @Suppress("UNCHECKED_CAST")
        TuyaCameraConnectionService.scheduleReconnect(
            p2p as IThingSmartCameraP2P<Any>,
            devId,
            connectMode,
            object : TuyaCameraConnectionService.ReconnectionListener {
                override fun onReconnecting(attempt: Int, maxAttempts: Int) {
                    Log.d("LiveCameraView", "🔄 Reconnecting attempt $attempt/$maxAttempts")
                    Handler(Looper.getMainLooper()).post {
                        LiveStreamEventBus.liveEventSink?.success(
                            mapOf(
                                "event" to "live_reconnecting",
                                "devId" to devId,
                                "attempt" to attempt,
                                "maxAttempts" to maxAttempts
                            )
                        )
                    }
                }

                override fun onReconnected() {
                    Log.d("LiveCameraView", "✅ Reconnected successfully, restarting preview")
                    isConnected = true

                    // Restart preview after reconnection
                    Handler(Looper.getMainLooper()).post {
                        mCameraP2P?.generateCameraView(mVideoView.createdView())
                        mCameraP2P?.startPreview(2, object : OperationDelegateCallBack {
                            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                                Log.d("LiveCameraView", "🎥 Preview restarted after reconnect")
                                // 🔥 FIX: Ensure event is sent on main thread
                                Handler(Looper.getMainLooper()).post {
                                    LiveStreamEventBus.liveEventSink?.success(
                                        mapOf("event" to "live_reconnected", "devId" to devId)
                                    )
                                }
                            }

                            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                                Log.e("LiveCameraView", "❌ Failed to restart preview after reconnect: $errCode")
                                // 🔥 FIX: Ensure event is sent on main thread
                                Handler(Looper.getMainLooper()).post {
                                    LiveStreamEventBus.liveEventSink?.success(
                                        mapOf(
                                            "event" to "live_error",
                                            "devId" to devId,
                                            "code" to errCode,
                                            "message" to "Failed to restart preview"
                                        )
                                    )
                                }
                            }
                        })
                    }
                }

                override fun onReconnectFailed(errorCode: Int, errorMessage: String) {
                    Log.e("LiveCameraView", "❌ Reconnection failed: $errorMessage")
                    Handler(Looper.getMainLooper()).post {
                        LiveStreamEventBus.liveEventSink?.success(
                            mapOf(
                                "event" to "live_connection_failed",
                                "devId" to devId,
                                "code" to errorCode,
                                "message" to errorMessage
                            )
                        )
                    }
                }
            }
        )
    }

    override fun connectToCamera() {
        if (isMultiLens) {
            connectMultiLensCamera()
        } else {
            connectSingleLensCamera()
        }
    }

    private fun connectSingleLensCamera() {
        GlobalScope.launch(Dispatchers.IO) {
            // ✅ NEW: Use TuyaCameraConnectionService for 4G camera wake-up
            TuyaCameraConnectionService.prepareForConnection(devId) {
                GlobalScope.launch(Dispatchers.Main) {
                    // ✅ NEW: Use dynamic connect mode (INTERNET for 4G, AUTO for normal)
                    val connectMode = TuyaCameraConnectionService.getConnectMode(devId)
                    val modeName = if (connectMode == TuyaCameraConnectionService.CONNECT_MODE_INTERNET) "INTERNET" else "AUTO"
                    Log.d("LiveCameraView", "🔌 Connecting P2P with mode: $modeName")

                    mCameraP2P?.connect(devId, connectMode, object : OperationDelegateCallBack {
                        override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                            Log.d("LiveCameraView", "✅ P2P connected for LIVE")
                            hasConnected = true
                            isConnected = true
                            resetLiveStartGate()
                            Log.d("LiveCameraView", "📡 startPreview for LIVE mode")
                            isPreviewReady = false
                            hasReportedFirstFrame = false
                            sentLiveStarted.set(false)
                            pendingCalls.clear()

                            mCameraP2P?.generateCameraView(mVideoView.createdView())
                            flushPending()

                            mCameraP2P?.startPreview(2, object : OperationDelegateCallBack {
                                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                                    Log.d("LiveCameraView", "🎥 Live streaming started")
                                }
                                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                                    Log.e("LiveCameraView", "❌ startPreview failed: $errCode")
                                    sentLiveStarted.set(false)
                                    hasReportedFirstFrame = false
                                    isPreviewReady = false
                                    pendingCalls.clear()
                                }
                            })
                        }
                        override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                            Log.e("LiveCameraView", "❌ Failed to connect P2P: $errCode")
                            Handler(Looper.getMainLooper()).post {
                                LiveStreamEventBus.liveEventSink?.success(
                                    mapOf(
                                        "event" to "live_error",
                                        "devId" to devId,
                                        "code" to errCode,
                                        "message" to TuyaCameraConnectionService.getErrorMessage(errCode)
                                    )
                                )
                            }
                        }
                    })
                }
            }
        }
    }

    private fun connectMultiLensCamera() {
        Log.d("LiveCameraView", "📸 [MULTI-LENS] Connecting lens $lensIndex (type=$lensType, viewIndex=$viewIndex)")

        val totalLens = (creationParams?.get("totalLens") as? Number)?.toInt() ?: 2

        GlobalScope.launch(Dispatchers.IO) {
            // ✅ NEW: Use TuyaCameraConnectionService for 4G camera wake-up
            TuyaCameraConnectionService.prepareForConnection(devId) {
                GlobalScope.launch(Dispatchers.Main) {
                    // Get or create shared P2P for this device
                    val sharedP2P = getOrCreateMultiLensP2P(devId)
                    if (sharedP2P == null) {
                        Log.e("LiveCameraView", "❌ [MULTI-LENS] Failed to create P2P")
                        return@launch
                    }

                    // Use shared P2P instead of individual
                    mCameraP2P = sharedP2P

                    // Register listener
                    p2pListener = createP2pListener()
                    mCameraP2P?.registerP2PCameraListener(p2pListener)

                    // NOTE: setType and setIndex are already called in initializeMultiLensCamera()
                    // after createVideoView() per Tuya SDK documentation

                    // Register this view
                    registerMultiLensView(devId, totalLens)

                    // Generate camera view for this lens (type/index already set)
                    mCameraP2P?.generateCameraView(mVideoView.createdView())
                    Log.d("LiveCameraView", "📸 [MULTI-LENS] generateCameraView called for lens $lensIndex")

                    // Check if this is the first view (viewIndex 0) - it handles connection
                    if (viewIndex == 0) {
                        Log.d("LiveCameraView", "📸 [MULTI-LENS] First view (viewIndex=0) - initiating P2P connection")

                        // ✅ NEW: Use dynamic connect mode
                        val connectMode = TuyaCameraConnectionService.getConnectMode(devId)
                        val modeName = if (connectMode == TuyaCameraConnectionService.CONNECT_MODE_INTERNET) "INTERNET" else "AUTO"
                        Log.d("LiveCameraView", "📸 [MULTI-LENS] Connecting with mode: $modeName")

                        mCameraP2P?.connect(devId, connectMode, object : OperationDelegateCallBack {
                            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                                Log.d("LiveCameraView", "✅ [MULTI-LENS] P2P connected")
                                hasConnected = true
                                isConnected = true

                                // Wait a bit for other views to register, then start preview
                                Handler(Looper.getMainLooper()).postDelayed({
                                    startMultiLensPreview()
                                }, 500) // Increased delay for multi-view registration
                            }

                            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                                Log.e("LiveCameraView", "❌ [MULTI-LENS] P2P connect failed: $errCode")

                                // ✅ FIX: Add retry logic for retryable errors like TuyaMultiCameraManager
                                if (TuyaCameraConnectionService.isRetryableError(errCode)) {
                                    multiLensRetryCount++
                                    if (multiLensRetryCount < TuyaCameraConnectionService.MAX_RETRY_ATTEMPTS) {
                                        val delayMs = TuyaCameraConnectionService.getRetryDelayMs(multiLensRetryCount)
                                        Log.w("LiveCameraView", "⚠️ [MULTI-LENS] Retrying connection in ${delayMs}ms (attempt $multiLensRetryCount/${TuyaCameraConnectionService.MAX_RETRY_ATTEMPTS})")
                                        Handler(Looper.getMainLooper()).postDelayed({
                                            connectMultiLensP2P()
                                        }, delayMs)
                                        return
                                    }
                                }

                                // Final failure - send error event
                                Handler(Looper.getMainLooper()).post {
                                    LiveStreamEventBus.liveEventSink?.success(
                                        mapOf(
                                            "event" to "live_error",
                                            "devId" to devId,
                                            "code" to errCode,
                                            "message" to TuyaCameraConnectionService.getErrorMessage(errCode)
                                        )
                                    )
                                }
                            }
                        })
                    } else {
                        Log.d("LiveCameraView", "📸 [MULTI-LENS] Secondary view (viewIndex=$viewIndex) - P2P already connected by primary")
                        hasConnected = true
                        isConnected = true
                    }
                }
            }
        }
    }

    /**
     * ✅ FIX: Helper method to connect/reconnect multi-lens P2P (for retry support)
     */
    private fun connectMultiLensP2P() {
        Log.d("LiveCameraView", "📸 [MULTI-LENS] connectMultiLensP2P() - attempt ${multiLensRetryCount + 1}")

        val connectMode = TuyaCameraConnectionService.getConnectMode(devId)
        val modeName = if (connectMode == TuyaCameraConnectionService.CONNECT_MODE_INTERNET) "INTERNET" else "AUTO"
        Log.d("LiveCameraView", "📸 [MULTI-LENS] Connecting with mode: $modeName")

        mCameraP2P?.connect(devId, connectMode, object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d("LiveCameraView", "✅ [MULTI-LENS] P2P connected on retry")
                hasConnected = true
                isConnected = true
                multiLensRetryCount = 0 // Reset on success

                Handler(Looper.getMainLooper()).postDelayed({
                    startMultiLensPreview()
                }, 500)
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e("LiveCameraView", "❌ [MULTI-LENS] P2P reconnect failed: $errCode")

                if (TuyaCameraConnectionService.isRetryableError(errCode)) {
                    multiLensRetryCount++
                    if (multiLensRetryCount < TuyaCameraConnectionService.MAX_RETRY_ATTEMPTS) {
                        val delayMs = TuyaCameraConnectionService.getRetryDelayMs(multiLensRetryCount)
                        Log.w("LiveCameraView", "⚠️ [MULTI-LENS] Retrying in ${delayMs}ms (attempt $multiLensRetryCount/${TuyaCameraConnectionService.MAX_RETRY_ATTEMPTS})")
                        Handler(Looper.getMainLooper()).postDelayed({
                            connectMultiLensP2P()
                        }, delayMs)
                        return
                    }
                }

                // Final failure
                Handler(Looper.getMainLooper()).post {
                    LiveStreamEventBus.liveEventSink?.success(
                        mapOf(
                            "event" to "live_error",
                            "devId" to devId,
                            "code" to errCode,
                            "message" to TuyaCameraConnectionService.getErrorMessage(errCode)
                        )
                    )
                }
            }
        })
    }

    private fun startMultiLensPreview() {
        if (isPreviewStarted(devId)) {
            Log.d("LiveCameraView", "📸 [MULTI-LENS] Preview already started for $devId")
            return
        }

        if (!isAllViewsReady(devId)) {
            Log.d("LiveCameraView", "📸 [MULTI-LENS] Waiting for all views... retrying in 200ms")
            Handler(Looper.getMainLooper()).postDelayed({
                startMultiLensPreview()
            }, 200)
            return
        }

        Log.d("LiveCameraView", "📸 [MULTI-LENS] All views ready - starting preview")
        setPreviewStarted(devId, true)

        resetLiveStartGate()

        mCameraP2P?.startPreview(2, object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d("LiveCameraView", "🎥 [MULTI-LENS] Live streaming started")

                // Send live_started event
                Handler(Looper.getMainLooper()).post {
                    LiveStreamEventBus.liveEventSink?.success(
                        mapOf("event" to "live_started", "devId" to devId)
                    )
                    TuyaMultiCameraPlugin.broadcastEvent("live_started",devId)
                }
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e("LiveCameraView", "❌ [MULTI-LENS] startPreview failed: $errCode")
                setPreviewStarted(devId, false)
            }
        })
    }

    private fun resetLiveStartGate() {
        sentLiveStarted.set(false)
        hasReportedFirstFrame = false
        isPreviewReady = false
        pendingCalls.clear()
    }

    // Live-specific methods
    fun startTalk(result: MethodChannel.Result) {
        Log.d("LiveCameraView", "Gọi Talk")

        val activity = context as? Activity

        if (ContextCompat.checkSelfPermission(context, Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            if (activity != null) {
                ActivityCompat.requestPermissions(activity, arrayOf(Manifest.permission.RECORD_AUDIO), 1010)
            }
            result.error("PERMISSION_DENIED", "RECORD_AUDIO permission not granted", null)
            return
        }

        ensureConnectedThen("startTalk", result) {
            mCameraP2P?.startAudioTalk(object : OperationDelegateCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                    Log.d("LiveCameraView", "🎙️ Talk started")
                    result.success("success")
                }

                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                    Log.e("LiveCameraView", "❌ Talk failed: $errCode")
                    result.error("START_TALK_FAILED", "Error: $errCode", null)
                }
            })
        }
    }


    fun setDpValue(dpNumber: String, enabled: Boolean, result: MethodChannel.Result) {
        val dpHelper = ThingIPCSdk.createIPCDpHelper(devId)
        val dpCode = dpHelper.getDPCodeById(dpNumber)
        val supported = dpHelper.querySupportByDPCode(dpCode)
        if (!supported) {
            result.error("UNSUPPORTED_DP", "DP $dpCode is not supported", null)
            return
        }

        dpHelper.publishDps(dpCode, enabled, object : IResultCallback {
            override fun onSuccess() {
                Log.d("TuyaPrivateMode", "✅ DP $dpCode sent: $enabled with dpNumber: $dpNumber")
                // ✅ Gửi sự kiện về Flutter ngay để UI update nhanh
                EventChannelHandler.send("private_mode_changed", mapOf(
                    "devId" to devId,
                    "dpCode" to dpCode,
                    "isPrivate" to enabled
                ))

                result.success(true)
            }

            override fun onError(code: String?, error: String?) {
                Log.e("TuyaPrivateMode", "❌ Failed to send DP $dpCode: $code - $error")
                result.success(false)
            }
        })
    }


    fun setDpJsonValue(dps: Map<String, Any>, result: MethodChannel.Result) {
        try {
            val converted = JSONObject()
            for ((key, value) in dps) {
                if (value is Map<*, *>) {
                    // Chuyển value là Map thành JSON string
                    val jsonStr = JSONObject(value as Map<String, Any>).toString()
                    converted[key] = jsonStr // 👈 JSON string
                } else {
                    converted[key] = value
                }
            }

            Log.d("DP_SEND", "🔥 Sending DPS = $converted")

            val device = ThingHomeSdk.newDeviceInstance(devId)
            device.publishDps(converted.toString(), object : IResultCallback {
                override fun onSuccess() {
                    Log.d("DP_SEND", "✅ DP sent")
                    result.success(true)
                }

                override fun onError(code: String?, error: String?) {
                    Log.e("DP_SEND", "❌ Failed to publish DPS: $code - $error")
                    result.error("PUBLISH_ERROR", "Failed to publish DPS: $error", null)
                }
            })
        } catch (e: Exception) {
            Log.e("DP_SEND", "❌ Exception: ${e.message}")
            result.error("PUBLISH_EXCEPTION", "Exception: ${e.message}", null)
        }
    }


    fun takeSnapshotForMotionArea(result: MethodChannel.Result) {
        val context = mVideoView.context
        val dir = File(context.cacheDir, "motion_area")
        if (!dir.exists()) dir.mkdirs()
        val file = File(dir, "snap_${devId}_${System.currentTimeMillis()}.jpg")
        val path = file.absolutePath

        val cam = mCameraP2P
        if (cam == null) {
            result.error("NULL_P2P", "Camera P2P is null", null)
            return
        }
        cam.snapshot(path, context, object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d("TuyaMotionArea", "✅ Snapshot saved: $data")
                result.success(data) // absolute path
            }
            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e("TuyaMotionArea", "❌ Snapshot failed: $errCode")
                result.error("SNAP_FAIL", "code=$errCode", null)
            }
        })
    }
    fun stopTalk(result: MethodChannel.Result) {
        ensureConnectedThen("stopTalk", result) {
            mCameraP2P?.stopAudioTalk(object : OperationDelegateCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                    Log.d("LiveCameraView", "🔇 Stop talk success")
                    result.success("success")
                }

                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                    Log.e("LiveCameraView", "❌ Stop talk failed: $errCode")
                    result.error("STOP_TALK_FAILED", "Error code: $errCode", null)
                }
            })
        }
    }


    // ⚡ Lấy messages theo deviceId (msgSrcId)
    fun getMessagesByDeviceId(offset: Int, limit: Int, result: MethodChannel.Result) {
        ThingHomeSdk.getMessageInstance().getMessageListByMsgSrcId(
            offset,
            limit,
            MessageType.MSG_REPORT, // 👈 chỉ hỗ trợ alert/report
            devId,
            object : IThingDataCallback<MessageListBean> {
                override fun onSuccess(listBean: MessageListBean?) {
                    val datas = listBean?.datas ?: emptyList()

                    val messageList = datas.map { item ->
                        mapOf(
                            "id" to item.id,
                            "msgId" to item.id,
                            "msgType" to item.msgType,
                            "msgTypeContent" to item.msgTypeContent,
                            "msgCode" to item.msgCode,
                            "msgContent" to item.msgContent,
                            "msgSrcId" to item.msgSrcId,
                            "actionURL" to item.actionURL,
                            "time" to item.time,
                            "dateTime" to item.dateTime,
                            "icon" to item.icon,
                            "attachPics" to item.attachPics,
                            "attachVideos" to ArrayList(item.attachVideos ?: emptyList()),
                            "attachAudios" to ArrayList(item.attachAudios ?: emptyList()),
                            "hasNotRead" to item.isHasNotRead,
                            "alarmType" to item.alarmType,
                            "isExpirePics" to item.isExpirePics,
                            "isExpireVideos" to item.isExpireVideos,
                            "encryptKey" to item.encryptKey,
                            "homeId" to item.homeId,
                            "homeName" to item.homeName,
                            "extendParams" to item.extendParams,
                            "imageRotate" to item.imageRotate
                        )
                    }

                    Log.d("TuyaMsgByDev", "✅ devId=$devId got ${messageList.size} messages")
                    result.success(messageList)
                }

                override fun onError(errorCode: String?, errorMessage: String?) {
                    Log.e("TuyaMsgByDev", "❌ getMessagesByDeviceId error: $errorCode $errorMessage")
                    result.error("GET_MESSAGES_FAILED", errorMessage ?: "Unknown error", null)
                }
            }
        )
    }

    fun getAlertClassifications(result: MethodChannel.Result) {
        cameraMessage?.queryAlarmDetectionClassify(
            devId,
            object : IThingResultCallback<List<CameraMessageClassifyBean>> {
                override fun onSuccess(list: List<CameraMessageClassifyBean>) {
                    Log.d("Tuya_Alert", "✅ Nhận được ${list.size} loại cảnh báo")
                    list.take(5).forEachIndexed { i, item ->
                        val codes = item.msgCode?.joinToString(", ") ?: "null"
                        Log.d("Tuya_Alert", "🔹[$i] ${item.describe}: ${codes}")
                    }
                    val mapped = list.map {
                        mapOf(
                            "describe" to it.describe,
                            "msgCodes" to it.msgCode?.toList()
                        )
                    }
                    result.success(mapped)
                }

                override fun onError(code: String, msg: String) {
                    result.error("ALERT_CLASSIFY_FAILED", msg, null)
                }
            }
        ) ?: result.error("NULL_MESSAGE", "Message manager is null", null)
    }

    fun takeScreenshot(result: MethodChannel.Result, isFavourite: Boolean) {
        val activity = context as? Activity

        // Check permissions for Android < Q
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            if (ContextCompat.checkSelfPermission(context, Manifest.permission.WRITE_EXTERNAL_STORAGE)
                != PackageManager.PERMISSION_GRANTED
            ) {
                activity?.let {
                    ActivityCompat.requestPermissions(
                        it,
                        arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE),
                        1020
                    )
                }
                result.error("PERMISSION_DENIED", "WRITE_EXTERNAL_STORAGE not granted", null)
                return
            }
        }

        try {
            val file = if (isFavourite) {
                val dir = File(context.cacheDir, "thumbs")
                if (!dir.exists()) dir.mkdirs()
                File(dir, "thumbnail_${devId}.jpg")
            } else {
                val appDir = context.getExternalFilesDir(Environment.DIRECTORY_PICTURES)
                if (!appDir!!.exists()) appDir.mkdirs()
                File(appDir, "screenshot_${System.currentTimeMillis()}.jpg")
            }

            val path = file.absolutePath

            mCameraP2P?.snapshot(path, context, object : OperationDelegateCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                    if (data.isNullOrEmpty()) {
                        result.error("INVALID_PATH", "Snapshot returned null/empty path", null)
                        return
                    }

                    Log.d("LiveCameraView", "📸 Snapshot saved: $data")

                    if (isFavourite) {
                        context.getSharedPreferences("tuya_thumbnails", Context.MODE_PRIVATE)
                            .edit().putString(devId, data).apply()
                        result.success(data)
                        return
                    }

                    // Save to gallery if not favorite
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        try {
                            val inputFile = File(data)
                            val contentValues = android.content.ContentValues().apply {
                                put(android.provider.MediaStore.MediaColumns.DISPLAY_NAME, inputFile.name)
                                put(android.provider.MediaStore.MediaColumns.MIME_TYPE, "image/jpeg")
                                put(android.provider.MediaStore.MediaColumns.RELATIVE_PATH, "Pictures/CameraApp")
                            }
                            val resolver = context.contentResolver
                            val uri = resolver.insert(android.provider.MediaStore.Images.Media.EXTERNAL_CONTENT_URI, contentValues)
                            uri?.let {
                                resolver.openOutputStream(it)?.use { output ->
                                    inputFile.inputStream().use { input -> input.copyTo(output) }
                                }
                            }
                            Log.d("LiveCameraView", "✅ Saved to MediaStore album")
                        } catch (e: Exception) {
                            Log.e("LiveCameraView", "❌ Failed to copy to MediaStore", e)
                        }
                    } else {
                        MediaScannerConnection.scanFile(context, arrayOf(data), null, null)
                        Log.d("LiveCameraView", "✅ Scanned by MediaScanner")
                    }

                    result.success(data)
                }

                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                    Log.e("LiveCameraView", "❌ Snapshot failed: $errCode")
                    result.error("SCREENSHOT_FAILED", "Error code: $errCode", null)
                }
            }) ?: result.error("NULL_P2P", "mCameraP2P is null", null)

        } catch (e: Exception) {
            Log.e("LiveCameraView", "❌ Exception when taking screenshot", e)
            result.error("SCREENSHOT_EXCEPTION", e.message, null)
        }
    }

    fun startRecording(result: MethodChannel.Result) {
        Log.d("LiveCameraView", "Gọi record cho $devId")
        val activity = context as? Activity

        if (isRecordingNow) { result.success("already"); return }
        if (justDid(1200)) { result.error("TOO_FAST","Wait a bit",null); return }

        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            if (ContextCompat.checkSelfPermission(context, Manifest.permission.WRITE_EXTERNAL_STORAGE)
                != PackageManager.PERMISSION_GRANTED) {
                activity?.let {
                    ActivityCompat.requestPermissions(it, arrayOf(Manifest.permission.WRITE_EXTERNAL_STORAGE), 1030)
                }
                result.error("PERMISSION_DENIED", "WRITE_EXTERNAL_STORAGE not granted", null)
                return
            }
        }

        enqueueOrRun {
            try {
                val videoDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_MOVIES)
                val appDir = File(videoDir, "ADALibrary").apply { if (!exists()) mkdirs() }

                mCameraP2P?.startRecordLocalMp4(appDir.absolutePath, context, object : OperationDelegateCallBack {
                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                        isRecordingNow = true
                        lastRecordActionAt = System.currentTimeMillis()
                        Log.d("LiveCameraView", "🎬 Start recording to $appDir")
                        result.success("started")
                    }
                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                        isRecordingNow = false
                        Log.e("LiveCameraView", "❌ Start recording failed: $errCode")
                        result.error("RECORD_START_FAILED", "Error code: $errCode", null)
                    }
                }) ?: result.error("NULL_P2P", "mCameraP2P is null", null)

            } catch (e: Exception) {
                isRecordingNow = false
                Log.e("LiveCameraView", "❌ Exception when starting recording", e)
                result.error("RECORD_START_EXCEPTION", e.message, null)
            }
        }
    }

    fun stopRecording(result: MethodChannel.Result) {
        if (!isRecordingNow) { result.success(null); return }
        if (justDid(1200)) { result.error("TOO_FAST","Wait a bit",null); return }

        enqueueOrRun {
            try {
                mCameraP2P?.stopRecordLocalMp4(object : OperationDelegateCallBack {
                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                        isRecordingNow = false
                        lastRecordActionAt = System.currentTimeMillis()
                        Log.d("LiveCameraView", "🛑 Recording stopped. File: $data")
                        if (!data.isNullOrEmpty()) {
                            MediaScannerConnection.scanFile(context, arrayOf(data), null, null)
                        }
                        result.success(data)
                    }
                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                        if (errCode == -30011 || errCode == -30012) {
                            Log.w("LiveCameraView", "⚠️ Stop returned $errCode, force sync to stopped")
                            isRecordingNow = false
                            lastRecordActionAt = System.currentTimeMillis()
                            result.success(null)
                        } else {
                            Log.e("LiveCameraView", "❌ Stop recording failed: $errCode")
                            result.error("RECORD_STOP_FAILED", "Error code: $errCode", null)
                        }
                    }
                }) ?: result.error("NULL_P2P", "mCameraP2P is null", null)
            } catch (e: Exception) {
                Log.e("LiveCameraView", "❌ Exception when stopping recording", e)
                result.error("RECORD_STOP_EXCEPTION", e.message, null)
            }
        }
    }

    override fun dispose() {
        Log.d("LiveCameraView", "🧹 dispose LIVE camera view - START (isMultiLens=$isMultiLens, viewIndex=$viewIndex, hasConnected=$hasConnected)")

        try {
            // 🔥 FIX: Skip heavy cleanup if this view never actually connected successfully
            // This happens when Flutter creates single-lens view then immediately disposes it
            // when segmentationModel loads and reveals this is a multi-lens camera
            // Using hasConnected (not hasStartedConnection) because hasConnected is only true
            // after P2P.connect() succeeds - more accurate indicator of actual connection
            if (!hasConnected) {
                Log.d("LiveCameraView", "⚡ Early dispose - P2P never connected, skipping cleanup")
                // Just reset local flags, don't touch static flags or send events
                sentLiveStarted.set(false)
                hasReportedFirstFrame = false
                isPreviewReady = false
                pendingCalls.clear()
                return
            }

            // 🔥 FIX: For single-lens views, check if being replaced by multi-lens
            // The multi-lens views might be registered shortly after this dispose
            if (!isMultiLens) {
                Log.d("LiveCameraView", "🔍 Single-lens dispose - checking for multi-lens transition")

                // Reset local flags immediately
                sentLiveStarted.set(false)
                hasReportedFirstFrame = false
                isPreviewReady = false
                pendingCalls.clear()

                // Cleanup P2P resources
                super.dispose()

                // ✅ FIX: Remove from connection pool to prevent stream leak
                TuyaMultiCameraManager.removeCamera(devId)
                Log.d("LiveCameraView", "🗑️ Removed $devId from connection pool")

                // Delay the session reset and event to allow multi-lens to register
                Handler(Looper.getMainLooper()).postDelayed({
                    // Check if multi-lens session started during the delay
                    if (hasMultiLensSession(devId)) {
                        Log.d("LiveCameraView", "🔄 Multi-lens session detected for $devId - skipping live_stopped")
                        // Multi-lens has taken over, don't reset session or send stopped event
                    } else {
                        // No multi-lens, this is a legitimate single-lens close
                        Log.d("LiveCameraView", "✅ No multi-lens session - resetting session for $devId")
                        isLiveSessionActive = false
                        LiveStreamEventBus.liveEventSink?.success(
                            mapOf("event" to "live_stopped", "devId" to devId)
                        )
                        Log.d("LiveCameraView", "📤 Sent live_stopped event")
                    }
                }, 300) // 300ms delay to allow multi-lens views to register

                return
            }

            // ✅ Multi-lens dispose - handle normally
            sentLiveStarted.set(false)
            hasReportedFirstFrame = false
            isPreviewReady = false
            pendingCalls.clear()
            Log.d("LiveCameraView", "✅ Live flags reset")

            // 🔥 Multi-lens cleanup - only cleanup shared P2P when all views are disposed
            if (isMultiLens) {
                Log.d("LiveCameraView", "📸 [MULTI-LENS] Dispose view $viewIndex for $devId")
                // For multi-lens, we need to track view count and only cleanup when last view disposes
                // For now, cleanup on first view (viewIndex == 0) dispose
                if (viewIndex == 0) {
                    cleanupMultiLens(devId)
                    // ✅ FIX: Remove from connection pool to prevent stream leak
                    TuyaMultiCameraManager.removeCamera(devId)
                    Log.d("LiveCameraView", "🗑️ [MULTI-LENS] Removed $devId from connection pool")
                }
                // Don't call super.dispose() for multi-lens as it will try to cleanup P2P again
                // Send live_stopped event
                Handler(Looper.getMainLooper()).post {
                    LiveStreamEventBus.liveEventSink?.success(
                        mapOf("event" to "live_stopped", "devId" to devId)
                    )
                    Log.d("LiveCameraView", "📤 [MULTI-LENS] Sent live_stopped event")
                }
                return
            }

            // ✅ Use CountDownLatch to wait for recording stop if active
            if (isRecordingNow) {
                Log.d("LiveCameraView", "🎬 Stopping recording before dispose")
                val recordLatch = java.util.concurrent.CountDownLatch(1)

                try {
                    mCameraP2P?.stopRecordLocalMp4(object : OperationDelegateCallBack {
                        override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                            isRecordingNow = false
                            lastRecordActionAt = System.currentTimeMillis()
                            if (!data.isNullOrEmpty()) {
                                MediaScannerConnection.scanFile(context, arrayOf(data), null, null)
                            }
                            Log.d("LiveCameraView", "✅ Recording stopped successfully")
                            recordLatch.countDown()
                        }
                        override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                            Log.w("LiveCameraView", "⚠️ Stop record failed: $errCode (continuing anyway)")
                            isRecordingNow = false
                            recordLatch.countDown()
                        }
                    })
                } catch (e: Exception) {
                    Log.w("LiveCameraView", "⚠️ Stop record exception: ${e.message}")
                    isRecordingNow = false
                    recordLatch.countDown()
                }

                // Wait up to 1 second for recording to stop
                try {
                    val stopped = recordLatch.await(1000, java.util.concurrent.TimeUnit.MILLISECONDS)
                    if (!stopped) {
                        Log.w("LiveCameraView", "⚠️ Recording stop timeout (forcing continue)")
                    }
                } catch (e: InterruptedException) {
                    Log.w("LiveCameraView", "⚠️ Interrupted while waiting for recording stop")
                }
            }

            // ✅ Take thumbnail before disconnect (best effort, no wait)
            if (!isRecordingNow) {
                try {
                    val dir = File(context.cacheDir, "thumbs").apply { if (!exists()) mkdirs() }
                    val file = File(dir, "thumbnail_${devId}.jpg")
                    val path = file.absolutePath

                    mCameraP2P?.snapshot(path, context, object : OperationDelegateCallBack {
                        override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                            if (!data.isNullOrEmpty()) {
                                context.getSharedPreferences("tuya_thumbnails", Context.MODE_PRIVATE)
                                    .edit().putString(devId, data).apply()
                                Log.d("LiveCameraView", "✅ Thumbnail saved: $data")
                            }
                        }
                        override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                            Log.w("LiveCameraView", "⚠️ Snapshot failed: $errCode")
                        }
                    })
                } catch (e: Exception) {
                    Log.w("LiveCameraView", "⚠️ Snapshot exception: ${e.message}")
                }
            }

            super.dispose()

            // ✅ Send live_stopped event to Flutter
            Handler(Looper.getMainLooper()).post {
                LiveStreamEventBus.liveEventSink?.success(
                    mapOf("event" to "live_stopped", "devId" to devId)
                )
                Log.d("LiveCameraView", "📤 Sent live_stopped event")
            }

            Log.d("LiveCameraView", "✅ dispose LIVE camera view - COMPLETED")

        } catch (t: Throwable) {
            Log.e("LiveCameraView", "❌ dispose fatal error: ${t.message}", t)
            // Ensure session flag is reset even on error
            isLiveSessionActive = false
        }
    }

    private suspend fun wakeIfLowPower(devId: String, maxWaitMs: Long = 15_000): Boolean {
        val cam = ThingIPCSdk.getCameraInstance() ?: return false
        if (!cam.isLowPowerDevice(devId)) return true

        ThingIPCSdk.getDoorbell()?.wirelessWake(devId)

        val dpHelper = ThingIPCSdk.createIPCDpHelper(devId)
        val dpCode = dpHelper.getDPCodeById("149")
        val start = System.currentTimeMillis()

        while (System.currentTimeMillis() - start < maxWaitMs) {
            try {
                val bean = ThingHomeSdk.getDataInstance().getDeviceBean(devId)
                val raw = bean?.dps?.get(dpCode)
                val awake = when (raw) {
                    is Boolean -> raw
                    is String -> raw.equals("true", ignoreCase = true)
                    else -> false
                }
                if (awake) return true
            } catch (_: Exception) { /* ignore */ }

            kotlinx.coroutines.delay(500)
        }
        return false
    }
    fun initPtz() {
        Log.d("PTZ", "kq PTZ deviceID::::$devId")
        ptzManager = ThingIPCSdk.getPTZInstance(devId)
    }
}
