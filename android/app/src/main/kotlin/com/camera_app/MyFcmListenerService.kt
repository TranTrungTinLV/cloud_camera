package com.camera_app

import android.annotation.SuppressLint
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent

import android.media.AudioAttributes
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.core.app.NotificationCompat
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.home.sdk.ThingHomeSdk
import com.thingclips.smart.sdk.api.IResultCallback

@SuppressLint("MissingFirebaseInstanceTokenRefresh")
class MyFcmListenerService : FirebaseMessagingService() {

    companion object {
        const val TAG = "MyFcmListenerService"

    }

    override fun onMessageReceived(message: RemoteMessage) {
        Log.d(TAG, "🔔 FCM message received: ${message.data}")

        val data = message.data

        // Check if this is a doorbell call notification
        if (isDoorbellMessage(data)) {
            handleDoorbellPush(data)
        } else {
            // Handle other push notifications
            Log.d(TAG, "Non-doorbell push: $data")
        }
    }

    /**
     * Check if push message is a doorbell call
     */
    private fun isDoorbellMessage(data: Map<String, String>): Boolean {
        val type = data["type"] ?: data["msgType"] ?: ""
        return type.contains("doorbell", ignoreCase = true) ||
               type.contains("ac_doorbell", ignoreCase = true) ||
               (data.containsKey("msgId") && data.containsKey("devId"))
    }

    /**
     * Handle doorbell push notification
     */
    private fun handleDoorbellPush(data: Map<String, String>) {
        Log.d(TAG, "🔔 Handling doorbell push: $data")

        val deviceId = data["devId"] ?: data["deviceId"] ?: return
        val messageType = data["type"] ?: data["msgType"] ?: "ac_doorbell"
        val messageId = data["msgId"] ?: data["messageId"] ?: return
        val startTime = data["time"]?.toLongOrNull() ?: (System.currentTimeMillis() / 1000)
        val cid = data["cid"]

        // Get device name from push data or use default
        val deviceName = data["deviceName"] ?: data["devName"] ?: "Doorbell"

        Log.d(TAG, "🔔 Doorbell push parsed: deviceId=$deviceId, msgId=$messageId, type=$messageType")

        // NOTE: Don't show custom notification - Tuya SDK's generateCallModel() shows its own call-style notification
        // showDoorbellNotification(deviceId, messageId, deviceName)

        // 🔔 Call Tuya SDK on main thread with retry logic
        Handler(Looper.getMainLooper()).post {
            generateCallModelWithRetry(deviceId, messageType, messageId, startTime, cid, retryCount = 0)
        }
    }

    /**
     * Try to generate call model with retry logic
     * Sometimes SDK isn't ready on first push when app was killed
     */
    private fun generateCallModelWithRetry(
        deviceId: String,
        messageType: String,
        messageId: String,
        startTime: Long,
        cid: String?,
        retryCount: Int
    ) {
        val maxRetries = 3
        val retryDelayMs = 1000L

        try {
            val doorBellInstance = ThingIPCSdk.getDoorbell()?.getIPCDoorBellManagerInstance()

            if (doorBellInstance != null) {
                doorBellInstance.generateCallModel(deviceId, messageType, messageId, startTime, cid)
                Log.d(TAG, "✅ Doorbell call model generated from push (attempt ${retryCount + 1})")
            } else {
                Log.e(TAG, "❌ Doorbell instance is null (attempt ${retryCount + 1})")

                // Retry if SDK not ready yet
                if (retryCount < maxRetries) {
                    Log.d(TAG, "⏳ Retrying generateCallModel in ${retryDelayMs}ms...")
                    Handler(Looper.getMainLooper()).postDelayed({
                        generateCallModelWithRetry(deviceId, messageType, messageId, startTime, cid, retryCount + 1)
                    }, retryDelayMs)
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "❌ Error generating call model (attempt ${retryCount + 1}): ${e.message}")

            // Retry on exception
            if (retryCount < maxRetries) {
                Log.d(TAG, "⏳ Retrying generateCallModel after error...")
                Handler(Looper.getMainLooper()).postDelayed({
                    generateCallModelWithRetry(deviceId, messageType, messageId, startTime, cid, retryCount + 1)
                }, retryDelayMs)
            }
        }
    }
    /**
     * Called when FCM token is refreshed
     */
    override fun onNewToken(token: String) {
        super.onNewToken(token)
        Log.d(TAG, "🔑 New FCM token: $token")

        // Re-register with Tuya on main thread
        Handler(Looper.getMainLooper()).post {
            if (ThingHomeSdk.getUserInstance().isLogin) {
                ThingHomeSdk.getPushInstance().registerDevice(token, "fcm", object : IResultCallback {
                    override fun onError(code: String, error: String) {
                        Log.e(TAG, "❌ Re-register push failed: $code - $error")
                    }

                    override fun onSuccess() {
                        Log.d(TAG, "✅ Re-register push success with new token")
                    }
                })
            }
        }
    }
}
