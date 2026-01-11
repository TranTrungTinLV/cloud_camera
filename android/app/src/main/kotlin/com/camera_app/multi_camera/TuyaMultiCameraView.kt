package com.camera_app.multi_camera

import android.content.Context
import android.util.Log
import android.view.View
import android.widget.FrameLayout
import com.thingclips.smart.camera.middleware.widget.AbsVideoViewCallback
import com.thingclips.smart.camera.middleware.widget.ThingCameraView
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.platform.PlatformView

/**
 * Platform View for displaying a single camera stream in multi-camera mode
 * Each instance manages its own ThingCameraView and connects to the shared
 * MultiCameraInstance via TuyaMultiCameraManager
 */
class TuyaMultiCameraView(
    private val context: Context,
    private val messenger: BinaryMessenger,
    private val viewId: Int,
    private val creationParams: Map<String, Any>?
) : PlatformView {

    companion object {
        private const val TAG = "TuyaMultiCameraView"
    }

    private val containerView: FrameLayout
    private val cameraView: ThingCameraView
    private val deviceId: String
    private var cameraInstance: MultiCameraInstance? = null
    private var isViewCreated = false

    // Multi-lens parameters
    private val isMultiLens: Boolean
    private val lensIndex: Int  // channel/index from split_info (1, 2, 3, etc.)
    private val lensType: Int   // type from split_info (1=PTZ, 2=Bullet, etc.)
    private val viewIndex: Int  // UI view index (0, 1, 2, etc.)
    private val totalLens: Int  // 🔧 FIX: Total lens count from Flutter

    init {
        // Support both 'deviceId' and 'devId' keys for compatibility
        deviceId = (creationParams?.get("deviceId") as? String)
            ?: (creationParams?.get("devId") as? String)
            ?: ""
        val width = creationParams?.get("width") as? Int ?: 0
        val height = creationParams?.get("height") as? Int ?: 0
        val isLandscape = creationParams?.get("isLandscape") as? Boolean ?: false

        // Multi-lens parameters - use values from Flutter
        isMultiLens = creationParams?.get("isMultiLens") as? Boolean ?: false
        lensIndex = (creationParams?.get("channel") as? Number)?.toInt() ?: 1
        lensType = (creationParams?.get("lensType") as? Number)?.toInt() ?: -1
        viewIndex = (creationParams?.get("viewIndex") as? Number)?.toInt() ?: 0

        // 🔧 FIX: Get totalLens from Flutter params for consistency
        totalLens = (creationParams?.get("totalLens") as? Number)?.toInt() ?: 1

        Log.d(TAG, "🎬 Init TuyaMultiCameraView: deviceId=$deviceId, size=${width}x${height}, landscape=$isLandscape")
        if (isMultiLens) {
            Log.d(TAG, "   ├── isMultiLens: $isMultiLens")
            Log.d(TAG, "   ├── lensIndex: $lensIndex")
            Log.d(TAG, "   ├── lensType: $lensType")
            Log.d(TAG, "   ├── totalLens: $totalLens")
            Log.d(TAG, "   └── viewIndex: $viewIndex")
        }

        // Create container view
        containerView = FrameLayout(context).apply {
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
            setBackgroundColor(android.graphics.Color.BLACK)
            clipChildren = true
            clipToPadding = true
        }

        // Create ThingCameraView
        cameraView = ThingCameraView(context).apply {
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
        }

        containerView.addView(cameraView)

        // ✅ FIX: Add layout listener like iOS onLayoutSubviews
        // This updates video frame when container size changes (fullscreen, rotation, etc.)
        containerView.viewTreeObserver.addOnGlobalLayoutListener {
            cameraInstance?.updateVideoViewFrame(lensIndex)
        }

        // Setup camera
        setupCamera()
    }

    private fun setupCamera() {
        if (deviceId.isEmpty()) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] DeviceId is empty, cannot setup camera")
            return
        }

        Log.i(TAG, "🎥 [LIVE_STREAMING] [$deviceId] Setting up camera view...")
        if (isMultiLens) {
            Log.d(TAG, "   ├── MODE: Multi-lens (index=$lensIndex, type=$lensType)")
        } else {
            Log.d(TAG, "   ├── MODE: Single-lens")
        }

        // Get or create camera instance from manager
        cameraInstance = TuyaMultiCameraManager.getOrCreateCamera(deviceId, context)

        Log.d(TAG, "   ├── cameraInstance created: ${cameraInstance != null}")
        Log.d(TAG, "   ├── isConnected: ${cameraInstance?.isConnected}")
        Log.d(TAG, "   └── isPreviewing: ${cameraInstance?.isPreviewing}")

        // For multi-lens mode, set up the instance with totalLens from Flutter
        if (isMultiLens) {
            // ✅ Validate with SDK that device actually supports multi-lens
            val sdkSupportsMultiLens = com.camera_app.utils.VideoSplitUtils.isSupportVideoSegmentation(deviceId)
            if (!sdkSupportsMultiLens) {
                Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Flutter says multi-lens but SDK says not supported!")
            }
            cameraInstance?.setMultiLensMode(totalLens)
            Log.d(TAG, "   └── setMultiLensMode($totalLens) called (SDK validated: $sdkSupportsMultiLens)")
        }

        // Set video view callback
        cameraView.setViewCallback(object : AbsVideoViewCallback() {
            override fun onCreated(view: Any?) {
                super.onCreated(view)
                Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] Video view callback onCreated (lens=$lensIndex)")
                isViewCreated = true

                // Attach video view to camera instance
                cameraInstance?.let { instance ->
                    Log.d(TAG, "   ├── Attaching video view...")
                    Log.d(TAG, "   ├── isConnected before attach: ${instance.isConnected}")
                    Log.d(TAG, "   └── isPreviewing before attach: ${instance.isPreviewing}")

                    if (isMultiLens) {
                        // For multi-lens, use index-based attachment
                        instance.attachVideoViewWithIndex(cameraView, lensIndex, lensType)
                    } else {
                        // For single-lens, use standard attachment
                        instance.attachVideoView(cameraView)
                    }

                    // Generate camera view for rendering
                    instance.cameraP2P?.generateCameraView(view)

                    Log.i(TAG, "🎥 [LIVE_STREAMING] [$deviceId] Video view attached (lens=$lensIndex)")
                    Log.d(TAG, "   ├── isConnected after attach: ${instance.isConnected}")
                    Log.d(TAG, "   └── isPreviewing after attach: ${instance.isPreviewing}")

                    // For single-lens mode, auto-start preview if connected
                    // For multi-lens mode, preview is started automatically when all views are registered
                    if (!isMultiLens && instance.isConnected && !instance.isPreviewing) {
                        Log.i(TAG, "▶️ [LIVE_STREAMING] [$deviceId] Auto-starting preview (single-lens, connected)")
                        instance.startPreview()
                    }
                }
            }
        })

        // Create video view
        cameraView.createVideoView(deviceId)

        Log.i(TAG, "✅ [LIVE_STREAMING] [$deviceId] Camera view setup complete, waiting for onCreated callback...")
    }

    /**
     * Get total lens count for multi-lens cameras
     * Returns 2 as default for dual-lens cameras
     */
    private fun getTotalLensCount(): Int {
        // Try to get from camera config
        try {
            val cameraInstance = com.thingclips.smart.android.camera.sdk.ThingIPCSdk.getCameraInstance()
            val config = cameraInstance?.getCameraConfig(deviceId)
            val model = config?.cameraVideoSegmentationModel
            if (model != null && model.total_split_num > 0) {
                return model.total_split_num
            }
        } catch (e: Exception) {
            Log.w(TAG, "⚠️ [LIVE_STREAMING] [$deviceId] Could not get lens count: ${e.message}")
        }
        return 2 // Default to dual-lens
    }

    override fun getView(): View {
        return containerView
    }

    override fun onFlutterViewAttached(flutterView: View) {
        Log.i(TAG, "📎 [LIVE_STREAMING] [$deviceId] Flutter view attached")

        // Resume preview when view is attached
        cameraInstance?.let { instance ->
            Log.d(TAG, "   ├── isConnected: ${instance.isConnected}")
            Log.d(TAG, "   ├── isPreviewing: ${instance.isPreviewing}")
            Log.d(TAG, "   └── isViewCreated: $isViewCreated")

            if (instance.isConnected && !instance.isPreviewing) {
                Log.i(TAG, "▶️ [LIVE_STREAMING] [$deviceId] Auto-resuming preview on view attach")
                instance.resumePreview()
            }
        }
    }

    override fun onFlutterViewDetached() {
        Log.i(TAG, "📎 [LIVE_STREAMING] [$deviceId] Flutter view detached")

        // Stop preview when view is detached (visibility handling)
        cameraInstance?.let { instance ->
            Log.d(TAG, "   ├── isConnected: ${instance.isConnected}")
            Log.d(TAG, "   └── isPreviewing: ${instance.isPreviewing}")

            if (instance.isPreviewing) {
                Log.i(TAG, "⏹️ [LIVE_STREAMING] [$deviceId] Stopping preview on view detach")
                instance.stopPreview()
            }
        }
    }

    override fun dispose() {
        Log.i(TAG, "🧹 [LIVE_STREAMING] [$deviceId] Disposing TuyaMultiCameraView")
        Log.d(TAG, "   ├── isViewCreated: $isViewCreated")
        Log.d(TAG, "   └── cameraInstance: ${cameraInstance != null}")

        // Note: We don't disconnect the camera instance here because
        // multiple views might share the same camera instance
        // The camera instance is managed by TuyaMultiCameraManager

        cameraInstance = null
        isViewCreated = false
    }
}
