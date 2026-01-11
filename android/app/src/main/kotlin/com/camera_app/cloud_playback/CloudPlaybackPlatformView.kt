package com.camera_app.cloud_playback

import android.content.Context
import android.view.View
import android.widget.FrameLayout
import io.flutter.plugin.platform.PlatformView

/**
 * Đây là "playback component view" để truyền vào generateCloudCameraView(...)
 * Nó phải implement IRegistorIOTCListener (thường SDK view có sẵn sẽ implement)
 */
class CloudRenderPlatformView(
    context: Context,
    private val renderView: View
) : PlatformView {

    private val container = FrameLayout(context).apply {
        addView(
            renderView,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
        )
    }

    override fun getView(): View = container
    override fun dispose() {}
}