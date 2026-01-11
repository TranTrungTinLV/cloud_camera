package com.camera_app.cloud_playback

import android.util.Log
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.camera.ipccamerasdk.cloud.IThingCloudCamera
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/**
 * Singleton manager for shared cloud camera instance
 * Ensures Plugin and View use the same cloud camera for proper video rendering
 */
object CloudCameraManager {
    private const val TAG = "CloudCameraManager"

    private var _cloudCamera: IThingCloudCamera? = null
    private var _currentDevId: String? = null
    private var _isInitialized = false
    private var _isViewBound = false

    // Latch to wait for view binding completion
    private var viewBoundLatch: CountDownLatch? = null

    val cloudCamera: IThingCloudCamera?
        get() = _cloudCamera

    val currentDevId: String?
        get() = _currentDevId

    val isInitialized: Boolean
        get() = _isInitialized

    val isViewBound: Boolean
        get() = _isViewBound

    /**
     * Get or create cloud camera instance
     * Creates new instance only if needed
     */
    @Synchronized
    fun getOrCreateCloudCamera(): IThingCloudCamera? {
        if (_cloudCamera == null) {
            val cloud = ThingIPCSdk.getCloud()
            _cloudCamera = cloud?.createCloudCamera()
            // Reset view bound state when creating new camera
            _isViewBound = false
            viewBoundLatch = CountDownLatch(1)
            Log.d(TAG, "🌩 Cloud camera instance created")
        }
        return _cloudCamera
    }

    /**
     * Mark cloud camera as initialized with device
     */
    @Synchronized
    fun markInitialized(devId: String) {
        _currentDevId = devId
        _isInitialized = true
        Log.d(TAG, "✅ Cloud camera initialized for device: $devId")
    }

    /**
     * Mark video view as bound - called after generateCloudCameraView completes
     */
    @Synchronized
    fun markViewBound() {
        _isViewBound = true
        viewBoundLatch?.countDown()
        Log.d(TAG, "✅ Cloud camera video view bound")
    }

    /**
     * Wait for video view to be bound before allowing playback
     * Returns true if view is bound, false if timeout
     */
    fun waitForViewBound(timeoutMs: Long = 5000): Boolean {
        if (_isViewBound) return true

        return try {
            val result = viewBoundLatch?.await(timeoutMs, TimeUnit.MILLISECONDS) ?: false
            Log.d(TAG, "⏳ Wait for view bound result: $result")
            result
        } catch (e: InterruptedException) {
            Log.e(TAG, "❌ waitForViewBound interrupted")
            false
        }
    }

    /**
     * Reset state for re-entry without destroying cloud camera
     * Called when exiting playback screen but keeping camera instance
     */
    @Synchronized
    fun resetForReentry() {
        _isInitialized = false
        _isViewBound = false
        viewBoundLatch = CountDownLatch(1)
        Log.d(TAG, "♻️ Cloud camera state reset for re-entry")
    }

    /**
     * Destroy cloud camera and reset state
     */
    @Synchronized
    fun destroy() {
        try {
            _cloudCamera?.removeOnP2PCameraListener()
            _cloudCamera?.deinitCloudCamera()
            _cloudCamera?.destroy()
        } catch (e: Exception) {
            Log.e(TAG, "❌ Destroy error: ${e.message}")
        }
        _cloudCamera = null
        _currentDevId = null
        _isInitialized = false
        _isViewBound = false
        viewBoundLatch = null
        Log.d(TAG, "🗑 Cloud camera destroyed")
    }
}
