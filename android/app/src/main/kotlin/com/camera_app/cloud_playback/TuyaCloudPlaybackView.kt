package com.camera_app.cloud_playback

import android.content.Context
import android.util.Log
import android.view.View
import android.widget.FrameLayout
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.AbsP2pCameraListener
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.IRegistorIOTCListener
import com.thingclips.smart.camera.ipccamerasdk.cloud.IThingCloudCamera
import com.thingclips.smart.camera.middleware.widget.ThingCameraView
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView

/**
 * TuyaCloudPlaybackView - Simplified to match iOS pattern
 *
 * iOS approach:
 *   let manager = cloudService.getOrCreateCloudManager(deviceId: deviceId)
 *   if let view = manager?.videoView() {
 *       containerView.addSubview(view)
 *   }
 *
 * Android equivalent:
 *   - Get shared cloudCamera from CloudCameraManager
 *   - Setup ThingCameraView and bind to cloudCamera
 *   - That's it!
 */
class TuyaCloudPlaybackView(
    private val context: Context,
    private val viewId: Int,
    private val messenger: BinaryMessenger,
    private val creationParams: Map<String, Any>?
) : PlatformView, MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val TAG = "CloudPlaybackView"

    // Container for video view
    private val container: FrameLayout = FrameLayout(context).apply {
        layoutParams = FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.MATCH_PARENT
        )
        setBackgroundColor(android.graphics.Color.BLACK)
    }

    // Video view component - optimized for smooth resize like iOS
    private val mVideoView: ThingCameraView = ThingCameraView(context).apply {
        layoutParams = FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.MATCH_PARENT
        )
        // Enable hardware acceleration for smoother transitions
        setLayerType(android.view.View.LAYER_TYPE_HARDWARE, null)
    }
    // Cloud camera instance (shared with Plugin)
    private var cloudCamera: IThingCloudCamera? = null
    private var currentDevId: String? = null
    private var isViewBound = false

    // Channels
    private val methodChannel = MethodChannel(messenger, "tuya_cloud_playback_view_$viewId")
    private val eventChannel = EventChannel(messenger, "tuya_cloud_playback_view_events_$viewId")
    private var eventSink: EventChannel.EventSink? = null

    init {
        container.addView(mVideoView)
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)

        // Extract deviceId from creation params (match iOS: "deviceId")
        val devId = creationParams?.get("deviceId") as? String
            ?: creationParams?.get("devId") as? String

        if (devId != null) {
            currentDevId = devId
            // Setup video view like iOS does
            setupVideoView(devId)
        } else {
            Log.e(TAG, "❌ No deviceId in creation params!")
        }

        Log.d(TAG, "🎬 TuyaCloudPlaybackView created (viewId: $viewId)")
    }

    /**
     * Setup video view - Match iOS pattern:
     *   manager.videoView() + addSubview
     *
     * Android equivalent:
     *   1. Get cloudCamera from CloudCameraManager
     *   2. createCloudDevice if not already done
     *   3. Bind mVideoView to cloudCamera via generateCloudCameraView
     */
    private fun setupVideoView(devId: String) {
        Log.d(TAG, "📹 Setting up video view for $devId")

        // Get or create shared cloud camera (like iOS cloudService.getOrCreateCloudManager)
        cloudCamera = CloudCameraManager.getOrCreateCloudCamera()
        if (cloudCamera == null) {
            Log.e(TAG, "❌ Failed to get cloud camera")
            return
        }

        // Create cloud device if not already done by Plugin
        val cachePath = context.cacheDir.absolutePath
        if (!CloudCameraManager.isInitialized || CloudCameraManager.currentDevId != devId) {
            Log.d(TAG, "📦 Creating cloud device for $devId")
            cloudCamera?.createCloudDevice(cachePath, devId)
            CloudCameraManager.markInitialized(devId)
        }

        // Register P2P listener for video frames
        cloudCamera?.registorOnP2PCameraListener(object : AbsP2pCameraListener() {
            override fun onSessionStatusChanged(camera: Any?, sessionId: Int, sessionStatus: Int) {
                super.onSessionStatusChanged(camera, sessionId, sessionStatus)
                Log.d(TAG, "📡 Session status: $sessionStatus")
            }
        })

        // 🔥 CRITICAL: Bind video view to cloud camera
        // This is like iOS's manager.videoView()
        mVideoView.setViewCallback(object : com.thingclips.smart.camera.middleware.widget.AbsVideoViewCallback() {
            override fun onCreated(view: Any) {
                super.onCreated(view)
                Log.d(TAG, "📹 Video view created, binding to cloud camera")

                // Generate cloud camera view with the internal view
                cloudCamera?.generateCloudCameraView(view as IRegistorIOTCListener)

                // Mark as bound
                isViewBound = true
                CloudCameraManager.markViewBound()

                Log.d(TAG, "✅ Cloud video view bound for $devId")
                sendEvent("initialized", mapOf("deviceId" to devId, "success" to true))
            }
        })

        // Trigger view creation
        mVideoView.createVideoView(devId)

        Log.d(TAG, "✅ Video view setup initiated for $devId")
    }

    override fun getView(): View = container

    override fun dispose() {
        Log.d(TAG, "🗑️ Disposing view for $currentDevId")
        eventSink = null
        isViewBound = false
        // Note: Don't destroy cloud camera here as it's shared with Plugin
    }

    // Method Channel Handler
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "refreshView" -> {
                currentDevId?.let { setupVideoView(it) }
                result.success(mapOf("success" to true))
            }
            "setFrame" -> {
                // Frame is managed by Flutter layout
                result.success(mapOf("success" to true))
            }
            else -> result.notImplemented()
        }
    }

    // Event Channel Handler
    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    private fun sendEvent(event: String, data: Map<String, Any?>?) {
        eventSink?.success(mapOf("event" to event, "data" to data))
    }
}
