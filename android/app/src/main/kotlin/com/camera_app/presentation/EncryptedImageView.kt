package com.camera_app.presentation

import android.content.Context
import android.net.Uri
import android.util.Log
import android.widget.FrameLayout
import com.facebook.drawee.backends.pipeline.Fresco
import com.facebook.drawee.controller.AbstractDraweeController
import com.facebook.drawee.interfaces.DraweeController
import com.facebook.drawee.view.SimpleDraweeView
import com.facebook.imagepipeline.common.RotationOptions
import com.facebook.imagepipeline.request.ImageRequestBuilder
import com.thingclips.imagepipeline.okhttp3.DecryptImageRequest


import io.flutter.plugin.platform.PlatformView
import java.nio.charset.Charset

class EncryptedImagePlatformView(
    context: Context,
    creationParams: Map<String, Any>?
) : PlatformView {

    private val container: FrameLayout = FrameLayout(context)
    private val draweeView: SimpleDraweeView = SimpleDraweeView(context)

    init {
        container.addView(draweeView)
        applyArgs(creationParams)
    }

    override fun getView() = container

    override fun dispose() {
        draweeView.controller = null
    }

    private fun applyArgs(params: Map<String, Any>?) {
        val url = params?.get("url") as? String
        val key = params?.get("key") as? String

        if (url.isNullOrEmpty()) {
            Log.e("EncryptedImageView", "❌ URL rỗng")
            return
        }

        if (!key.isNullOrEmpty()) {
            try {
                val builder = ImageRequestBuilder.newBuilderWithSource(Uri.parse(url))
                    .setRotationOptions(RotationOptions.autoRotateAtRenderTime())
                    .disableDiskCache()

                val imageRequest = DecryptImageRequest(
                    builder,
                    "AES",
                    "AES/CBC/PKCS5Padding",
                    key.toByteArray(Charset.forName("UTF-8"))
                )

                val controller: DraweeController = Fresco.newDraweeControllerBuilder()
                    .setImageRequest(imageRequest)
                    .setOldController(draweeView.controller)
                    .build()

                draweeView.controller = controller
            } catch (e: Exception) {
                Log.e("EncryptedImageView", "❌ Error decrypting: ${e.message}")
            }
        } else {
            // ảnh thường
            draweeView.setImageURI(url)
        }
    }
}