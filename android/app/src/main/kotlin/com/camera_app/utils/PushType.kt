package com.camera_app.utils

enum class PushType(val value: Int) {
    PUSH_ALARM(11),
    PUSH_ALARM_SYSTEM(0),
    PUSH_ALARM_PHONE(9),
    PUSH_ALARM_SMS(10),
    PUSH_FAMILY(1),
    PUSH_NOTIFY(2),
    PUSH_MARKETING(4);

    companion object {
        fun fromInt(value: Int): PushType? {
            return values().find { it.value == value }
        }
    }
}