package com.camera_app

import android.app.Activity
import android.util.Log
import com.thingclips.smart.api.MicroContext
import com.thingclips.smart.home.sdk.ThingHomeSdk
import com.thingclips.smart.scene.api.IResultCallback
import com.thingclips.smart.scene.model.NormalScene
import com.thingclips.smart.scene.business.api.IThingSceneBusinessService
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class TuyaSmartSceneHandler(
    private val activity: Activity,
    messenger: io.flutter.plugin.common.BinaryMessenger
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val channel = MethodChannel(messenger, "tuya_scene")
    private val eventChannel = EventChannel(messenger, "tuya_scene_event")
    private var eventSink: EventChannel.EventSink? = null

    private var currentHomeId: Long = 0
    private var iThingSceneBusinessService: IThingSceneBusinessService? = null

    init {
        channel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)

    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "configure" -> {
                currentHomeId = (call.argument<Number>("homeId")?.toLong()) ?: 0
                result.success(null)
            }

            "openAddTapToRun" -> {
                if (iThingSceneBusinessService != null && currentHomeId != 0L) {
                    // Tap-to-run → addSceneBean
                    iThingSceneBusinessService!!.addSceneBean(activity, currentHomeId, 1001)
                    result.success(null)
                } else {
                    result.error("NO_SCENE_UI", "Scene service not available", null)
                }
            }

            "openAddAutomation" -> {
                if (iThingSceneBusinessService != null && currentHomeId != 0L) {
                    // Automation → addBizSceneBean
                    iThingSceneBusinessService!!.addBizSceneBean(activity, currentHomeId, 1002)
                    result.success(null)
                } else {
                    result.error("NO_SCENE_UI", "Scene service not available", null)
                }
            }

            "openEditScene" -> {
                val sceneId = call.argument<String>("sceneId")
                if (sceneId == null) {
                    result.error("INVALID_ARGS", "sceneId required", null)
                    return
                }

                ThingHomeSdk.getSceneServiceInstance().baseService()
                    .getSimpleSceneAll(currentHomeId, object : IResultCallback<List<NormalScene>?> {
                        override fun onError(errorCode: String?, errorMessage: String?) {
                            result.error("LIST_FAILED", "$errorCode: $errorMessage", null)
                        }

                        override fun onSuccess(data: List<NormalScene>?) {
                            val scene = data?.firstOrNull { it.id == sceneId }
                            if (scene != null && iThingSceneBusinessService != null) {
                                iThingSceneBusinessService!!.editSceneBean(
                                    activity,
                                    currentHomeId,
                                    scene,
                                    1003
                                )
                                result.success(null)
                            } else {
                                result.error("SCENE_NOT_FOUND", "Scene not found", null)
                            }
                        }
                    })
            }

            "precacheSceneList" -> {
                ThingHomeSdk.getSceneServiceInstance().baseService()
                    .getSimpleSceneAll(currentHomeId, object : IResultCallback<List<NormalScene>?> {
                        override fun onError(errorCode: String?, errorMessage: String?) {
                            result.error("LIST_FAILED", "$errorCode: $errorMessage", null)
                        }

                        override fun onSuccess(data: List<NormalScene>?) {
                            val mapped = data?.map {
                                mapOf(
                                    "id" to it.id,
                                    "name" to it.name,
                                    "type" to it.ruleGenre,     // 1: Tap-to-run, 2: Automation
                                    "enabled" to it.enabled(),
                                    "coverIcon" to it.coverIcon,
                                    "displayColor" to it.displayColor
                                )
                            }
                            eventSink?.success(
                                mapOf("event" to "scene_list_cached", "count" to (data?.size ?: 0))
                            )
                            result.success(mapped)
                        }
                    })
            }

            "registerGeofence" -> {
                // Ví dụ set vị trí HCM
                iThingSceneBusinessService?.setAppLocation(106.7, 10.7)
                result.success(null)
            }

            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        this.eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        this.eventSink = null
    }
}