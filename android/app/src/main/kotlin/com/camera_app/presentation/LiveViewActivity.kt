package com.camera_app.presentation

import android.content.Context
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.platform.PlatformView

  class TuyaCameraPlatformView(
    context: Context,
    messenger: BinaryMessenger,
    val id: Int,
    creationParams: Map<String, Any>?
) : PlatformView {

    private val cameraView: PlatformView = CameraViewFactory.createCameraView(
        context, messenger, id, creationParams
    )

    override fun getView() = cameraView.getView()

      override fun dispose() {
        Log.d("TuyaCameraPlatformView", "🧹 dispose TuyaCameraPlatformView")
        cameraView.dispose()
    }
}
