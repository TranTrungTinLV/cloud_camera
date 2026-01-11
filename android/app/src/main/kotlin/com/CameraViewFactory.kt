package com.camera_app.presentation

import android.content.Context
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.platform.PlatformView

object CameraViewFactory {

    fun createCameraView(
        context: Context,
        messenger: BinaryMessenger,
        id: Int,
        creationParams: Map<String, Any>?
    ): PlatformView {
        val mode = creationParams?.get("mode") as? String ?: "live"

        return when (mode) {
            "live" -> {
                Log.d("CameraViewFactory", "🎥 Creating LIVE camera view")
                LiveCameraPlatformView(context, messenger, id, creationParams)
            }
            "playback" -> {
                Log.d("CameraViewFactory", "📼 Creating PLAYBACK camera view")
                PlaybackCameraPlatformView(context, messenger, id, creationParams)
            }
            else -> {
                Log.w("CameraViewFactory", "⚠️ Unknown mode '$mode', defaulting to LIVE")
                LiveCameraPlatformView(context, messenger, id, creationParams)
            }
        }
    }
}