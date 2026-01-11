package com.camera_app.presentation

import android.util.Log
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.android.camera.sdk.api.IThingCameraMessage

object TuyaMsgCenter {
    private var cameraMessage: IThingCameraMessage? = null

    fun ensureReady(): Boolean {
        return try {
            if (cameraMessage == null) {
                val msg = ThingIPCSdk.getMessage()
                cameraMessage = msg?.createCameraMessage()
                Log.d("TuyaMsgCenter", "✅ cameraMessage created: ${cameraMessage != null}")
            }
            cameraMessage != null
        } catch (t: Throwable) {
            Log.e("TuyaMsgCenter", "❌ ensureReady failed", t)
            false
        }
    }

    fun destroy() {
        try { cameraMessage?.destroy() } catch (_: Throwable) {}
        cameraMessage = null
    }
}