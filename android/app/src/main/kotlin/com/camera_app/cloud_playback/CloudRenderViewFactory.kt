package com.camera_app.cloud_playback

import android.content.Context
import android.util.Log
import android.view.View
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

class CloudRenderViewFactory : PlatformViewFactory(StandardMessageCodec.INSTANCE) {

    companion object { private const val TAG = "CloudRenderViewFactory" }

    // giữ reference để plugin lấy renderView bind vào cloudCamera
    var lastRenderView: View? = null

    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        val renderView = CloudRenderViewProvider.create(context)
        lastRenderView = renderView
        Log.d(TAG, "✅ Cloud render view created: ${renderView.javaClass.name}")
        return CloudRenderPlatformView(context, renderView)
    }
}