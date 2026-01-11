package com.camera_app.presentation

import android.content.Context
import android.util.Log
import android.view.View
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.android.camera.sdk.api.IThingIPCPTZ
import com.thingclips.smart.camera.middleware.p2p.IThingSmartCameraP2P
import com.thingclips.smart.camera.middleware.widget.ThingCameraView
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.platform.PlatformView
import com.thingclips.smart.sdk.api.IResultCallback
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.AbsP2pCameraListener
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.OperationDelegateCallBack

import com.thingclips.smart.camera.middleware.widget.AbsVideoViewCallback
import com.thingclips.smart.home.sdk.ThingHomeSdk
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.GlobalScope
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext


abstract class BaseCameraPlatformView(
    protected val context: Context,
    protected val messenger: BinaryMessenger,
    val id: Int,
    protected val creationParams: Map<String, Any>?
) : PlatformView {

    // Common properties
    protected val mVideoView: ThingCameraView = ThingCameraView(context)
    // For multi-camera support: manage multiple P2P objects by devId
    protected val multiCameraP2PMap = mutableMapOf<String, IThingSmartCameraP2P<Any>>()
    var mCameraP2P: IThingSmartCameraP2P<Any>? = null
    protected lateinit var p2pListener: AbsP2pCameraListener
    val devId: String = creationParams?.get("devId") as? String ?: ""
    val ptz: IThingIPCPTZ? = ThingIPCSdk.getPTZInstance(devId)
    protected var isConnected = false
    protected var hasConnected = false
    protected var isPreviewReady = false
    protected val pendingCalls = ArrayDeque<PendingCall>()
    val showLogo = creationParams?.get("showLogo") as? Boolean ?: true
    protected data class PendingCall(val run: () -> Unit)

    init {
        Log.d("BaseCameraView", "🔧 Init base camera view with devId = $devId")
        // Support multi-camera initialization if needed
        // Check if this is multi-lens mode - if so, let subclass handle initialization
        val isMultiLens = creationParams?.get("isMultiLens") as? Boolean ?: false
        if (!isMultiLens) {
            initializeCamera()
        }
        // For multi-lens, LiveCameraPlatformView will call initializeMultiLensCamera()
    }

    protected fun initializeCamera() {
        // If supporting multiple devIds, get from creationParams
        val devIdList = (creationParams?.get("devIdList") as? List<*>)?.filterIsInstance<String>()
        if (devIdList != null && devIdList.size > 1) {
            // Multi-camera mode
            val cameraInstance = ThingIPCSdk.getCameraInstance()
            for ((index, deviceId) in devIdList.withIndex()) {
                val p2p = cameraInstance?.createCameraP2P(deviceId)
                if (p2p != null) {
                    multiCameraP2PMap[deviceId] = p2p
                    // Attach views as needed (for demo, just use mVideoView for first, extend for more)
                    val videoView = mVideoView // Could be extended for >1 camera
                    videoView.setViewCallback(object : AbsVideoViewCallback() {
                        override fun onCreated(view: Any) {
                            super.onCreated(view)
                            p2p.generateCameraView(view)
                            // Optionally set split info here
                            onViewCreated(view)
                        }
                    })
                    videoView.createVideoView(deviceId)
                }
            }
        } else {
            // Single camera mode
            val cameraInstance = ThingIPCSdk.getCameraInstance()
            mCameraP2P = cameraInstance?.createCameraP2P(devId)

            // Setup view
            mVideoView.setViewCallback(object : AbsVideoViewCallback() {
                override fun onCreated(view: Any) {
                    super.onCreated(view)
                    mCameraP2P?.generateCameraView(view)
                    onViewCreated(view)
                }
            })
            mVideoView.createVideoView(devId)

            // Register listener
            p2pListener = createP2pListener()
            mCameraP2P?.registerP2PCameraListener(p2pListener)

            // Connect to camera
            connectToCamera()
        }
    }

    protected abstract fun onViewCreated(view: Any)
    protected abstract fun createP2pListener(): AbsP2pCameraListener
    protected abstract fun connectToCamera()

    protected fun enqueueOrRun(action: () -> Unit) {
        if (isPreviewReady) {
            Log.d("BaseCameraView", "Run ngay vì preview ready")
            action()
        } else {
            Log.d("BaseCameraView", "⚠️ Chưa ready → enqueue")
            pendingCalls.addLast(PendingCall(action))
        }
    }

    protected fun flushPending() {
        while (pendingCalls.isNotEmpty()) {
            try {
                pendingCalls.removeFirst().run()
            } catch (t: Throwable) {
                Log.w("BaseCameraView", "queued action error: ${t.message}")
            }
        }
    }

    protected fun ensureConnectedThen(
        actionName: String,
        result: MethodChannel.Result,
        action: () -> Unit
    ) {
        if (mCameraP2P == null) {
            result.error("P2P_NULL", "$actionName failed: mCameraP2P is null", null)
            return
        }

        if (isConnected) {
            action()
            return
        }

        Log.w("BaseCameraView", "$actionName: Not connected → reconnecting...")

        mCameraP2P?.connect(devId, 0, object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                isConnected = true
                Log.d("BaseCameraView", "✅ Reconnected → running $actionName")
                action()
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                result.error("RECONNECT_FAIL", "$actionName reconnect failed (code=$errCode)", null)
            }
        })
    }

    // Common methods that both live and playback might need
    fun setMute(mute: Int, result: MethodChannel.Result) {
        Log.d("BaseCameraView", "🔇 setMute=$mute")
        mCameraP2P?.setMute(mute, object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d("BaseCameraView", "✅ Mute set successfully")
                result.success("success")
            }
            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e("BaseCameraView", "❌ Set mute failed: $errCode")
                result.error("SET_MUTE_FAILED", "Mute error: $errCode", null)
            }
        }) ?: result.error("NULL_P2P", "Camera is null", null)
    }

    fun setVideoQuality(devId: String, quality: Int, result: MethodChannel.Result) {
        if (mCameraP2P == null) {
            result.error("NULL_P2P", "Camera is null", null)
            return
        }

        Log.d("TuyaView", "🎞️ setVideoClarity($quality) for devId=$devId")

        mCameraP2P?.setVideoClarity(quality, object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d("TuyaView", "✅ Video quality set successfully: $data")
                result.success(mapOf(
                    "clarity" to (data ?: quality.toString()) // fallback nếu SDK trả về null
                ))
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e("TuyaView", "❌ Failed to set video quality: $errCode")
                result.error("SET_VIDEO_QUALITY_FAILED", "Error code: $errCode", null)
            }
        })
    }
    fun getSupportedQualities(result: MethodChannel.Result) {
        try {
            val cameraInstance = ThingIPCSdk.getCameraInstance()
            val config = cameraInstance?.getCameraConfig(devId)
            if (config == null) {
                result.error("NO_CONFIG", "Camera config not found", null)
                return
            }

            val videoNum = config.videoNum // Số stream hỗ trợ (1, 2, hoặc 3)
            val defaultDef = config.defaultDefinition // 2:SD, 4:HD, 8:UHD

            Log.d("TuyaView", "🎞️ Camera Config: videoNum=$videoNum, defaultDefinition=$defaultDef")

            val supported = mutableListOf<Int>()

            when (videoNum) {
                1 -> {
                    // Chỉ 1 stream - sử dụng defaultDefinition
                    supported.add(defaultDef)
                }
                2 -> {
                    // 2 streams - thường là SD + HD
                    supported.addAll(listOf(2, 4))
                }
                else -> {
                    // 3+ streams hoặc trường hợp đặc biệt
                    // Kiểm tra defaultDef để xác định range hỗ trợ
                    when (defaultDef) {
                        8 -> supported.addAll(listOf(2, 4, 8)) // UHD camera → hỗ trợ cả 3
                        4 -> supported.addAll(listOf(2, 4))    // HD camera → SD + HD
                        else -> supported.add(defaultDef)      // Fallback
                    }
                }
            }

            // Đảm bảo luôn có ít nhất SD nếu list rỗng
            if (supported.isEmpty()) {
                supported.add(2) // Default SD
            }

            Log.d("TuyaView", "🎞️ Supported qualities = $supported")
            result.success(mapOf("supportedQualities" to supported))
        } catch (e: Exception) {
            Log.e("TuyaView", "❌ getSupportedQualities error: ${e.message}")
            result.error("GET_QUALITIES_FAIL", e.message, null)
        }
    }
    fun getVideoQuality(result: MethodChannel.Result) {
        val cam = mCameraP2P
        if (cam == null) {
            result.error("NULL_P2P", "Camera is null", null)
            return
        }

        cam.getVideoClarity(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                val current = data?.toIntOrNull() ?: 2 // 2=SD, 4=HD, 8=UHD
                result.success(mapOf("currentQuality" to current))
            }
            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                result.error("GET_QUALITY_FAILED", "err=$errCode", null)
            }
        })
    }

    fun setMotionSensitivity(devId: String, level: Int, result: MethodChannel.Result) {
        try {
            val dpHelper = ThingIPCSdk.createIPCDpHelper(devId)
            val dpCode = dpHelper.getDPCodeById("106")
            if (!dpHelper.querySupportByDPCode(dpCode)) {
                result.error("UNSUPPORTED_DP", "DP $dpCode not supported", null)
                return
            }
            val value = level.coerceIn(0, 2).toString()     // enum phải là String
            dpHelper.publishDps(dpCode, value, object : IResultCallback {
                override fun onSuccess() = result.success(true)
                override fun onError(code: String?, error: String?) {
                    result.error("SET_SENSITIVITY_FAILED", "$code - $error", null)
                }
            })
        } catch (e: Exception) {
            result.error("SET_SENSITIVITY_EXCEPTION", e.message, null)
        }
    }

    // ============= TWO-WAY TALK =============
    fun checkTalkSupport(result: MethodChannel.Result) {
        val cameraInstance = ThingIPCSdk.getCameraInstance()
        val config = cameraInstance?.getCameraConfig(devId)

        val supportSpeaker = config?.isSupportSpeaker ?: false
        val supportPickup = config?.isSupportPickup ?: false
        val supportTalkSwitch = config?.isSupportChangeTalkBackMode ?: false
        val defaultMode = config?.defaultTalkBackMode ?: 0

        result.success(mapOf(
            "supportSpeaker" to supportSpeaker,
            "supportPickup" to supportPickup,
            "supportTalkSwitch" to supportTalkSwitch,
            "defaultMode" to defaultMode
        ))
    }


    fun startTwoWayTalk(result: MethodChannel.Result) {
        Log.d("PlaybackCameraView", "🎤 Starting two-way talk")

        mCameraP2P?.startAudioTalk(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d("PlaybackCameraView", "✅ Two-way talk started")
                result.success("started")
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e("PlaybackCameraView", "❌ Failed to start two-way talk: $errCode")
                result.error("TALK_START_FAILED", "Error code: $errCode", null)
            }
        }) ?: result.error("NULL_P2P", "Camera P2P not initialized", null)
    }

    fun stopTwoWayTalk(result: MethodChannel.Result) {
        Log.d("PlaybackCameraView", "🔇 Stopping two-way talk")

        mCameraP2P?.stopAudioTalk(object : OperationDelegateCallBack {
            override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                Log.d("PlaybackCameraView", "✅ Two-way talk stopped")
                result.success("stopped")
            }

            override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                Log.e("PlaybackCameraView", "❌ Failed to stop two-way talk: $errCode")
                result.error("TALK_STOP_FAILED", "Error code: $errCode", null)
            }
        }) ?: result.error("NULL_P2P", "Camera P2P not initialized", null)
    }

    // ============= AUDIO EFFECTS =============
    fun setAudioEffect(effectType: Int, result: MethodChannel.Result) {
        Log.d("PlaybackCameraView", "🎵 Setting audio effect: $effectType")

        try {
            // Effect types: 0=NONE, 1=BOY, 2=UNCLE, 3=ROBOT, 4=GIRL
            mCameraP2P?.setAudioEffect(effectType)
            result.success(mapOf("success" to true, "effectType" to effectType))
        } catch (e: Exception) {
            Log.e("PlaybackCameraView", "❌ Failed to set audio effect: ${e.message}")
            result.error("AUDIO_EFFECT_FAILED", e.message, null)
        }
    }

    // ============= GET VIDEO BITRATE =============
    fun getVideoBitRate(result: MethodChannel.Result) {
        try {
            val bitRate = mCameraP2P?.getVideoBitRateKbps() ?: 0.0
            Log.d("PlaybackCameraView", "📊 Video bitrate: $bitRate Kbps")
            result.success(mapOf("bitRate" to bitRate))
        } catch (e: Exception) {
            Log.e("PlaybackCameraView", "❌ Failed to get bitrate: ${e.message}")
            result.error("GET_BITRATE_FAILED", e.message, null)
        }
    }

    // ============= IVA (Intelligent Video Analytics) =============
    fun setEnableIVA(enable: Boolean, result: MethodChannel.Result) {
        Log.d("PlaybackCameraView", "🤖 Setting IVA: $enable")

        try {
            mCameraP2P?.setEnableIVA(enable)
            result.success(mapOf("success" to true, "enabled" to enable))
        } catch (e: Exception) {
            Log.e("PlaybackCameraView", "❌ Failed to set IVA: ${e.message}")
            result.error("SET_IVA_FAILED", e.message, null)
        }
    }

    fun setSmartRectFeatures(featuresJson: String, result: MethodChannel.Result) {
        Log.d("PlaybackCameraView", "🖼️ Setting smart rect features")

        try {
            mCameraP2P?.setSmartRectFeatures(featuresJson)
            result.success(mapOf("success" to true))
        } catch (e: Exception) {
            Log.e("PlaybackCameraView", "❌ Failed to set smart rect: ${e.message}")
            result.error("SET_SMART_RECT_FAILED", e.message, null)
        }
    }

    // ============= VIDEO RENDERING =============
    /**
     * Set device rendering features using Tuya's DecPostProcess API
     * JSON format follows Tuya documentation for video rendering
     */
    fun setDeviceFeatures(renderFeaturesJson: String, result: MethodChannel.Result) {
        Log.d("BaseCameraView", "🎨 Setting device rendering features: $renderFeaturesJson")

        try {
            // Validate JSON format before sending to SDK
            val json = org.json.JSONObject(renderFeaturesJson)
            Log.d("BaseCameraView", "✅ Valid JSON, applying to SDK")

            mCameraP2P?.setDeviceFeatures(renderFeaturesJson)
            result.success(mapOf("success" to true))
        } catch (e: org.json.JSONException) {
            Log.e("BaseCameraView", "❌ Invalid JSON format: ${e.message}")
            result.error("INVALID_JSON", "Invalid JSON format: ${e.message}", null)
        } catch (e: Exception) {
            Log.e("BaseCameraView", "❌ Failed to set device features: ${e.message}")
            result.error("SET_DEVICE_FEATURES_FAILED", e.message, null)
        }
    }

    /**
     * Apply video scaling for fullscreen using Tuya DecPostProcess API
     * This replaces MATCH_PARENT layout handling with SDK-level rendering control
     *
     * @param containerWidth Target container width
     * @param containerHeight Target container height
     * @param videoWidth Original video width (default 1920 for HD)
     * @param videoHeight Original video height (default 1080 for HD)
     * @param rotation Rotation angle: 0=0°, 1=90°, 2=180°, 3=270°
     * @param mirror Mirror mode: 0=none, 1=horizontal, 2=vertical
     */
    fun applyVideoScaling(
        containerWidth: Int,
        containerHeight: Int,
        videoWidth: Int = 1920,
        videoHeight: Int = 1080,
        rotation: Int = 0,
        mirror: Int = 0,
        result: MethodChannel.Result
    ) {
        Log.d("BaseCameraView", "📐 Applying video scaling: ${containerWidth}x${containerHeight}")
        Log.d("BaseCameraView", "   Original: ${videoWidth}x${videoHeight}, rotation=$rotation, mirror=$mirror")

        try {
            // Build Tuya DecPostProcess JSON according to documentation
            val videoArray = org.json.JSONArray().apply {
                put(org.json.JSONObject().apply {
                    put("restype", "4") // HD resolution type
                    put("oldres", "${videoWidth}*${videoHeight}")
                    put("newres", "${containerWidth}*${containerHeight}")
                })
            }

            val decPostProcess = org.json.JSONObject().apply {
                put("video", videoArray)
                put("mirror", mirror)
                put("rotation", rotation)
            }

            val features = org.json.JSONObject().apply {
                put("DecPostProcess", decPostProcess)
            }

            val jsonString = features.toString()
            Log.d("BaseCameraView", "📐 DecPostProcess JSON: $jsonString")

            mCameraP2P?.setDeviceFeatures(jsonString)

            result.success(mapOf(
                "success" to true,
                "containerWidth" to containerWidth,
                "containerHeight" to containerHeight,
                "appliedFeatures" to jsonString
            ))
        } catch (e: Exception) {
            Log.e("BaseCameraView", "❌ Failed to apply video scaling: ${e.message}")
            result.error("APPLY_SCALING_FAILED", e.message, null)
        }
    }


    // ============= AOV (Always On Video) =============
    fun checkAOVSupport(result: MethodChannel.Result) {
        try {
            val cameraInstance = ThingIPCSdk.getCameraInstance()
            val config = cameraInstance?.getCameraConfig(devId)

            // Check if device supports AOV (would need actual DP code check)
            // For now, return basic support info
            result.success(mapOf(
                "supportAOV" to false, // Would need actual DP check
                "message" to "AOV support check requires device DP verification"
            ))
        } catch (e: Exception) {
            Log.e("PlaybackCameraView", "❌ Failed to check AOV: ${e.message}")
            result.error("CHECK_AOV_FAILED", e.message, null)
        }
    }


    fun getMotionSensitivity(devId: String, result: MethodChannel.Result) {
        try {
            val dpHelper = ThingIPCSdk.createIPCDpHelper(devId)
            val dpCode = dpHelper.getDPCodeById("106")      // ← DP code cho MotionSensitivity
            val bean = ThingHomeSdk.getDataInstance().getDeviceBean(devId)
            val raw = bean?.dps?.get(dpCode) as? String     // enum dạng String
            val level = raw?.toIntOrNull() ?: 1
            result.success(level.coerceIn(0, 2))
        } catch (e: Exception) {
            result.error("GET_SENSITIVITY_FAILED", e.message, null)
        }
    }

    // Zoom state for pinch gesture
    private var currentZoom = 1.0f
    private val minZoom = 1.0f
    private val maxZoom = 4.0f

    // Scale gesture detector for pinch zoom
    private val scaleGestureDetector: android.view.ScaleGestureDetector by lazy {
        android.view.ScaleGestureDetector(context, object : android.view.ScaleGestureDetector.SimpleOnScaleGestureListener() {
            override fun onScale(detector: android.view.ScaleGestureDetector): Boolean {
                val scaleFactor = detector.scaleFactor
                currentZoom = (currentZoom * scaleFactor).coerceIn(minZoom, maxZoom)

                // Apply zoom to video view
                mVideoView.scaleX = currentZoom
                mVideoView.scaleY = currentZoom

                Log.d("BaseCameraView", "🔍 Pinch zoom: scale=$currentZoom")
                return true
            }

            override fun onScaleEnd(detector: android.view.ScaleGestureDetector) {
                Log.d("BaseCameraView", "🔍 Zoom ended at: $currentZoom")
            }
        })
    }

    // Container for video view + logo overlay
    private val containerView: android.widget.FrameLayout by lazy {
        android.widget.FrameLayout(context).apply {
            // ✅ OPTIMIZED: Enable hardware acceleration for smooth video rendering
            setLayerType(android.view.View.LAYER_TYPE_HARDWARE, null)
            clipChildren = false  // Prevent clipping during animations
            clipToPadding = false

            // Add camera view
            addView(mVideoView, android.widget.FrameLayout.LayoutParams(
                android.widget.FrameLayout.LayoutParams.MATCH_PARENT,
                android.widget.FrameLayout.LayoutParams.MATCH_PARENT
            ))

            // ✅ OPTIMIZED: Debounced layout listener to prevent jitter during resize
            var lastWidth = 0
            var lastHeight = 0
            var layoutUpdateRunnable: Runnable? = null
            val layoutHandler = android.os.Handler(android.os.Looper.getMainLooper())

            viewTreeObserver.addOnGlobalLayoutListener {
                // Only proceed if size actually changed
                if (width == lastWidth && height == lastHeight) return@addOnGlobalLayoutListener
                if (width <= 0 || height <= 0) return@addOnGlobalLayoutListener

                // Cancel pending update
                layoutUpdateRunnable?.let { layoutHandler.removeCallbacks(it) }

                // Debounce: wait 100ms before applying resize
                layoutUpdateRunnable = Runnable {
                    if (width != lastWidth || height != lastHeight) {
                        lastWidth = width
                        lastHeight = height

                        // Update mVideoView to fill container
                        mVideoView.layoutParams = android.widget.FrameLayout.LayoutParams(width, height)

                        // Also update the internal render view if accessible
                        try {
                            val renderView = mVideoView.createdView()
                            if (renderView is android.view.View) {
                                val params = renderView.layoutParams
                                if (params != null) {
                                    params.width = android.view.ViewGroup.LayoutParams.MATCH_PARENT
                                    params.height = android.view.ViewGroup.LayoutParams.MATCH_PARENT
                                    renderView.layoutParams = params
                                }
                            }
                        } catch (e: Exception) {
                            // Ignore if render view is not ready yet
                        }
                        Log.d("BaseCameraView", "📐 Video resized to ${width}x${height}")
                    }
                }
                layoutHandler.postDelayed(layoutUpdateRunnable!!, 100)
            }

            // Add logo overlay
            val logoView = android.widget.ImageView(context).apply {
                val logoResId = context.resources.getIdentifier("logo", "drawable", context.packageName)
                if (logoResId != 0) {
                    setImageResource(logoResId)
                }
                alpha = 0.5f
                scaleType = android.widget.ImageView.ScaleType.FIT_CENTER
            }
            val logoParams = android.widget.FrameLayout.LayoutParams(
                (100 * context.resources.displayMetrics.density).toInt(), // 100dp
                (50 * context.resources.displayMetrics.density).toInt()   // 50dp
            ).apply {
                gravity = android.view.Gravity.BOTTOM or android.view.Gravity.END
                marginEnd = (16 * context.resources.displayMetrics.density).toInt()
                bottomMargin = (16 * context.resources.displayMetrics.density).toInt()
            }

// if (showLogo) {
//     addView(logoView, logoParams)
// }

            // Handle touch events for zoom
            setOnTouchListener { _, event ->
                scaleGestureDetector.onTouchEvent(event)
                true
            }
        }
    }

    override fun getView(): View {
        Log.d("BaseCameraView", "✅ getView() called for devId=$devId")
        return containerView
    }

    override fun dispose() {
        Log.d("BaseCameraView", "🧹 dispose base camera view - START (devId=$devId)")

        // Reset connection flags immediately (non-blocking)
        isConnected = false
        hasConnected = false
        isPreviewReady = false
        pendingCalls.clear()

        // 🔥 FIX: Move blocking operations to background thread to prevent ANR
        val p2pRef = mCameraP2P
        val multiP2PMapCopy = multiCameraP2PMap.toMap()
        val listenerRef = if (::p2pListener.isInitialized) p2pListener else null

        // Clear references immediately
        mCameraP2P = null
        multiCameraP2PMap.clear()

        GlobalScope.launch(Dispatchers.IO) {
            try {
                // ✅ Clean up multi-camera P2P objects (if any)
                if (multiP2PMapCopy.isNotEmpty()) {
                    Log.d("BaseCameraView", "🧹 Cleaning up ${multiP2PMapCopy.size} multi-camera P2P objects")
                    for ((deviceId, p2p) in multiP2PMapCopy) {
                        try {
                            val cleanupLatch = java.util.concurrent.CountDownLatch(1)

                            withContext(Dispatchers.Main) {
                                // Stop preview
                                p2p.stopPreview(object : OperationDelegateCallBack {
                                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                                        Log.d("BaseCameraView", "✅ Preview stopped for $deviceId")
                                    }
                                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                                        Log.w("BaseCameraView", "⚠️ Stop preview failed for $deviceId: $errCode")
                                    }
                                })

                                // Unregister listener
                                listenerRef?.let { p2p.removeOnP2PCameraListener(it) }

                                // Disconnect
                                p2p.disconnect(object : OperationDelegateCallBack {
                                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                                        Log.d("BaseCameraView", "✅ Disconnected P2P for $deviceId")
                                        cleanupLatch.countDown()
                                    }
                                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                                        Log.w("BaseCameraView", "⚠️ Disconnect failed for $deviceId: $errCode")
                                        cleanupLatch.countDown()
                                    }
                                })
                            }

                            // 🔥 FIX: Reduced timeout to 500ms
                            cleanupLatch.await(500, java.util.concurrent.TimeUnit.MILLISECONDS)

                            // Destroy P2P
                            p2p.destroyP2P()

                        } catch (e: Exception) {
                            Log.e("BaseCameraView", "❌ Error cleaning up multi-camera $deviceId: ${e.message}")
                        }
                    }
                    Log.d("BaseCameraView", "✅ Multi-camera P2P objects cleared")
                }

                // ✅ Clean up single camera P2P
                if (p2pRef != null) {
                    Log.d("BaseCameraView", "🧹 Cleaning up single camera P2P")

                    val disconnectLatch = java.util.concurrent.CountDownLatch(1)

                    withContext(Dispatchers.Main) {
                        // Stop preview first
                        try {
                            p2pRef.stopPreview(object : OperationDelegateCallBack {
                                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                                    Log.d("BaseCameraView", "✅ Preview stopped")
                                }
                                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                                    Log.w("BaseCameraView", "⚠️ Stop preview failed: $errCode")
                                }
                            })
                        } catch (e: Exception) {
                            Log.w("BaseCameraView", "⚠️ Stop preview exception: ${e.message}")
                        }

                        // Unregister P2P listener
                        try {
                            listenerRef?.let { p2pRef.removeOnP2PCameraListener(it) }
                            Log.d("BaseCameraView", "✅ P2P listener unregistered")
                        } catch (e: Exception) {
                            Log.w("BaseCameraView", "⚠️ Remove listener exception: ${e.message}")
                        }

                        // Disconnect P2P
                        try {
                            p2pRef.disconnect(object : OperationDelegateCallBack {
                                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                                    Log.d("BaseCameraView", "✅ P2P disconnected successfully")
                                    disconnectLatch.countDown()
                                }
                                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                                    Log.w("BaseCameraView", "⚠️ P2P disconnect failed: $errCode (continuing anyway)")
                                    disconnectLatch.countDown()
                                }
                            })
                        } catch (e: Exception) {
                            Log.w("BaseCameraView", "⚠️ Disconnect exception: ${e.message}")
                            disconnectLatch.countDown()
                        }
                    }

                    // 🔥 FIX: Reduced timeout to 500ms to speed up cleanup
                    try {
                        val disconnected = disconnectLatch.await(500, java.util.concurrent.TimeUnit.MILLISECONDS)
                        if (!disconnected) {
                            Log.w("BaseCameraView", "⚠️ Disconnect timeout after 500ms (forcing cleanup)")
                        }
                    } catch (e: InterruptedException) {
                        Log.w("BaseCameraView", "⚠️ Interrupted while waiting for disconnect")
                    }

                    // Destroy P2P object
                    try {
                        p2pRef.destroyP2P()
                        Log.d("BaseCameraView", "✅ P2P object destroyed")
                    } catch (e: Exception) {
                        Log.w("BaseCameraView", "⚠️ Destroy P2P exception: ${e.message}")
                    }
                }

                Log.d("BaseCameraView", "✅ Background cleanup completed")

            } catch (t: Throwable) {
                Log.e("BaseCameraView", "❌ Background cleanup error: ${t.message}", t)
            }
        }

        Log.d("BaseCameraView", "✅ dispose base camera view - COMPLETED (cleanup running in background)")
    }
}
