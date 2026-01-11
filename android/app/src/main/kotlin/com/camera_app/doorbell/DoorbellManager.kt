package com.camera_app.doorbell

import android.content.Context
import android.util.Log
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.android.camera.sdk.bean.ThingDoorBellCallModel
import com.thingclips.smart.android.camera.sdk.callback.ThingSmartDoorBellObserver

import com.thingclips.smart.sdk.bean.DeviceBean
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Singleton manager for doorbell calls
 * Handles Tuya SDK doorbell observer and communicates with Flutter
 */
class DoorbellManager private constructor(private val context: Context) : EventChannel.StreamHandler {

    companion object {
        private const val TAG = "DoorbellManager"

        @Volatile
        private var INSTANCE: DoorbellManager? = null

        fun getInstance(context: Context): DoorbellManager {
            return INSTANCE ?: synchronized(this) {
                INSTANCE ?: DoorbellManager(context.applicationContext).also { INSTANCE = it }
            }
        }
    }

    // Tuya doorbell manager instance
    private val doorBellInstance = ThingIPCSdk.getDoorbell()?.getIPCDoorBellManagerInstance()

    // Current active call model
    private var currentCall: DoorbellCallModel? = null

    // Flutter event sink for streaming events
    private var eventSink: EventChannel.EventSink? = null

    // Whether observer is registered
    private var isObserverRegistered = false

    // Doorbell call observer
    private val doorbellObserver = object : ThingSmartDoorBellObserver() {

        override fun doorBellCallDidReceivedFromDevice(
            callModel: ThingDoorBellCallModel?,
            deviceModel: DeviceBean?
        ) {
            Log.d(TAG, "🔔 Doorbell call received: ${callModel?.messageId} from ${deviceModel?.name}")

            callModel?.let { tuya ->
                val call = DoorbellCallModel.fromTuyaModel(tuya, deviceModel?.name ?: "")
                currentCall = call

                // Send event to Flutter
                sendEventToFlutter("callReceived", call.toMap())
            }
        }

        override fun doorBellCallDidAnsweredByOther(callModel: ThingDoorBellCallModel?) {
            Log.d(TAG, "📞 Call answered by other: ${callModel?.messageId}")

            callModel?.let { tuya ->
                currentCall?.status = CallStatus.ANSWERED_BY_OTHER
                sendEventToFlutter("callAnsweredByOther", mapOf(
                    "messageId" to tuya.messageId,
                    "status" to CallStatus.ANSWERED_BY_OTHER.name
                ))
            }
        }

        override fun doorBellCallDidCanceled(callModel: ThingDoorBellCallModel?, isTimeOut: Boolean) {
            Log.d(TAG, "❌ Call canceled: ${callModel?.messageId}, timeout: $isTimeOut")

            callModel?.let { tuya ->
                currentCall?.status = if (isTimeOut) CallStatus.TIMEOUT else CallStatus.CANCELED
                sendEventToFlutter("callCanceled", mapOf(
                    "messageId" to tuya.messageId,
                    "isTimeout" to isTimeOut,
                    "status" to currentCall?.status?.name
                ))
                currentCall = null
            }
        }

        override fun doorBellCallDidHangUp(callModel: ThingDoorBellCallModel?) {
            Log.d(TAG, "📵 Call hung up: ${callModel?.messageId}")

            callModel?.let { tuya ->
                currentCall?.status = CallStatus.HUNG_UP
                sendEventToFlutter("callHungUp", mapOf(
                    "messageId" to tuya.messageId,
                    "status" to CallStatus.HUNG_UP.name
                ))
                currentCall = null
            }
        }

        override fun doorBellCallDidAnswered(callModel: ThingDoorBellCallModel?) {
            Log.d(TAG, "✅ Call answered: ${callModel?.messageId}")

            callModel?.let { tuya ->
                currentCall?.status = CallStatus.ANSWERED
                sendEventToFlutter("callAnswered", mapOf(
                    "messageId" to tuya.messageId,
                    "status" to CallStatus.ANSWERED.name
                ))
            }
        }

        override fun doorBellCallDidRefuse(callModel: ThingDoorBellCallModel?) {
            Log.d(TAG, "🚫 Call refused: ${callModel?.messageId}")

            callModel?.let { tuya ->
                currentCall?.status = CallStatus.DECLINED
                sendEventToFlutter("callRefused", mapOf(
                    "messageId" to tuya.messageId,
                    "status" to CallStatus.DECLINED.name
                ))
                currentCall = null
            }
        }
    }

    /**
     * Send event to Flutter via EventChannel
     */
    private fun sendEventToFlutter(eventName: String, data: Map<String, Any?>) {
        android.os.Handler(android.os.Looper.getMainLooper()).post {
            eventSink?.success(mapOf(
                "event" to eventName,
                "data" to data
            ))
        }
    }

    // ============= PUBLIC METHODS =============

    /**
     * Register doorbell observer to start listening for calls
     */
    fun registerObserver(result: MethodChannel.Result) {
        if (doorBellInstance == null) {
            Log.e(TAG, "❌ Doorbell instance is null")
            result.error("DOORBELL_NULL", "Doorbell instance not available", null)
            return
        }

        if (isObserverRegistered) {
            Log.w(TAG, "⚠️ Observer already registered")
            result.success(mapOf("status" to "already_registered"))
            return
        }

        try {
            doorBellInstance.addObserver(doorbellObserver)
            isObserverRegistered = true
            Log.d(TAG, "✅ Doorbell observer registered")
            result.success(mapOf("status" to "registered"))
        } catch (e: Exception) {
            Log.e(TAG, "❌ Failed to register observer: ${e.message}")
            result.error("REGISTER_FAILED", e.message, null)
        }
    }

    /**
     * Unregister doorbell observer
     */
    fun unregisterObserver(result: MethodChannel.Result) {
        if (doorBellInstance == null) {
            result.error("DOORBELL_NULL", "Doorbell instance not available", null)
            return
        }

        try {
            doorBellInstance.removeObserver(doorbellObserver)
            isObserverRegistered = false
            currentCall = null
            Log.d(TAG, "✅ Doorbell observer unregistered")
            result.success(mapOf("status" to "unregistered"))
        } catch (e: Exception) {
            Log.e(TAG, "❌ Failed to unregister observer: ${e.message}")
            result.error("UNREGISTER_FAILED", e.message, null)
        }
    }

    /**
     * Answer an incoming doorbell call
     */
    fun answerCall(messageId: String, result: MethodChannel.Result) {
        if (doorBellInstance == null) {
            result.error("DOORBELL_NULL", "Doorbell instance not available", null)
            return
        }

        Log.d(TAG, "📞 Answering call: $messageId")

        try {
            val errorCode = doorBellInstance.answerDoorBellCall(messageId)

            if (errorCode == 0) {
                currentCall?.status = CallStatus.ANSWERED
                Log.d(TAG, "✅ Call answered successfully")
                result.success(mapOf(
                    "status" to "answered",
                    "messageId" to messageId,
                    "deviceId" to (currentCall?.deviceId ?: "")
                ))
            } else {
                val errorMsg = getErrorMessage(errorCode)
                Log.e(TAG, "❌ Failed to answer call: $errorMsg (code: $errorCode)")
                result.error("ANSWER_FAILED", errorMsg, errorCode)
            }
        } catch (e: Exception) {
            Log.e(TAG, "❌ Exception answering call: ${e.message}")
            result.error("ANSWER_EXCEPTION", e.message, null)
        }
    }

    /**
     * Refuse/decline an incoming doorbell call
     */
    fun refuseCall(messageId: String, result: MethodChannel.Result) {
        if (doorBellInstance == null) {
            result.error("DOORBELL_NULL", "Doorbell instance not available", null)
            return
        }

        Log.d(TAG, "🚫 Refusing call: $messageId")

        try {
            doorBellInstance.refuseDoorBellCall(messageId)
            currentCall?.status = CallStatus.DECLINED
            currentCall = null
            Log.d(TAG, "✅ Call refused successfully")
            result.success(mapOf("status" to "refused", "messageId" to messageId))
        } catch (e: Exception) {
            Log.e(TAG, "❌ Exception refusing call: ${e.message}")
            result.error("REFUSE_EXCEPTION", e.message, null)
        }
    }

    /**
     * Hang up an active doorbell call
     */
    fun hangupCall(messageId: String, result: MethodChannel.Result) {
        if (doorBellInstance == null) {
            result.error("DOORBELL_NULL", "Doorbell instance not available", null)
            return
        }

        Log.d(TAG, "📵 Hanging up call: $messageId")

        try {
            val errorCode = doorBellInstance.hangupDoorBellCall(messageId)

            if (errorCode == 0) {
                currentCall?.status = CallStatus.HUNG_UP
                currentCall = null
                Log.d(TAG, "✅ Call hung up successfully")
                result.success(mapOf("status" to "hungup", "messageId" to messageId))
            } else {
                val errorMsg = getErrorMessage(errorCode)
                Log.e(TAG, "❌ Failed to hang up call: $errorMsg (code: $errorCode)")
                result.error("HANGUP_FAILED", errorMsg, errorCode)
            }
        } catch (e: Exception) {
            Log.e(TAG, "❌ Exception hanging up call: ${e.message}")
            result.error("HANGUP_EXCEPTION", e.message, null)
        }
    }

    /**
     * Generate call model from push notification
     * Used when doorbell call comes via push instead of MQTT
     */
    fun generateCallFromPush(
        deviceId: String,
        messageType: String,
        messageId: String,
        startTime: Long,
        cid: String? = null,
        result: MethodChannel.Result
    ) {
        if (doorBellInstance == null) {
            result.error("DOORBELL_NULL", "Doorbell instance not available", null)
            return
        }

        Log.d(TAG, "📲 Generating call from push: $messageId")

        try {
            doorBellInstance.generateCallModel(deviceId, messageType, messageId, startTime, cid)
            Log.d(TAG, "✅ Call model generated from push")
            result.success(mapOf(
                "status" to "generated",
                "messageId" to messageId,
                "deviceId" to deviceId
            ))
        } catch (e: Exception) {
            Log.e(TAG, "❌ Exception generating call: ${e.message}")
            result.error("GENERATE_EXCEPTION", e.message, null)
        }
    }

    /**
     * Get current call info
     */
    fun getCurrentCall(result: MethodChannel.Result) {
        if (currentCall != null) {
            result.success(currentCall!!.toMap())
        } else {
            result.success(null)
        }
    }

    /**
     * Get call model by message ID
     */
    fun getCallByMessageId(messageId: String, result: MethodChannel.Result) {
        if (doorBellInstance == null) {
            result.error("DOORBELL_NULL", "Doorbell instance not available", null)
            return
        }

        try {
            val callModel = doorBellInstance.getCallModelByMessageId(messageId)
            if (callModel != null) {
                val model = DoorbellCallModel.fromTuyaModel(callModel)
                result.success(model.toMap())
            } else {
                result.success(null)
            }
        } catch (e: Exception) {
            result.error("GET_CALL_EXCEPTION", e.message, null)
        }
    }

    /**
     * Set timeout for doorbell calls (default 25 seconds)
     */
    fun setCallTimeout(timeoutSeconds: Int, result: MethodChannel.Result) {
        if (doorBellInstance == null) {
            result.error("DOORBELL_NULL", "Doorbell instance not available", null)
            return
        }

        try {
            doorBellInstance.setDoorbellRingTimeOut(timeoutSeconds)
            Log.d(TAG, "✅ Call timeout set to $timeoutSeconds seconds")
            result.success(mapOf("timeout" to timeoutSeconds))
        } catch (e: Exception) {
            result.error("SET_TIMEOUT_EXCEPTION", e.message, null)
        }
    }

    /**
     * Set whether to ignore subsequent calls when already in a call
     */
    fun setIgnoreWhenCalling(ignore: Boolean, result: MethodChannel.Result) {
        if (doorBellInstance == null) {
            result.error("DOORBELL_NULL", "Doorbell instance not available", null)
            return
        }

        try {
            doorBellInstance.setIgnoreWhenCalling(ignore)
            Log.d(TAG, "✅ Ignore when calling set to $ignore")
            result.success(mapOf("ignoreWhenCalling" to ignore))
        } catch (e: Exception) {
            result.error("SET_IGNORE_EXCEPTION", e.message, null)
        }
    }

    // ============= EventChannel.StreamHandler =============

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        Log.d(TAG, "📡 Flutter started listening to doorbell events")
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        Log.d(TAG, "📴 Flutter stopped listening to doorbell events")
        eventSink = null
    }

    // ============= HELPER METHODS =============

    private fun getErrorMessage(errorCode: Int): String {
        return when (errorCode) {
            0 -> "Success"
            -2300 -> "Call failed - call may have ended"
            -2301 -> "Call is being answered by another user"
            -2302 -> "Call was canceled on device"
            -2303 -> "Call timed out"
            -2304 -> "Call was already answered"
            -2305 -> "Call was not answered"
            -2306 -> "Device type not supported"
            else -> "Unknown error"
        }
    }

    /**
     * Cleanup resources
     */
    fun cleanup() {
        try {
            if (isObserverRegistered) {
                doorBellInstance?.removeObserver(doorbellObserver)
                isObserverRegistered = false
            }
            eventSink = null
            currentCall = null
            INSTANCE = null
            Log.d(TAG, "✅ DoorbellManager cleaned up")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Error during cleanup: ${e.message}")
        }
    }
}
