package com.camera_app.doorbell

import com.thingclips.smart.android.camera.sdk.bean.ThingDoorBellCallModel

/**
 * Enum representing doorbell call status
 */
enum class CallStatus {
    RINGING,
    ANSWERED,
    DECLINED,
    HUNG_UP,
    TIMEOUT,
    ANSWERED_BY_OTHER,
    CANCELED
}

/**
 * Data class representing a doorbell call
 */
data class DoorbellCallModel(
    val messageId: String,
    val deviceId: String,
    val deviceName: String = "",
    val type: String,        // "doorbell", "ac_doorbell", "custom"
    val time: Long,          // Unix timestamp in seconds
    var status: CallStatus = CallStatus.RINGING
) {
    /**
     * Convert to Map for Flutter MethodChannel
     */
    fun toMap(): Map<String, Any?> {
        return mapOf(
            "messageId" to messageId,
            "deviceId" to deviceId,
            "deviceName" to deviceName,
            "type" to type,
            "time" to time,
            "status" to status.name
        )
    }

    companion object {
        /**
         * Create from Tuya SDK ThingDoorBellCallModel
         */
        fun fromTuyaModel(
            tuyaModel: ThingDoorBellCallModel,
            deviceName: String = ""
        ): DoorbellCallModel {
            val status = when {
                tuyaModel.isAnsweredBySelf -> CallStatus.ANSWERED
                tuyaModel.isAnsweredByOther -> CallStatus.ANSWERED_BY_OTHER
                tuyaModel.isCanceled -> CallStatus.CANCELED
                else -> CallStatus.RINGING
            }

            return DoorbellCallModel(
                messageId = tuyaModel.messageId,
                deviceId = tuyaModel.devId,
                deviceName = deviceName,
                type = tuyaModel.type,
                time = tuyaModel.time,
                status = status
            )
        }
    }
}
