package com.camera_app
import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import android.util.Log
import android.webkit.WebView
import com.camera_app.data.datasource.BizBundleFamilyServiceImpl
import com.camera_app.utils.FrescoManager
import com.facebook.drawee.backends.pipeline.Fresco
import com.thingclips.smart.api.service.RouteEventListener
import com.thingclips.smart.api.service.ServiceEventListener
import com.thingclips.smart.bizbundle.initializer.BizBundleInitializer
import com.thingclips.smart.commonbiz.bizbundle.family.api.AbsBizBundleFamilyService
import com.facebook.soloader.SoLoader
import com.thingclips.smart.home.sdk.ThingHomeSdk
import dagger.hilt.android.HiltAndroidApp
import com.thingclips.smart.statapi.StatService
import androidx.core.net.toUri


class MyApplication : Application() {
    override fun onCreate() {
        SoLoader.init(this, false)
        FrescoManager.initFresco(this)
        super.onCreate()
        Fresco.initialize(this)
        // Khởi tạo SDK
        ThingHomeSdk.init(this, "appId", "appSecret")
        createTuyaNotificationChannels()

        BizBundleInitializer.init(this,
            RouteEventListener { errorCode, urlBuilder ->
                Log.e("BizBundle", "Route not implemented: ${urlBuilder.target}")
            },
            ServiceEventListener { serviceName ->
                Log.e("BizBundle", "Service not implemented: $serviceName")
            })

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            val processName = getProcessName()
            if (applicationContext.packageName != processName) {
                WebView.setDataDirectorySuffix(processName)
            }
        }
        // Bật chế độ log để kiểm tra debug
        ThingHomeSdk.setDebugMode(true)


        try {
            val userInstance = ThingHomeSdk.getUserInstance()
            Log.d("SDK_INIT_CHECK", "✅ SDK đã init thành công, userInstance: $userInstance")
        } catch (e: Exception) {
            Log.e("SDK_INIT_CHECK", "❌ SDK chưa init hoặc init thất bại! ${e.message}")
        }
        BizBundleInitializer.registerService(AbsBizBundleFamilyService::class.java,
            BizBundleFamilyServiceImpl()
        )


        ThingHomeSdk.setDebugMode(true)
    }

    private fun createTuyaNotificationChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return

        val manager = getSystemService(NotificationManager::class.java) ?: return

        val soundUri = "android.resource://$packageName/raw/tuya_alert".toUri()

        val audioAttr = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_NOTIFICATION)
            .build()

        val channels = listOf(
            "tuya_common" to "Common notifications",
            "tuya_shortbell" to "Short alerts",
            "tuya_longbell" to "Long alerts",
            "tuya_doorbell" to "Doorbell alerts",
            "tuya_warnbell" to "Warning alerts",
        )

        channels.forEach { (id, name) ->
            val channel = NotificationChannel(
                id,
                name,
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Tuya push channel"
                setSound(soundUri, audioAttr)
                enableVibration(true)
            }
            manager.createNotificationChannel(channel)
        }
    }
}
