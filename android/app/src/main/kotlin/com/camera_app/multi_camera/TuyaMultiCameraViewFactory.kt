package com.camera_app.multi_camera

import android.content.Context
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

/**
 * Factory for creating TuyaMultiCameraView platform views
 * Each view represents a single camera stream in multi-camera mode
 */
class TuyaMultiCameraViewFactory(
    private val messenger: BinaryMessenger
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    
    companion object {
        private const val TAG = "TuyaMultiCameraViewFactory"
    }
    
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        Log.d(TAG, "🏭 Creating TuyaMultiCameraView with viewId=$viewId, args=$args")
        
        @Suppress("UNCHECKED_CAST")
        val creationParams = args as? Map<String, Any>
        
        return TuyaMultiCameraView(context, messenger, viewId, creationParams)
    }
}
