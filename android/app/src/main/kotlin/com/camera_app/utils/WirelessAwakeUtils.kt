package com.camera_app.utils

import android.util.Log
import com.thingclips.smart.home.sdk.ThingHomeSdk
import android.os.Handler
import android.os.Looper

/**
 * Utility class for handling Wireless Awake (DP 149) functionality
 * Critical for 4G/Cellular cameras to wake up the module before streaming
 *
 * ✅ Port từ iOS TuyaSmartDevice+WirelessAwake.swift
 */
object WirelessAwakeUtils {
    private const val TAG = "WirelessAwakeUtils"
    private const val DP_WIRELESS_AWAKE = "149"
    private const val WAKEUP_DELAY_MS = 1500L // 1.5 seconds delay after wake-up

    private val mainHandler = Handler(Looper.getMainLooper())

    /**
     * Check if device supports Wireless Awake (DP 149)
     * @param deviceId Device ID to check
     * @return true if device supports DP 149
     */
    fun isWirelessAwakeSupported(deviceId: String): Boolean {
        return try {
            val device = ThingHomeSdk.getDataInstance().getDeviceBean(deviceId)
            if (device == null) {
                Log.w(TAG, "⚠️ [WirelessAwake] [$deviceId] Device not found")
                return false
            }

            // Check if DP 149 exists in schema
            val schemaMap = device.schemaMap
            val hasDP = schemaMap?.containsKey(DP_WIRELESS_AWAKE) == true

            Log.d(TAG, "📡 [WirelessAwake] [$deviceId] DP 149 supported: $hasDP")
            hasDP
        } catch (e: Exception) {
            Log.e(TAG, "❌ [WirelessAwake] [$deviceId] Check support error: ${e.message}")
            false
        }
    }

    /**
     * Check and enable Wireless Awake (DP 149) if supported
     * This is critical for 4G cameras to ensure the module is awake before streaming
     *
     * @param deviceId Device ID
     * @param callback Called when check is complete (whether skipped, succeeded, or failed)
     */
    fun checkAndEnableWirelessAwake(deviceId: String, callback: () -> Unit) {
        // 1. Check if DP 149 exists
        if (!isWirelessAwakeSupported(deviceId)) {
            Log.d(TAG, "📡 [WirelessAwake] [$deviceId] Not supported, skipping...")
            callback()
            return
        }

        // 2. Get device and check current status
        val device = ThingHomeSdk.getDataInstance().getDeviceBean(deviceId)
        if (device == null) {
            Log.w(TAG, "⚠️ [WirelessAwake] [$deviceId] Device not found, skipping...")
            callback()
            return
        }

        val currentStatus = device.dps?.get(DP_WIRELESS_AWAKE) as? Boolean ?: false
        Log.d(TAG, "📡 [WirelessAwake] [$deviceId] Current status: $currentStatus")

        if (currentStatus) {
            // Already awake, proceed immediately
            Log.i(TAG, "✅ [WirelessAwake] [$deviceId] Already awake, proceeding...")
            callback()
            return
        }

        // 3. Turn it ON
        Log.i(TAG, "🔄 [WirelessAwake] [$deviceId] Waking up device...")

        val thingDevice = ThingHomeSdk.newDeviceInstance(deviceId)
        if (thingDevice == null) {
            Log.e(TAG, "❌ [WirelessAwake] [$deviceId] Failed to get device instance")
            callback()
            return
        }

        // Convert to JSON string as required by publishDps
        val dpsJson = "{\"$DP_WIRELESS_AWAKE\":true}"

        thingDevice.publishDps(
            dpsJson,
            object : com.thingclips.smart.sdk.api.IResultCallback {
                override fun onSuccess() {
                    Log.i(TAG, "✅ [WirelessAwake] [$deviceId] Successfully turned ON")

                    // 🔧 CRITICAL: Delay 1.5s to ensure device actually wakes up
                    mainHandler.postDelayed({
                        Log.i(TAG, "✅ [WirelessAwake] [$deviceId] Wake-up delay completed")
                        callback()
                    }, WAKEUP_DELAY_MS)
                }

                override fun onError(code: String?, error: String?) {
                    Log.e(TAG, "❌ [WirelessAwake] [$deviceId] Failed to turn ON: $code - $error")
                    // Even on failure, proceed to avoid blocking the user flow forever
                    callback()
                }
            }
        )
    }
}
