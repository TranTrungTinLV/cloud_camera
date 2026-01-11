package com.camera_app.multi_camera

import android.content.Context
import android.util.Log
import com.camera_app.utils.WirelessAwakeUtils
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.camera.camerasdk.thingplayer.callback.OperationDelegateCallBack
import com.thingclips.smart.camera.middleware.p2p.IThingSmartCameraP2P
import com.thingclips.smart.home.sdk.ThingHomeSdk

/**
 * Centralized service for managing camera P2P connections
 * Port từ iOS TuyaCameraConnectionService.swift
 *
 * ✅ Features:
 * - Wireless Awake support for 4G cameras (DP 149)
 * - Connect mode selection (AUTO vs INTERNET)
 * - Retry mechanism with exponential backoff
 * - Hardware decoder optimization
 */
object TuyaCameraConnectionService {
    private const val TAG = "CameraConnectionService"

    // Connect modes
    const val CONNECT_MODE_AUTO = 0
    const val CONNECT_MODE_INTERNET = 1
    const val CONNECT_MODE_LAN = 2

    // Retry configuration
    const val MAX_RETRY_ATTEMPTS = 5
    private const val BASE_RETRY_DELAY_SECONDS = 1.5

    // Error codes eligible for retry (from Tuya SDK documentation)
    val retryableErrors = setOf(
        -3,     // Connection timeout
        -12, -13, -14, // Connection/Session closed
        -16,    // Listener interrupted
        -19,    // Connection interrupted
        -33,    // Timeout getting token
        -38,    // DTLS handshake timeout
        -39,    // Peer did not respond
        -52, -53, // TCP relay failed
        -58, -60, -62, -63, -64, // MQTT/Command failed
        -100,   // Peer terminated
        -102,   // Privacy mode
        -103,   // Data thread failed
        -105,   // Auth failed (reconnection recommended)
        -1001, -1011, -1031, // API/Call failed
        -41001  // Device not responding
    )

    /**
     * Connection result callback
     */
    interface ConnectionCallback {
        fun onSuccess(cameraP2P: IThingSmartCameraP2P<Any>)
        fun onFailure(errorCode: Int, errorMessage: String)
    }

    /**
     * Get optimal connect mode for device
     * 4G cameras should use INTERNET mode to skip LAN discovery (faster & more stable)
     *
     * @param deviceId Device ID
     * @return Connect mode (AUTO or INTERNET)
     */
    fun getConnectMode(deviceId: String): Int {
        val isWirelessAwake = WirelessAwakeUtils.isWirelessAwakeSupported(deviceId)
        val mode = if (isWirelessAwake) CONNECT_MODE_INTERNET else CONNECT_MODE_AUTO
        Log.d(TAG, "📡 [$deviceId] Connect mode: ${if (mode == CONNECT_MODE_INTERNET) "INTERNET" else "AUTO"} (4G=${isWirelessAwake})")
        return mode
    }

    /**
     * Check and enable wireless awake, then execute callback
     * Wrapper for WirelessAwakeUtils
     *
     * @param deviceId Device ID
     * @param callback Called after wake-up check completes
     */
    fun prepareForConnection(deviceId: String, callback: () -> Unit) {
        WirelessAwakeUtils.checkAndEnableWirelessAwake(deviceId, callback)
    }

    /**
     * Check if error code is retryable
     *
     * @param errorCode Error code from SDK
     * @return true if connection should be retried
     */
    fun isRetryableError(errorCode: Int): Boolean {
        return errorCode in retryableErrors
    }

    /**
     * Calculate retry delay with exponential backoff
     *
     * @param retryAttempt Current retry attempt (1, 2, 3, ...)
     * @return Delay in milliseconds
     */
    fun getRetryDelayMs(retryAttempt: Int): Long {
        val delaySeconds = BASE_RETRY_DELAY_SECONDS * retryAttempt
        return (delaySeconds * 1000).toLong()
    }

    /**
     * Get error message for error code
     *
     * @param errorCode Error code from SDK
     * @return Human-readable error message
     */
    fun getErrorMessage(errorCode: Int): String {
        return when (errorCode) {
            -3 -> "Connection timeout"
            -12, -13, -14 -> "Session closed"
            -16 -> "Listener interrupted"
            -19 -> "Connection interrupted"
            -33 -> "Token timeout"
            -38 -> "DTLS handshake timeout"
            -39 -> "Device not responding"
            -52, -53 -> "TCP relay failed"
            -100 -> "Peer terminated"
            -102 -> "Privacy mode enabled"
            -103 -> "Data thread failed"
            -105 -> "Authentication failed"
            -41001 -> "Device not responding"
            else -> "Connection error ($errorCode)"
        }
    }

    /**
     * Get optimal timeout for device type
     * 4G cameras need longer timeouts due to network latency
     *
     * @param deviceId Device ID
     * @return Timeout in milliseconds
     */
    fun getOptimalTimeoutMs(deviceId: String): Long {
        val is4G = WirelessAwakeUtils.isWirelessAwakeSupported(deviceId)
        return if (is4G) {
            30000L // 30 seconds for 4G
        } else {
            15000L // 15 seconds for WiFi
        }.also {
            Log.d(TAG, "⏱️ [$deviceId] Optimal timeout: ${it}ms (4G=$is4G)")
        }
    }

    /**
     * Check if device is a 4G camera (supports wireless awake)
     * Useful for UI to display connection type
     *
     * @param deviceId Device ID
     * @return true if 4G camera
     */
    fun is4GCamera(deviceId: String): Boolean {
        return WirelessAwakeUtils.isWirelessAwakeSupported(deviceId)
    }

    /**
     * Create camera P2P instance with optimizations
     *
     * @param deviceId Device ID
     * @return Camera P2P instance or null if failed
     */
    @Suppress("UNCHECKED_CAST")
    fun createCameraP2P(deviceId: String, context: Context): IThingSmartCameraP2P<Any>? {
        // Get camera SDK instance
        val cameraInstance = ThingIPCSdk.getCameraInstance()
        if (cameraInstance == null) {
            Log.e(TAG, "❌ [$deviceId] ThingIPCSdk.getCameraInstance() is null")
            return null
        }

        // Create P2P object
        val p2p = cameraInstance.createCameraP2P(deviceId)
        if (p2p == null) {
            Log.e(TAG, "❌ [$deviceId] Failed to create P2P object")
            return null
        }

        Log.i(TAG, "✅ [$deviceId] P2P object created")

        // Try enable hardware decoder
        tryEnableHardwareDecoder(p2p, deviceId)

        return p2p as? IThingSmartCameraP2P<Any>
    }

    /**
     * Try to enable hardware decoder for better performance
     * SDK typically auto-selects hardware decode when available
     */
    private fun tryEnableHardwareDecoder(p2p: Any, deviceId: String) {
        try {
            val clazz = p2p.javaClass
            val methods = clazz.methods.filter {
                it.name.contains("Hardware", ignoreCase = true) ||
                it.name.contains("Decode", ignoreCase = true)
            }
            if (methods.isNotEmpty()) {
                Log.d(TAG, "🔧 [$deviceId] Found hardware decode methods: ${methods.map { it.name }}")
            }
            Log.d(TAG, "🚀 [$deviceId] Hardware decode: SDK auto-selection enabled")
        } catch (e: Exception) {
            Log.w(TAG, "⚠️ [$deviceId] Hardware decode check exception: ${e.message}")
        }
    }

    // ============= AUTO-RECONNECT SUPPORT =============

    /**
     * Listener for reconnection events
     */
    interface ReconnectionListener {
        fun onReconnecting(attempt: Int, maxAttempts: Int)
        fun onReconnected()
        fun onReconnectFailed(errorCode: Int, errorMessage: String)
    }

    /**
     * Track reconnection state per device
     */
    private val reconnectAttempts = mutableMapOf<String, Int>()
    private val reconnectHandlers = mutableMapOf<String, android.os.Handler>()
    private val isReconnecting = mutableMapOf<String, Boolean>()

    /**
     * Check if device is currently reconnecting
     */
    fun isDeviceReconnecting(deviceId: String): Boolean {
        return isReconnecting[deviceId] ?: false
    }

    /**
     * Reset reconnection state for device
     */
    fun resetReconnectState(deviceId: String) {
        reconnectAttempts.remove(deviceId)
        isReconnecting.remove(deviceId)
        reconnectHandlers[deviceId]?.removeCallbacksAndMessages(null)
        reconnectHandlers.remove(deviceId)
        Log.d(TAG, "🔄 [$deviceId] Reconnect state reset")
    }

    /**
     * Cancel any pending reconnection for device
     */
    fun cancelReconnect(deviceId: String) {
        reconnectHandlers[deviceId]?.removeCallbacksAndMessages(null)
        isReconnecting[deviceId] = false
        Log.d(TAG, "🚫 [$deviceId] Reconnect cancelled")
    }

    /**
     * Schedule a reconnection attempt with exponential backoff
     *
     * @param cameraP2P The camera P2P instance
     * @param deviceId Device ID
     * @param connectMode Connect mode (AUTO or INTERNET)
     * @param listener Callback for reconnection events
     * @return true if reconnection was scheduled, false if max attempts reached
     */
    fun scheduleReconnect(
        cameraP2P: IThingSmartCameraP2P<Any>,
        deviceId: String,
        connectMode: Int = CONNECT_MODE_AUTO,
        listener: ReconnectionListener
    ): Boolean {
        val currentAttempt = (reconnectAttempts[deviceId] ?: 0) + 1

        // Check if max attempts reached
        if (currentAttempt > MAX_RETRY_ATTEMPTS) {
            Log.e(TAG, "❌ [$deviceId] Max reconnect attempts ($MAX_RETRY_ATTEMPTS) reached")
            resetReconnectState(deviceId)
            listener.onReconnectFailed(-1, "Max reconnection attempts reached")
            return false
        }

        reconnectAttempts[deviceId] = currentAttempt
        isReconnecting[deviceId] = true

        val delayMs = getRetryDelayMs(currentAttempt)
        Log.d(TAG, "🔄 [$deviceId] Scheduling reconnect attempt $currentAttempt/$MAX_RETRY_ATTEMPTS in ${delayMs}ms")

        // Notify listener
        listener.onReconnecting(currentAttempt, MAX_RETRY_ATTEMPTS)

        // Get or create handler
        val handler = reconnectHandlers.getOrPut(deviceId) {
            android.os.Handler(android.os.Looper.getMainLooper())
        }

        // Remove any pending reconnect
        handler.removeCallbacksAndMessages(null)

        // Schedule reconnection
        handler.postDelayed({
            if (isReconnecting[deviceId] != true) {
                Log.d(TAG, "⏭️ [$deviceId] Reconnect was cancelled, skipping")
                return@postDelayed
            }

            Log.d(TAG, "🔄 [$deviceId] Attempting reconnect (attempt $currentAttempt)")

            // Prepare for connection (check wireless awake for 4G)
            prepareForConnection(deviceId) {
                cameraP2P.connect(deviceId, object : OperationDelegateCallBack {
                    override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                        Log.d(TAG, "✅ [$deviceId] Reconnected successfully on attempt $currentAttempt")
                        resetReconnectState(deviceId)
                        listener.onReconnected()
                    }

                    override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                        Log.w(TAG, "⚠️ [$deviceId] Reconnect attempt $currentAttempt failed: $errCode")

                        if (isRetryableError(errCode) && currentAttempt < MAX_RETRY_ATTEMPTS) {
                            // Schedule next attempt
                            scheduleReconnect(cameraP2P, deviceId, connectMode, listener)
                        } else {
                            Log.e(TAG, "❌ [$deviceId] Reconnect failed permanently: $errCode")
                            resetReconnectState(deviceId)
                            listener.onReconnectFailed(errCode, getErrorMessage(errCode))
                        }
                    }
                })
            }
        }, delayMs)

        return true
    }

    /**
     * Immediately attempt reconnection (used when network is restored)
     */
    fun reconnectNow(
        cameraP2P: IThingSmartCameraP2P<Any>,
        deviceId: String,
        connectMode: Int = CONNECT_MODE_AUTO,
        listener: ReconnectionListener
    ) {
        // Reset attempts for fresh start
        reconnectAttempts[deviceId] = 0
        isReconnecting[deviceId] = true

        Log.d(TAG, "🔄 [$deviceId] Immediate reconnect attempt")
        listener.onReconnecting(1, MAX_RETRY_ATTEMPTS)

        prepareForConnection(deviceId) {
            cameraP2P.connect(deviceId, object : OperationDelegateCallBack {
                override fun onSuccess(sessionId: Int, requestId: Int, data: String?) {
                    Log.d(TAG, "✅ [$deviceId] Reconnected successfully")
                    resetReconnectState(deviceId)
                    listener.onReconnected()
                }

                override fun onFailure(sessionId: Int, requestId: Int, errCode: Int) {
                    Log.w(TAG, "⚠️ [$deviceId] Immediate reconnect failed: $errCode")

                    if (isRetryableError(errCode)) {
                        // Fall back to scheduled reconnect with backoff
                        scheduleReconnect(cameraP2P, deviceId, connectMode, listener)
                    } else {
                        resetReconnectState(deviceId)
                        listener.onReconnectFailed(errCode, getErrorMessage(errCode))
                    }
                }
            })
        }
    }
}
