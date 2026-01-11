package com.camera_app.multi_camera

import android.content.Context
import android.graphics.Bitmap
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.View
import android.view.ViewTreeObserver

import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.android.camera.sdk.api.IThingIPCPTZ
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.AbsP2pCameraListener
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.OperationDelegateCallBack
import com.thingclips.smart.camera.ipccamerasdk.p2p.ICameraP2P
import com.thingclips.smart.camera.middleware.p2p.IThingSmartCameraP2P
import com.thingclips.smart.camera.middleware.widget.ThingCameraView
import com.thingclips.smart.home.sdk.ThingHomeSdk
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.nio.ByteBuffer
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger
import com.camera_app.utils.WirelessAwakeUtils

/**
 * Singleton manager for multi-camera P2P instances
 * Pattern follows iOS TuyaMultiCameraManager
 *
 * ✅ OPTIMIZED: Port từ iOS với đầy đủ logging cho Live Streaming
 * - Hardware decoder support
 * - Staggered connection để tránh decoder overload
 * - Thumbnail capture khi pause
 * - Video view frame update
 */
object TuyaMultiCameraManager {
    private const val TAG = "TuyaMultiCameraManager"

    // ✅ Connection pool limit (matching iOS TuyaMultiCameraManager)
    private const val MAX_CONCURRENT_CONNECTIONS = 4

    private val cameras = ConcurrentHashMap<String, MultiCameraInstance>()
    private val cameraOrder = mutableListOf<String>()
    private val orderCounter = AtomicInteger(0)
    private val mainHandler = Handler(Looper.getMainLooper())

    /**
     * ✅ Check if can add more connections (matching iOS canConnect)
     * @return true if under connection limit
     */
    fun canConnect(): Boolean {
        val connectedCount = cameras.values.count { it.isConnected || it.isConnecting }
        val can = connectedCount < MAX_CONCURRENT_CONNECTIONS
        Log.d(TAG, "📡 [LIVE_STREAMING] canConnect: $connectedCount/$MAX_CONCURRENT_CONNECTIONS = $can")
        return can
    }

    /**
     * ✅ Get active preview count for quality optimization (matching iOS)
     */
    fun getActivePreviewCount(): Int {
        return cameras.values.count { it.isPreviewing }
    }

    /**
     * ✅ Get optimal quality based on active cameras (matching iOS getOptimalQuality)
     * Returns SD (2) for multi-camera, HD (4) for single camera
     */
    fun getOptimalQuality(): Int {
        val activeCount = getActivePreviewCount()
        return when {
            activeCount <= 1 -> 4 // HD for single camera
            else -> 2 // SD for multi-camera to save bandwidth
        }
    }

    /**
     * Get or create camera instance
     * @param deviceId Device ID
     * @param context Android context
     * @return MultiCameraInstance
     */
    fun getOrCreateCamera(deviceId: String, context: Context): MultiCameraInstance {
        Log.d(TAG, "📹 [LIVE_STREAMING] getOrCreateCamera called for $deviceId")

        return cameras.getOrPut(deviceId) {
            val orderIndex = orderCounter.getAndIncrement()
            synchronized(cameraOrder) {
                cameraOrder.add(deviceId)
            }
            Log.i(TAG, "🎥 [LIVE_STREAMING] Creating NEW camera instance for $deviceId (order: $orderIndex, total: ${cameras.size + 1})")
            MultiCameraInstance(deviceId, orderIndex, context)
        }.also {
            Log.d(TAG, "📹 [LIVE_STREAMING] Returning camera instance for $deviceId, isConnected=${it.isConnected}, isPreviewing=${it.isPreviewing}")
        }
    }

    /**
     * Get existing camera instance
     */
    fun getCamera(deviceId: String): MultiCameraInstance? {
        val instance = cameras[deviceId]
        Log.d(TAG, "📹 [LIVE_STREAMING] getCamera($deviceId) = ${if (instance != null) "found" else "not found"}")
        return instance
    }

    /**
     * Remove and disconnect camera
     */
    fun removeCamera(deviceId: String) {
        Log.i(TAG, "🗑️ [LIVE_STREAMING] Removing camera $deviceId")
        cameras.remove(deviceId)?.let { instance ->
            instance.disconnect()
            Log.i(TAG, "🗑️ [LIVE_STREAMING] Camera $deviceId removed and disconnected")
        }
        synchronized(cameraOrder) {
            cameraOrder.remove(deviceId)
        }
    }

    /**
     * Disconnect all cameras
     */
    fun disconnectAll() {
        val count = cameras.size
        Log.i(TAG, "🧹 [LIVE_STREAMING] Disconnecting ALL cameras (count: $count)")
        cameras.values.forEach {
            Log.d(TAG, "🧹 [LIVE_STREAMING] Disconnecting ${it.deviceId}")
            it.disconnect()
        }
        cameras.clear()
        synchronized(cameraOrder) {
            cameraOrder.clear()
        }
        orderCounter.set(0)
        Log.i(TAG, "🧹 [LIVE_STREAMING] All $count cameras disconnected")
    }

    fun getCameraCount(): Int = cameras.size

    /**
     * Get all camera IDs for debugging
     */
    fun getAllCameraIds(): List<String> = cameras.keys.toList()
}

/**
 * Represents a single camera P2P instance
 *
 * ✅ OPTIMIZED: Port từ iOS với đầy đủ logging cho Live Streaming
 * - Hardware decoder support (tương tự iOS enableHardwareDecode)
 * - Staggered connection để tránh decoder overload
 * - Thumbnail capture khi pause preview
 * - Video view frame update observer
 * - Chi tiết logging cho mỗi bước của Live Streaming flow
 */
class MultiCameraInstance(
    val deviceId: String,
    val orderIndex: Int,
    private val context: Context
) {
    companion object {
        private const val TAG = "MultiCameraInstance"
        private const val QUALITY_STANDARD = 2 // SD quality for multi-view
        private const val QUALITY_HD = 4 // HD quality
        private const val CONNECT_DELAY_BASE_MS = 500L
        private const val CONNECT_DELAY_INCREMENT_MS = 500L
        private const val CONNECT_MODE_AUTO = 0
        private const val CONNECT_MODE_INTERNET = 1
        private const val CONNECT_MODE_LAN = 2

        // Session status codes
        private const val SESSION_CONNECTED = 0
        private const val SESSION_TIMEOUT = -3
        private const val SESSION_CLOSED_BY_DEVICE = -12
        private const val SESSION_CLOSED_TIMEOUT = -13
        private const val SESSION_AUTH_FAILED = -105
    }

    var cameraP2P: IThingSmartCameraP2P<Any>? = null
        private set
    var videoView: ThingCameraView? = null
        private set
    var ptzManager: IThingIPCPTZ? = null
        private set

    var isConnected = false
        private set
    var isPreviewing = false
        private set
    var isConnecting = false  // ✅ Added for connection pool management (matching iOS)
        private set

    private val mainHandler = Handler(Looper.getMainLooper())
    private var p2pListener: AbsP2pCameraListener? = null
    private var layoutObserver: ViewTreeObserver.OnGlobalLayoutListener? = null
    private val isInitializing = AtomicBoolean(false)

    // Multi-lens support: store multiple video views with their indices
    private val multiLensViews = mutableMapOf<Int, ThingCameraView>()
    private var expectedLensCount = 0
    private var isMultiLensMode = false

    // First frame tracking for Flutter UI update
    private var hasReportedFirstFrame = false

    // ✅ Timestamp tracking for performance monitoring
    private var connectStartTime: Long = 0
    private var previewStartTime: Long = 0

    init {
        Log.i(TAG, "🎬 [LIVE_STREAMING] ========== INIT MultiCameraInstance ==========")
        Log.i(TAG, "🎬 [LIVE_STREAMING] deviceId: $deviceId, orderIndex: $orderIndex")
        initializeCamera()
        initPtz()
    }

    fun initPtz() {
        if (ptzManager == null) {
            ptzManager = ThingIPCSdk.getPTZInstance(deviceId)
            Log.d(TAG, "🎮 [LIVE_STREAMING] [$deviceId] PTZ manager initialized: ${ptzManager != null}")
        }
    }

    private fun initializeCamera() {
        if (!isInitializing.compareAndSet(false, true)) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Already initializing, skip")
            return
        }

        Log.i(TAG, "🚀 [LIVE_STREAMING] [$deviceId] Step 1: Initialize Camera P2P")

        // Step 1: Get device info
        val device = ThingHomeSdk.getDataInstance().getDeviceBean(deviceId)
        if (device == null) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Device not found in ThingHomeSdk")
            isInitializing.set(false)
            return
        }
        Log.d(TAG, "✅ [LIVE_STREAMING] [$deviceId] Device found: ${device.name}")

        // Step 2: Get camera SDK instance
        val cameraInstance = ThingIPCSdk.getCameraInstance()
        if (cameraInstance == null) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] ThingIPCSdk.getCameraInstance() is null")
            isInitializing.set(false)
            return
        }
        Log.d(TAG, "✅ [LIVE_STREAMING] [$deviceId] ThingIPCSdk instance obtained")

        // Step 3: Create P2P object
        cameraP2P = cameraInstance.createCameraP2P(deviceId)
        if (cameraP2P == null) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Failed to create P2P object")
            isInitializing.set(false)
            return
        }
        Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] P2P object created successfully (order: $orderIndex)")

        // ✅ Step 4: Try enable hardware decoder (port từ iOS)
        tryEnableHardwareDecoder()

        // ✅ Step 4.1: Try enable low latency mode (port từ iOS)
        tryEnableLowLatencyMode()

        // ✅ Step 4.2: Try set buffer size for smoother playback (port từ iOS)
        trySetBufferSize(2)

        // Step 5: Register P2P listener
        p2pListener = createP2PListener()
        cameraP2P?.registerP2PCameraListener(p2pListener)
        Log.d(TAG, "✅ [LIVE_STREAMING] [$deviceId] P2P listener registered")

        // Step 6: Stagger connection để tránh decoder overload
        // Camera 0: 500ms, Camera 1: 1000ms, Camera 2: 1500ms, etc.
        val connectDelay = CONNECT_DELAY_BASE_MS + (orderIndex * CONNECT_DELAY_INCREMENT_MS)
        Log.i(TAG, "⏰ [LIVE_STREAMING] [$deviceId] Scheduling P2P connection in ${connectDelay}ms (order: $orderIndex)")

        mainHandler.postDelayed({
            // ✅ NEW: Check wireless awake for 4G cameras BEFORE connect
            TuyaCameraConnectionService.prepareForConnection(deviceId) {
                connectCamera()
            }
        }, connectDelay)
    }

    /**
     * ✅ Try enable hardware decoder (port từ iOS enableHardwareDecode)
     * Giúp giảm CPU usage cho multi-camera
     */
    private fun tryEnableHardwareDecoder() {
        try {
            val p2p = cameraP2P ?: return
            // Check if hardware decode method exists via reflection
            val clazz = p2p.javaClass
            val methods = clazz.methods.filter { it.name.contains("Hardware", ignoreCase = true) || it.name.contains("Decode", ignoreCase = true) }
            if (methods.isNotEmpty()) {
                Log.d(TAG, "🔧 [LIVE_STREAMING] [$deviceId] Found hardware decode methods: ${methods.map { it.name }}")
                // Try to invoke hardware decode methods
                methods.forEach { method ->
                    if (method.parameterTypes.size == 1 &&
                        (method.parameterTypes[0] == Boolean::class.java ||
                         method.parameterTypes[0] == java.lang.Boolean::class.java)) {
                        try {
                            method.invoke(p2p, true)
                            Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] Enabled ${method.name}")
                        } catch (e: Exception) {
                            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Failed to invoke ${method.name}: ${e.message}")
                        }
                    }
                }
            }
            // Note: Tuya Android SDK may not expose hardware decode directly
            // The SDK typically auto-selects hardware decode when available
            Log.d(TAG, "🚀 [LIVE_STREAMING] [$deviceId] Hardware decode: SDK auto-selection enabled")
        } catch (e: Exception) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Hardware decode check exception: ${e.message}")
        }
    }

    /**
     * ✅ Try to enable low latency mode for smoother streaming
     * Port from iOS setLowLatencyMode:
     */
    private fun tryEnableLowLatencyMode() {
        try {
            val p2p = cameraP2P ?: return
            val clazz = p2p.javaClass

            // Look for low latency methods
            val lowLatencyMethods = clazz.methods.filter {
                it.name.contains("LowLatency", ignoreCase = true) ||
                it.name.contains("Latency", ignoreCase = true)
            }

            if (lowLatencyMethods.isNotEmpty()) {
                Log.d(TAG, "🔧 [LIVE_STREAMING] [$deviceId] Found latency methods: ${lowLatencyMethods.map { it.name }}")
                // Try to invoke if found
                lowLatencyMethods.forEach { method ->
                    if (method.parameterTypes.size == 1 &&
                        (method.parameterTypes[0] == Boolean::class.java ||
                         method.parameterTypes[0] == java.lang.Boolean::class.java)) {
                        try {
                            method.invoke(p2p, true)
                            Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] Enabled ${method.name}")
                        } catch (e: Exception) {
                            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Failed to invoke ${method.name}: ${e.message}")
                        }
                    }
                }
            } else {
                Log.d(TAG, "ℹ️ [LIVE_STREAMING] [$deviceId] No low latency methods found in SDK")
            }
        } catch (e: Exception) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Low latency check exception: ${e.message}")
        }
    }

    /**
     * ✅ Try to set video buffer size for lower latency
     * Port from iOS setVideoFrameBufferSize:
     * Smaller buffer = lower latency but may cause frame drops on slow connections
     *
     * @param bufferSize Number of frames to buffer (default 2 for low latency)
     */
    private fun trySetBufferSize(bufferSize: Int = 2) {
        try {
            val p2p = cameraP2P ?: return
            val clazz = p2p.javaClass

            val bufferMethods = clazz.methods.filter {
                it.name.contains("Buffer", ignoreCase = true) ||
                it.name.contains("FrameBuffer", ignoreCase = true)
            }

            if (bufferMethods.isNotEmpty()) {
                Log.d(TAG, "🔧 [LIVE_STREAMING] [$deviceId] Found buffer methods: ${bufferMethods.map { it.name }}")
                bufferMethods.forEach { method ->
                    if (method.parameterTypes.size == 1 &&
                        (method.parameterTypes[0] == Int::class.java ||
                         method.parameterTypes[0] == Integer::class.java ||
                         method.parameterTypes[0] == java.lang.Integer::class.java)) {
                        try {
                            method.invoke(p2p, bufferSize)
                            Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] Set ${method.name} = $bufferSize")
                        } catch (e: Exception) {
                            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Failed ${method.name}: ${e.message}")
                        }
                    }
                }
            } else {
                Log.d(TAG, "ℹ️ [LIVE_STREAMING] [$deviceId] No buffer size methods found in SDK")
            }
        } catch (e: Exception) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Buffer size exception: ${e.message}")
        }
    }

    /**
     * ✅ Get optimal quality based on camera type and network
     * 4G cameras should use SD to save bandwidth and reduce lag
     */
    fun getOptimalQualityForDevice(): Int {
        val is4G = WirelessAwakeUtils.isWirelessAwakeSupported(deviceId)
        val activeCount = TuyaMultiCameraManager.getActivePreviewCount()

        return when {
            is4G -> QUALITY_STANDARD // Always SD for 4G
            activeCount > 1 -> QUALITY_STANDARD // SD for multi-camera
            else -> QUALITY_HD // HD for single camera on WiFi
        }.also {
            val qualityName = if (it == QUALITY_HD) "HD" else "SD"
            Log.d(TAG, "📊 [LIVE_STREAMING] [$deviceId] Optimal quality: $qualityName (4G=$is4G, activeCount=$activeCount)")
        }
    }

    private fun createP2PListener(): AbsP2pCameraListener {
        return object : AbsP2pCameraListener() {
            override fun onSessionStatusChanged(camera: Any?, sessionId: Int, sessionStatus: Int) {
                val statusName = when (sessionStatus) {
                    SESSION_CONNECTED -> "CONNECTED"
                    SESSION_TIMEOUT -> "TIMEOUT"
                    SESSION_CLOSED_BY_DEVICE -> "CLOSED_BY_DEVICE"
                    SESSION_CLOSED_TIMEOUT -> "CLOSED_TIMEOUT"
                    SESSION_AUTH_FAILED -> "AUTH_FAILED"
                    else -> "UNKNOWN($sessionStatus)"
                }
                Log.i(TAG, "📡 [LIVE_STREAMING] [$deviceId] Session status changed: $statusName (code: $sessionStatus)")

                when (sessionStatus) {
                    SESSION_TIMEOUT, SESSION_AUTH_FAILED -> {
                        // ✅ TUYA DOCS: When sessionStatus = -3 (timeout) or -105 (auth failed),
                        // try reconnecting and avoid infinite loop
                        Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Connection failed: $statusName - Triggering auto-reconnect")
                        isConnected = false
                        isConnecting = false
                        isPreviewing = false

                        // Broadcast error event
                        TuyaMultiCameraPlugin.broadcastEvent("error", deviceId, mapOf(
                            "errorCode" to sessionStatus,
                            "message" to "Connection $statusName"
                        ))

                        // ✅ Auto-reconnect for 4G cameras (critical for unstable networks)
                        val is4G = WirelessAwakeUtils.isWirelessAwakeSupported(deviceId)
                        if (is4G) {
                            Log.i(TAG, "📡 [LIVE_STREAMING] [$deviceId] 4G camera - Initiating auto-reconnect...")
                            handleConnectionError(sessionStatus)
                        } else {
                            // For WiFi cameras, also try reconnect but with warning
                            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] WiFi camera - Trying reconnect...")
                            handleConnectionError(sessionStatus)
                        }
                    }
                    SESSION_CLOSED_BY_DEVICE, SESSION_CLOSED_TIMEOUT -> {
                        Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Connection closed: $statusName")
                        isConnected = false
                        isConnecting = false
                        isPreviewing = false

                        TuyaMultiCameraPlugin.broadcastEvent("disconnected", deviceId, mapOf(
                            "reason" to statusName
                        ))

                        // ✅ Also try reconnect for closed sessions (important for 4G)
                        val is4G = WirelessAwakeUtils.isWirelessAwakeSupported(deviceId)
                        if (is4G && retryAttempt < TuyaCameraConnectionService.MAX_RETRY_ATTEMPTS) {
                            Log.i(TAG, "📡 [LIVE_STREAMING] [$deviceId] 4G camera session closed - Attempting reconnect...")
                            handleConnectionError(sessionStatus)
                        }
                    }
                }
            }

            override fun onReceiveFrameYUVData(
                sessionId: Int,
                y: ByteBuffer?,
                u: ByteBuffer?,
                v: ByteBuffer?,
                width: Int,
                height: Int,
                nFrameRate: Int,
                nIsKeyFrame: Int,
                timestamp: Long,
                nProgress: Long,
                nDuration: Long,
                camera: Any?
            ) {
                // 🔥 Send live_started event on first frame received (for Flutter UI update)
                if (!hasReportedFirstFrame) {
                    hasReportedFirstFrame = true
                    Log.i(TAG, "🎥 [LIVE_STREAMING] [$deviceId] First frame received! ${width}x${height}")

                    mainHandler.post {
                        LiveStreamEventBus.liveEventSink?.success(
                            mapOf("event" to "live_started", "devId" to deviceId)
                        )
                        TuyaMultiCameraPlugin.broadcastEvent("live_started",deviceId)
                        Log.d(TAG, "📤 [LIVE_STREAMING] [$deviceId] Sent live_started event to Flutter (first frame)")
                    }
                }
            }
        }
    }

    private fun connectCamera() {
        val p2p = cameraP2P
        if (p2p == null) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Cannot connect: P2P object is null")
            return
        }

        connectStartTime = System.currentTimeMillis()

        // ✅ NEW: Use dynamic connect mode (INTERNET for 4G, AUTO for normal)
        val connectMode = TuyaCameraConnectionService.getConnectMode(deviceId)
        val modeName = if (connectMode == TuyaCameraConnectionService.CONNECT_MODE_INTERNET) "INTERNET" else "AUTO"
        Log.i(TAG, "🔌 [LIVE_STREAMING] [$deviceId] Step 2: Connecting P2P (mode: $modeName)...")

        isConnecting = true  // ✅ Track connection state for pool management

        p2p.connect(deviceId, connectMode, object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                val connectTime = System.currentTimeMillis() - connectStartTime
                Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] P2P connected successfully!")
                Log.i(TAG, "   ├── sessionId: $sessionId")
                Log.i(TAG, "   ├── requestId: $requestId")
                Log.i(TAG, "   ├── data: $data")
                Log.i(TAG, "   └── connect time: ${connectTime}ms")

                isConnected = true
                isConnecting = false  // ✅ Reset connecting state
                isInitializing.set(false)
                retryAttempt = 0 // ✅ Reset retry count on success

                TuyaMultiCameraPlugin.broadcastEvent("connected", deviceId, mapOf(
                    "sessionId" to sessionId,
                    "connectTime" to connectTime
                ))

                // Check if we should start preview based on mode
                if (isMultiLensMode) {
                    // For multi-lens, check if all views are registered
                    if (multiLensViews.size >= expectedLensCount) {
                        Log.d(TAG, "📹 [LIVE_STREAMING] [$deviceId] Multi-lens: all ${multiLensViews.size} views ready, starting preview...")
                        startPreview()
                    } else {
                        Log.d(TAG, "📹 [LIVE_STREAMING] [$deviceId] Multi-lens: waiting for views (${multiLensViews.size}/$expectedLensCount)")
                        // 🔧 FIX: Retry checking views with timeout
                        scheduleViewsCheck()
                    }
                } else {
                    // For single-lens, check if video view is attached
                    if (videoView != null) {
                        Log.d(TAG, "📹 [LIVE_STREAMING] [$deviceId] Single-lens: view attached, starting preview...")
                        startPreview()
                    } else {
                        Log.d(TAG, "📹 [LIVE_STREAMING] [$deviceId] Single-lens: waiting for view...")
                        // 🔧 FIX: Retry checking view with timeout
                        scheduleViewsCheck()
                    }
                }
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                val connectTime = System.currentTimeMillis() - connectStartTime
                Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] P2P connect FAILED!")
                Log.e(TAG, "   ├── sessionId: $sessionId")
                Log.e(TAG, "   ├── requestId: $requestId")
                Log.e(TAG, "   ├── errorCode: $errCode")
                Log.e(TAG, "   └── elapsed: ${connectTime}ms")

                isConnected = false
                isConnecting = false  // ✅ Reset connecting state on failure

                // ✅ NEW: Handle connection error with retry
                handleConnectionError(errCode)
            }
        })
    }

    // ✅ NEW: Retry attempt counter
    private var retryAttempt = 0

    /**
     * ✅ NEW: Handle connection error with exponential backoff retry
     * Port từ iOS handleConnectionError()
     */
    private fun handleConnectionError(errorCode: Int) {
        if (!TuyaCameraConnectionService.isRetryableError(errorCode)) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Error $errorCode not retryable. Stopping.")
            isInitializing.set(false)
            TuyaMultiCameraPlugin.broadcastEvent("error", deviceId, mapOf(
                "errorCode" to errorCode,
                "message" to TuyaCameraConnectionService.getErrorMessage(errorCode),
                "stage" to "connect",
                "isFatal" to true
            ))
            return
        }

        if (retryAttempt < TuyaCameraConnectionService.MAX_RETRY_ATTEMPTS) {
            retryAttempt++
            val delayMs = TuyaCameraConnectionService.getRetryDelayMs(retryAttempt)
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Connection failed (code: $errorCode). Retrying in ${delayMs}ms... ($retryAttempt/${TuyaCameraConnectionService.MAX_RETRY_ATTEMPTS})")

            // Broadcast reconnecting event
            TuyaMultiCameraPlugin.broadcastEvent("reconnecting", deviceId, mapOf(
                "retryAttempt" to retryAttempt,
                "errorCode" to errorCode,
                "message" to "Retrying connection..."
            ))

            mainHandler.postDelayed({
                reconnect()
            }, delayMs)
        } else {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Connection failed after ${TuyaCameraConnectionService.MAX_RETRY_ATTEMPTS} retries. code: $errorCode")
            isInitializing.set(false)
            TuyaMultiCameraPlugin.broadcastEvent("error", deviceId, mapOf(
                "errorCode" to errorCode,
                "message" to "Connection failed after retries",
                "stage" to "connect",
                "isFatal" to true
            ))
        }
    }

    /**
     * ✅ NEW: Reconnect P2P for retry functionality
     */
    private fun reconnect() {
        val p2p = cameraP2P
        if (p2p == null) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] reconnect: P2P is null, re-initializing...")
            isInitializing.set(false)
            initializeCamera()
            return
        }

        if (isConnected) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] reconnect: already connected, starting preview...")
            startPreview()
            return
        }

        Log.i(TAG, "🔄 [LIVE_STREAMING] [$deviceId] Force reconnecting P2P (attempt ${retryAttempt})...")

        // Disconnect first for clean state
        try {
            p2p.disconnect(null)
        } catch (e: Exception) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Disconnect exception during reconnect: ${e.message}")
        }

        // Delay a bit to let SDK fully release old session
        mainHandler.postDelayed({
            TuyaCameraConnectionService.prepareForConnection(deviceId) {
                connectCamera()
            }
        }, 1000) // 1 second cleanup delay
    }

    /**
     * Set multi-lens mode with expected lens count
     * Only sets if not already in multi-lens mode to prevent overwriting
     */
    fun setMultiLensMode(lensCount: Int) {
        if (isMultiLensMode) {
            Log.d(TAG, "📹 [LIVE_STREAMING] [$deviceId] Multi-lens mode already set ($expectedLensCount lenses)")
            return
        }
        isMultiLensMode = true
        expectedLensCount = lensCount
        Log.i(TAG, "📹 [LIVE_STREAMING] [$deviceId] Multi-lens mode enabled: $lensCount lenses")
    }

    /**
     * 🔧 FIX: Schedule periodic check for views after connection success
     * Retries every 200ms for up to 15 seconds (increased from 3s for multi-lens)
     */
    private var viewsCheckRetryCount = 0
    private val MAX_VIEWS_CHECK_RETRIES = 75 // 75 * 200ms = 15 seconds (increased for multi-lens)
    private fun scheduleViewsCheck() {
        if (isPreviewing) {
            Log.d(TAG, "📹 [LIVE_STREAMING] [$deviceId] Already previewing, skip views check")
            return
        }

        if (viewsCheckRetryCount >= MAX_VIEWS_CHECK_RETRIES) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Views check timeout after ${MAX_VIEWS_CHECK_RETRIES * 200}ms")
            TuyaMultiCameraPlugin.broadcastEvent("error", deviceId, mapOf(
                "errorCode" to -1,
                "message" to "Views not attached in time",
                "stage" to "views_check"
            ))
            return
        }

        viewsCheckRetryCount++

        mainHandler.postDelayed({
            if (!isConnected || isPreviewing) {
                Log.d(TAG, "📹 [LIVE_STREAMING] [$deviceId] Views check cancelled (connected=$isConnected, previewing=$isPreviewing)")
                return@postDelayed
            }

            val viewsReady = if (isMultiLensMode) {
                multiLensViews.size >= expectedLensCount
            } else {
                videoView != null
            }

            if (viewsReady) {
                Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] Views ready after ${viewsCheckRetryCount * 200}ms, starting preview...")
                viewsCheckRetryCount = 0 // Reset for future use
                startPreview()
            } else {
                Log.d(TAG, "📹 [LIVE_STREAMING] [$deviceId] Views still not ready (${multiLensViews.size}/$expectedLensCount), retry ${viewsCheckRetryCount}/$MAX_VIEWS_CHECK_RETRIES")
                scheduleViewsCheck() // Retry
            }
        }, 200)
    }

    /**
     * Attach video view for multi-lens camera with specific index
     * @param view The ThingCameraView to attach
     * @param lensIndex The lens index (1, 2, 3, etc.) from split_info
     * @param lensType The lens type (1=PTZ, 2=Bullet, etc.)
     */
    fun attachVideoViewWithIndex(view: ThingCameraView, lensIndex: Int, lensType: Int) {
        Log.i(TAG, "🎥 [LIVE_STREAMING] [$deviceId] Attaching multi-lens view: index=$lensIndex, type=$lensType")
        Log.d(TAG, "   ├── view size: ${view.width}x${view.height}")
        Log.d(TAG, "   ├── isConnected: $isConnected")
        Log.d(TAG, "   ├── isPreviewing: $isPreviewing")
        Log.d(TAG, "   └── registered views: ${multiLensViews.size}/$expectedLensCount")

        // Store the view with its index
        multiLensViews[lensIndex] = view

        // Set the primary video view if this is index 1
        if (lensIndex == 1) {
            this.videoView = view
        }

        // Setup layout observer
        setupLayoutObserver(view)

        // Generate camera view for this lens
        val createdView = view.createdView()
        if (createdView != null) {
            cameraP2P?.generateCameraView(createdView)

            // Set type and index on the view for SDK to route frames correctly
            try {
                view.setType(lensType)
                view.setIndex(lensIndex)
                Log.d(TAG, "✅ [LIVE_STREAMING] [$deviceId] Lens $lensIndex view generated (type=$lensType)")
            } catch (e: Exception) {
                Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Could not set type/index: ${e.message}")
            }
        } else {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] createdView() returned null for lens $lensIndex")
        }

        // Check if all views are registered for multi-lens mode
        if (isMultiLensMode && multiLensViews.size >= expectedLensCount) {
            Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] All $expectedLensCount lens views registered")

            // Start preview if connected and not already previewing
            if (isConnected && !isPreviewing) {
                Log.d(TAG, "📹 [LIVE_STREAMING] [$deviceId] All views ready, starting preview...")
                startPreview()
            }
        }
    }

    /**
     * Attach video view and setup frame observer (for single-lens cameras)
     */
    fun attachVideoView(view: ThingCameraView) {
        // If in multi-lens mode, use index-based attach
        if (isMultiLensMode) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] In multi-lens mode, use attachVideoViewWithIndex instead")
            return
        }

        Log.i(TAG, "🎥 [LIVE_STREAMING] [$deviceId] Step 3: Attaching video view (single-lens)")
        Log.d(TAG, "   ├── view size: ${view.width}x${view.height}")
        Log.d(TAG, "   ├── isConnected: $isConnected")
        Log.d(TAG, "   └── isPreviewing: $isPreviewing")

        this.videoView = view

        // ✅ Setup layout observer to update video view frame (port từ iOS)
        setupLayoutObserver(view)

        // Generate camera view for rendering
        val createdView = view.createdView()
        if (createdView != null) {
            cameraP2P?.generateCameraView(createdView)
            Log.d(TAG, "✅ [LIVE_STREAMING] [$deviceId] Camera view generated and bound")
        } else {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] createdView() returned null")
        }

        // If already connected, start preview
        if (isConnected && !isPreviewing) {
            Log.d(TAG, "📹 [LIVE_STREAMING] [$deviceId] Already connected, starting preview...")
            startPreview()
        }
    }

    /**
     * ✅ Setup layout observer to handle video view frame updates (port từ iOS layoutSubviews)
     */
    private fun setupLayoutObserver(view: ThingCameraView) {
        // Remove old observer if exists
        layoutObserver?.let {
            view.viewTreeObserver.removeOnGlobalLayoutListener(it)
        }

        layoutObserver = ViewTreeObserver.OnGlobalLayoutListener {
            updateVideoViewFrame()
        }
        view.viewTreeObserver.addOnGlobalLayoutListener(layoutObserver)
        Log.d(TAG, "📐 [LIVE_STREAMING] [$deviceId] Layout observer attached")
    }

    /**
     * ✅ Update video view frame when container size changes (port from iOS)
     * @param lensIndex Optional lens index for multi-lens mode (0 for single lens)
     */
    fun updateVideoViewFrame(lensIndex: Int = 0) {
        if (isMultiLensMode && multiLensViews.containsKey(lensIndex)) {
            val view = multiLensViews[lensIndex]
            val width = view?.width ?: 0
            val height = view?.height ?: 0
            if (width > 0 && height > 0) {
                // ThingCameraView handles frame internally via setType/setIndex
                Log.v(TAG, "📐 [LIVE_STREAMING] [$deviceId] Lens $lensIndex frame: ${width}x${height}")
            }
        } else {
            val view = videoView ?: return
            val width = view.width
            val height = view.height
            if (width > 0 && height > 0) {
                // ThingCameraView handles frame internally
                Log.v(TAG, "📐 [LIVE_STREAMING] [$deviceId] Single lens frame: ${width}x${height}")
            }
        }
    }

    fun startPreview() {
        val p2p = cameraP2P
        if (p2p == null) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Cannot start preview: P2P is null")
            return
        }

        if (!isConnected) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Cannot start preview: Not connected")
            return
        }

        if (isPreviewing) {
            Log.d(TAG, "ℹ️ [LIVE_STREAMING] [$deviceId] Already previewing, skip")
            return
        }

        previewStartTime = System.currentTimeMillis()

        // ✅ Use dynamic quality based on camera type and active cameras
        val optimalQuality = getOptimalQualityForDevice()
        val qualityName = if (optimalQuality == QUALITY_HD) "HD" else "STANDARD"
        Log.i(TAG, "▶️ [LIVE_STREAMING] [$deviceId] Step 4: Starting preview (quality: $qualityName)")

        p2p.startPreview(optimalQuality, object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                val previewTime = System.currentTimeMillis() - previewStartTime
                Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] Preview started successfully!")
                Log.i(TAG, "   ├── sessionId: $sessionId")
                Log.i(TAG, "   ├── preview start time: ${previewTime}ms")
                Log.i(TAG, "   ├── quality: $qualityName")
                Log.i(TAG, "   └── order: $orderIndex (${if (orderIndex == 0) "primary - audio enabled" else "secondary - audio muted"})")

                isPreviewing = true

                // ✅ Mute audio for non-primary cameras to save bandwidth (port từ iOS)
                if (orderIndex > 0) {
                    p2p.setMute(1, null) // 1 = muted
                    Log.d(TAG, "🔇 [LIVE_STREAMING] [$deviceId] Audio muted (non-primary camera)")
                } else {
                    Log.d(TAG, "🔊 [LIVE_STREAMING] [$deviceId] Audio enabled (primary camera)")
                }

                TuyaMultiCameraPlugin.broadcastEvent("previewStarted", deviceId, mapOf(
                    "previewTime" to previewTime,
                    "quality" to qualityName
                ))

                // 🔥 Send live_started event to Flutter for UI update (hide loading)
                mainHandler.post {
                    LiveStreamEventBus.liveEventSink?.success(
                        mapOf("event" to "live_started", "devId" to deviceId)
                    )
                    TuyaMultiCameraPlugin.broadcastEvent("live_started",deviceId)
                    Log.d(TAG, "📤 [LIVE_STREAMING] [$deviceId] Sent live_started to Flutter")
                }
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                val previewTime = System.currentTimeMillis() - previewStartTime
                Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Start preview FAILED!")
                Log.e(TAG, "   ├── sessionId: $sessionId")
                Log.e(TAG, "   ├── errorCode: $errCode")
                Log.e(TAG, "   └── elapsed: ${previewTime}ms")

                isPreviewing = false

                TuyaMultiCameraPlugin.broadcastEvent("error", deviceId, mapOf(
                    "errorCode" to errCode,
                    "message" to "Start preview failed",
                    "stage" to "preview"
                ))
            }
        })
    }

    /**
     * Stop preview and optionally capture thumbnail (port từ iOS pausePreview)
     */
    fun stopPreview() {
        val p2p = cameraP2P
        if (p2p == null || !isPreviewing) {
            Log.d(TAG, "ℹ️ [LIVE_STREAMING] [$deviceId] Not previewing or P2P null, skip stop")
            return
        }

        Log.i(TAG, "⏹️ [LIVE_STREAMING] [$deviceId] Stopping preview...")

        // ✅ Capture thumbnail before stopping (port từ iOS)
        captureThumbnail()

        p2p.stopPreview(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] Preview stopped successfully")
                isPreviewing = false
                TuyaMultiCameraPlugin.broadcastEvent("previewStopped", deviceId)
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Stop preview failed: $errCode")
                isPreviewing = false
            }
        })
    }

    /**
     * ✅ Capture thumbnail from current video stream (port từ iOS captureThumbnail)
     */
    private fun captureThumbnail() {
        val p2p = cameraP2P
        if (p2p == null || !isPreviewing) {
            Log.d(TAG, "📸 [LIVE_STREAMING] [$deviceId] Skip thumbnail: not previewing")
            return
        }

        try {
            val documentsDir = context.filesDir
            val thumbnailPath = File(documentsDir, "thumbnail_${deviceId}.jpg").absolutePath

            Log.d(TAG, "📸 [LIVE_STREAMING] [$deviceId] Capturing thumbnail to: $thumbnailPath")

            p2p.snapshot(thumbnailPath, context, object : OperationDelegateCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                    Log.d(TAG, "📸 [LIVE_STREAMING] [$deviceId] Thumbnail captured: $data")
                    TuyaMultiCameraPlugin.broadcastEvent("thumbnail_saved", deviceId, mapOf(
                        "thumbnailPath" to (data ?: thumbnailPath),
                        "timestamp" to System.currentTimeMillis()
                    ))
                }

                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                    Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Thumbnail capture failed: $errCode")
                }
            })
        } catch (e: Exception) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Thumbnail exception: ${e.message}")
        }
    }

    fun resumePreview() {
        Log.i(TAG, "▶️ [LIVE_STREAMING] [$deviceId] Resume preview requested")
        Log.d(TAG, "   ├── isConnected: $isConnected")
        Log.d(TAG, "   └── isPreviewing: $isPreviewing")

        if (!isConnected) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Cannot resume: Not connected")
            return
        }
        if (isPreviewing) {
            Log.d(TAG, "ℹ️ [LIVE_STREAMING] [$deviceId] Already previewing, skip")
            return
        }
        startPreview()
    }

    fun disconnect() {
        Log.i(TAG, "🔌 [LIVE_STREAMING] [$deviceId] ========== DISCONNECT ==========")

        val p2p = cameraP2P
        if (p2p == null) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] P2P already null, cleanup only")
            cleanup()
            return
        }

        // ✅ Stop recording if active (cleanup before disconnect)
        if (isRecording) {
            Log.d(TAG, "🛑 [LIVE_STREAMING] [$deviceId] Stopping recording before disconnect")
            try {
                p2p.stopRecordLocalMp4(null)
            } catch (e: Exception) {
                Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Stop recording exception: ${e.message}")
            }
            isRecording = false
        }

        // ✅ Stop audio talk if active (cleanup before disconnect)
        if (isTalking) {
            Log.d(TAG, "🛑 [LIVE_STREAMING] [$deviceId] Stopping audio talk before disconnect")
            try {
                p2p.stopAudioTalk(null)
            } catch (e: Exception) {
                Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Stop audio talk exception: ${e.message}")
            }
            isTalking = false
        }

        // Stop preview first
        if (isPreviewing) {
            Log.d(TAG, "⏹️ [LIVE_STREAMING] [$deviceId] Stopping preview before disconnect")
            p2p.stopPreview(null)
            isPreviewing = false
        }

        // Remove listener
        p2pListener?.let {
            p2p.removeOnP2PCameraListener(it)
            Log.d(TAG, "✅ [LIVE_STREAMING] [$deviceId] P2P listener removed")
        }

        // Disconnect P2P
        Log.d(TAG, "🔌 [LIVE_STREAMING] [$deviceId] Disconnecting P2P...")
        p2p.disconnect(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] P2P disconnected successfully")
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] P2P disconnect failed: $errCode")
            }
        })

        // Destroy P2P
        try {
            p2p.destroyP2P()
            Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] P2P destroyed")
        } catch (e: Exception) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Destroy P2P exception: ${e.message}")
        }

        cleanup()

        TuyaMultiCameraPlugin.broadcastEvent("disconnected", deviceId)
        Log.i(TAG, "🔌 [LIVE_STREAMING] [$deviceId] ========== DISCONNECT COMPLETE ==========")
    }

    /**
     * ✅ Cleanup resources
     */
    private fun cleanup() {
        // Remove layout observer
        videoView?.let { view ->
            layoutObserver?.let {
                view.viewTreeObserver.removeOnGlobalLayoutListener(it)
            }
        }
        layoutObserver = null

        isConnected = false
        isPreviewing = false
        cameraP2P = null
        videoView = null
        p2pListener = null
        isInitializing.set(false)

        // Clear multi-lens state
        multiLensViews.clear()
        expectedLensCount = 0
        isMultiLensMode = false
        hasReportedFirstFrame = false
        viewsCheckRetryCount = 0 // 🔧 FIX: Reset retry count

        Log.d(TAG, "🧹 [LIVE_STREAMING] [$deviceId] Cleanup complete")
    }

    // ==================== VIDEO CONTROL METHODS ====================

    /**
     * Set mute/unmute for audio
     * @param mute 1 = mute, 0 = unmute
     */
    fun setMute(mute: Int, result: MethodChannel.Result) {
        Log.d(TAG, "🔇 [LIVE_STREAMING] [$deviceId] setMute($mute) called")

        val p2p = cameraP2P
        if (p2p == null) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] setMute failed: P2P is null")
            result.error("NULL_P2P", "Camera P2P is null for $deviceId", null)
            return
        }

        p2p.setMute(mute, object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d(TAG, "✅ [LIVE_STREAMING] [$deviceId] Mute set to $mute successfully")
                result.success("success")
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] setMute($mute) failed: $errCode")
                result.error("MUTE_FAILED", "Failed to set mute: $errCode", null)
            }
        })
    }

    /**
     * Take screenshot from live stream
     */
    fun takeScreenshot(result: MethodChannel.Result, isFavorite: Boolean = false) {
        Log.d(TAG, "📸 [LIVE_STREAMING] [$deviceId] takeScreenshot() called, isFavorite=$isFavorite")

        val p2p = cameraP2P
        if (p2p == null) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Screenshot failed: P2P is null")
            result.error("NULL_P2P", "Camera P2P is null for $deviceId", null)
            return
        }

        if (!isPreviewing) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Screenshot failed: Not previewing")
            result.error("NOT_PREVIEWING", "Camera is not previewing for $deviceId", null)
            return
        }

        try {
            val picturesDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES)
            val appDir = File(picturesDir, "ADALibrary").apply { if (!exists()) mkdirs() }
            val fileName = "screenshot_${deviceId}_${System.currentTimeMillis()}.jpg"
            val file = File(appDir, fileName)
            val path = file.absolutePath

            Log.i(TAG, "📸 [LIVE_STREAMING] [$deviceId] Taking screenshot...")
            Log.d(TAG, "   └── path: $path")

            p2p.snapshot(path, context, object : OperationDelegateCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                    Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] Screenshot saved: ${data ?: path}")
                    result.success(data ?: path)
                }

                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                    Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Screenshot failed: $errCode")
                    result.error("SCREENSHOT_FAILED", "Failed to take screenshot: $errCode", null)
                }
            })
        } catch (e: Exception) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Screenshot exception: ${e.message}")
            result.error("SCREENSHOT_ERROR", e.message, null)
        }
    }

    // Recording state
    private var isRecording = false
    private var recordingStartTime: Long = 0

    /**
     * Start recording video to local storage
     */
    fun startRecording(result: MethodChannel.Result) {
        Log.i(TAG, "🎬 [LIVE_STREAMING] [$deviceId] startRecording() called")

        val p2p = cameraP2P
        if (p2p == null) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Start recording failed: P2P is null")
            result.error("NULL_P2P", "Camera P2P is null for $deviceId", null)
            return
        }

        if (!isPreviewing) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Start recording failed: Not previewing")
            result.error("NOT_PREVIEWING", "Camera is not previewing for $deviceId", null)
            return
        }

        if (isRecording) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Already recording")
            result.error("ALREADY_RECORDING", "Already recording for $deviceId", null)
            return
        }

        try {
            val videoDir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_MOVIES)
            val appDir = File(videoDir, "ADALibrary").apply { if (!exists()) mkdirs() }

            recordingStartTime = System.currentTimeMillis()
            Log.i(TAG, "🎬 [LIVE_STREAMING] [$deviceId] Starting recording...")
            Log.d(TAG, "   └── path: ${appDir.absolutePath}")

            p2p.startRecordLocalMp4(appDir.absolutePath, context, object : OperationDelegateCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                    isRecording = true
                    Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] Recording started successfully")
                    result.success("success")

                    TuyaMultiCameraPlugin.broadcastEvent("recordingStarted", deviceId)
                }

                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                    Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Start recording failed: $errCode")
                    result.error("RECORDING_FAILED", "Failed to start recording: $errCode", null)
                }
            })
        } catch (e: Exception) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Start recording exception: ${e.message}")
            result.error("RECORDING_ERROR", e.message, null)
        }
    }

    /**
     * Stop recording video
     */
    fun stopRecording(result: MethodChannel.Result) {
        Log.i(TAG, "⏹️ [LIVE_STREAMING] [$deviceId] stopRecording() called")

        val p2p = cameraP2P
        if (p2p == null) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Stop recording failed: P2P is null")
            result.error("NULL_P2P", "Camera P2P is null for $deviceId", null)
            return
        }

        if (!isRecording) {
            Log.d(TAG, "ℹ️ [LIVE_STREAMING] [$deviceId] Not recording, skip")
            result.success(null)
            return
        }

        val recordingDuration = System.currentTimeMillis() - recordingStartTime
        Log.i(TAG, "⏹️ [LIVE_STREAMING] [$deviceId] Stopping recording (duration: ${recordingDuration}ms)")

        p2p.stopRecordLocalMp4(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                isRecording = false
                Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] Recording stopped")
                Log.d(TAG, "   ├── file: $data")
                Log.d(TAG, "   └── duration: ${recordingDuration}ms")
                result.success(data)

                TuyaMultiCameraPlugin.broadcastEvent("recordingStopped", deviceId, mapOf(
                    "filePath" to (data ?: ""),
                    "duration" to recordingDuration
                ))
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                isRecording = false
                Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Stop recording failed: $errCode")
                result.error("STOP_RECORDING_FAILED", "Failed to stop recording: $errCode", null)
            }
        })
    }

    // Talk state
    private var isTalking = false

    /**
     * Start two-way audio talk
     */
    fun startAudioTalk(result: MethodChannel.Result) {
        Log.i(TAG, "🎙️ [LIVE_STREAMING] [$deviceId] startAudioTalk() called")

        val p2p = cameraP2P
        if (p2p == null) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Start talk failed: P2P is null")
            result.error("NULL_P2P", "Camera P2P is null for $deviceId", null)
            return
        }

        if (!isConnected) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Start talk failed: Not connected")
            result.error("NOT_CONNECTED", "Camera is not connected for $deviceId", null)
            return
        }

        if (isTalking) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Already talking")
            result.error("ALREADY_TALKING", "Already in talk mode for $deviceId", null)
            return
        }

        p2p.startAudioTalk(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                isTalking = true
                Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] Audio talk started")
                result.success("success")

                TuyaMultiCameraPlugin.broadcastEvent("talkStarted", deviceId)
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Start audio talk failed: $errCode")
                result.error("TALK_FAILED", "Failed to start audio talk: $errCode", null)
            }
        })
    }

    /**
     * Stop two-way audio talk
     */
    fun stopAudioTalk(result: MethodChannel.Result) {
        Log.i(TAG, "🔇 [LIVE_STREAMING] [$deviceId] stopAudioTalk() called")

        val p2p = cameraP2P
        if (p2p == null) {
            Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Stop talk failed: P2P is null")
            result.error("NULL_P2P", "Camera P2P is null for $deviceId", null)
            return
        }

        if (!isTalking) {
            Log.d(TAG, "ℹ️ [LIVE_STREAMING] [$deviceId] Not talking, skip")
            result.success("success")
            return
        }

        p2p.stopAudioTalk(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                isTalking = false
                Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] Audio talk stopped")
                result.success("success")

                TuyaMultiCameraPlugin.broadcastEvent("talkStopped", deviceId)
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                isTalking = false
                Log.e(TAG, "❌ [LIVE_STREAMING] [$deviceId] Stop audio talk failed: $errCode")
                result.error("STOP_TALK_FAILED", "Failed to stop audio talk: $errCode", null)
            }
        })
    }

    /**
     * Get video bitrate (for debugging)
     */
    fun getVideoBitRate(): Double {
        val p2p = cameraP2P ?: return 0.0
        return try {
            val bitrate = p2p.videoBitRateKbps
            Log.d(TAG, "📊 [LIVE_STREAMING] [$deviceId] Video bitrate: ${bitrate}kbps")
            bitrate
        } catch (e: Exception) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Get bitrate exception: ${e.message}")
            0.0
        }
    }

    /**
     * Get current camera state for debugging
     */
    fun getState(): Map<String, Any> {
        return mapOf(
            "deviceId" to deviceId,
            "orderIndex" to orderIndex,
            "isConnected" to isConnected,
            "isPreviewing" to isPreviewing,
            "isRecording" to isRecording,
            "isTalking" to isTalking,
            "hasP2P" to (cameraP2P != null),
            "hasVideoView" to (videoView != null),
            "hasPTZ" to (ptzManager != null)
        )
    }
}
