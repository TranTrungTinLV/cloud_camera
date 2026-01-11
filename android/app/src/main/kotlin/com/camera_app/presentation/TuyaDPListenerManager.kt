package com.camera_app.presentation

import android.util.Log
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.android.camera.sdk.api.IThingIPCDpHelper
import com.thingclips.smart.android.camera.sdk.callback.OnDeviceChangedListener
import io.flutter.plugin.common.EventChannel

object TuyaDPListenerManager {
    private val registered = mutableMapOf<String, IThingIPCDpHelper>()

    fun registerListener(devId: String, watchDpCode: String = "105") {
        if (registered.containsKey(devId)) return

        val dpHelper = ThingIPCSdk.createIPCDpHelper(devId)

        dpHelper.addDevListener(object : OnDeviceChangedListener {
            override fun onDeviceDpUpdate(dpCode: String) {
                if (dpCode == watchDpCode) {
                    val value = dpHelper.getCurrentValue(dpCode, Boolean::class.java)
                    Log.d("TuyaPrivateMode", "🔥 DP $dpCode changed → $value")

                    EventChannelHandler.send("private_mode_changed", mapOf(
                        "devId" to devId,
                        "dpCode" to dpCode,
                        "isPrivate" to (value ?: false)  // 🔥 Key CHUẨN để Flutter nhận
                    ))
                }
            }

            override fun onDeviceRemoved() {}
            override fun onDeviceStatusChanged(online: Boolean) {}
            override fun onDeviceNetworkStatusChanged(status: Boolean) {}
            override fun onDeviceInfoUpdate() {}
        })

        // ✅ Lưu lại để tránh bị GC
        registered[devId] = dpHelper

        Log.d("TuyaPrivateMode", "🟢 Listener registered for $devId")
    }
}


object EventChannelHandler {
    var eventSink: EventChannel.EventSink? = null

    fun send(event: String, data: Map<String, Any?>) {
        eventSink?.success(
            mapOf("event" to event) + data  // ✅ gộp trực tiếp thay vì nested "data"
        )
    }
}