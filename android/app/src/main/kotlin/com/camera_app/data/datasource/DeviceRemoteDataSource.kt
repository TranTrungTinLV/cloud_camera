package com.camera_app.data.datasource

import TuyaMapper.modelToDict
import com.thingclips.smart.home.sdk.ThingHomeSdk
import com.thingclips.smart.sdk.api.IResultCallback

import android.util.Log
import com.thingclips.smart.home.sdk.bean.HomeBean
import com.thingclips.smart.home.sdk.callback.IThingGetHomeListCallback
import com.thingclips.smart.home.sdk.callback.IThingHomeResultCallback
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException
import kotlin.coroutines.suspendCoroutine

class DeviceRemoteDataSource {
    suspend fun renameDevice(devId: String, newName: String): Result<Unit> {
        Log.e("TuyaRename", "❌ Rename failed: $devId")
        return try {
            suspendCoroutine { cont ->
                val device = ThingHomeSdk.newDeviceInstance(devId)
                device.renameDevice(newName, object : IResultCallback {
                    override fun onSuccess() {
                        Log.d("TuyaRename", "✅ Device $devId renamed to $newName")
                        cont.resume(Result.success(Unit))
                    }

                    override fun onError(code: String, error: String) {
                        Log.e("TuyaRename", "❌ Rename failed: $code - $error")
                        cont.resumeWithException(Exception("Rename failed: $code - $error"))
                    }
                })
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
    suspend fun removeDevice(devId: String): Result<Unit> {
        Log.d("TuyaRemove", "🔹 Bắt đầu xoá thiết bị: $devId")
        return try {
            suspendCoroutine { cont ->
                val device = ThingHomeSdk.newDeviceInstance(devId)
                device.removeDevice( object : IResultCallback {
                    override fun onSuccess() {
                        Log.d("TuyaRemove", "✅ Xoá thiết bị thành công");
                        cont.resume(Result.success(Unit))
                    }

                    override fun onError(code: String, error: String) {
                        Log.e("TuyaRemove", "❌ Xoá thiết bị thất bại: $error");
                        cont.resumeWithException(Exception("Rename failed: $code - $error"))
                    }
                })
            }
        } catch (e: Exception) {
            Log.e("TuyaRemove", "❌ Exception khi xoá: ${e.message}", e)
            Result.failure(e)
        }
    }
    suspend fun addDeviceToRoom(devId: String, roomId: Long): Result<Unit> {
        return try {
            suspendCoroutine { cont ->
                val roomInstance = ThingHomeSdk.newRoomInstance(roomId)

                roomInstance.addDevice(devId, object : IResultCallback {
                    override fun onSuccess() {
                        Log.d("TuyaRoom", "✅ Device $devId added to room $roomId")
                        cont.resume(Result.success(Unit))
                    }

                    override fun onError(code: String, error: String) {
                        Log.e("TuyaRoom", "❌ Failed to add device $devId to room $roomId: $code - $error")
                        cont.resumeWithException(Exception("Add device failed: [$code] $error"))
                    }
                })
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
    suspend fun removeDeviceFromRoom(devId: String, roomId: Long): Result<Unit> {
        return try {
            suspendCoroutine { cont ->
                val roomInstance = ThingHomeSdk.newRoomInstance(roomId)

                roomInstance.removeDevice(devId, object : IResultCallback {
                    override fun onSuccess() {
                        Log.d("TuyaRoom", "✅ Device $devId removes to room $roomId")
                        cont.resume(Result.success(Unit))
                    }

                    override fun onError(code: String, error: String) {
                        Log.e("TuyaRoom", "❌ Failed to remove device $devId to room $roomId: $code - $error")
                        cont.resumeWithException(Exception("Remove device failed: [$code] $error"))
                    }
                })
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
    suspend fun updateRoomName(roomId: Long, homeId: Long, roomName: String): Result<Map<String, Any>> {
        return try {
            suspendCoroutine { cont ->
                val roomInstance = ThingHomeSdk.newRoomInstance(roomId)

                roomInstance.updateRoom(roomName, object : IResultCallback {
                    override fun onSuccess() {
                        Log.d("TuyaRoom", "✅ Updated room $roomId to name \"$roomName\"")
                        cont.resume(Result.success(mapOf(
                            "success" to true,
                            "roomId" to roomId,
                            "roomName" to roomName
                        )))
                    }

                    override fun onError(code: String, error: String) {
                        Log.e("TuyaRoom", "❌ Failed to update room $roomId: $code - $error")
                        cont.resumeWithException(Exception("Update room failed: [$code] $error"))
                    }
                })
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
    fun getDeviceById(devId: String, onResult: (Map<String, Any?>?) -> Unit) {
        ThingHomeSdk.getHomeManagerInstance().queryHomeList(object : IThingGetHomeListCallback {
            override fun onSuccess(homeBeans: List<HomeBean>) {
                if (homeBeans.isEmpty()) {
                    onResult(null)
                    return
                }
                var found = false
                var searched = 0

                for (home in homeBeans) {
                    ThingHomeSdk.newHomeInstance(home.homeId).getHomeDetail(object :
                        IThingHomeResultCallback {
                        override fun onSuccess(bean: HomeBean?) {
                            val matched = bean?.deviceList?.firstOrNull { it.devId == devId }
                                ?: bean?.sharedDeviceList?.firstOrNull { it.devId == devId }

                            if (matched != null) {
                                Log.d("TuyaDebug", "$matched")
                                val deviceMap = modelToDict(matched) // 👈 method bạn đã có
                                Log.d("TuyaDebug", "🎁 Returning deviceMap: $deviceMap")
                                onResult(deviceMap)
                                found = true
                            }

                            searched++
                            if (!found && searched == homeBeans.size) {
                                onResult(null)
                            }
                        }

                        override fun onError(errorCode: String?, errorMsg: String?) {
                            searched++
                            if (!found && searched == homeBeans.size) {
                                onResult(null)
                            }
                        }
                    })
                }
            }

            override fun onError(errorCode: String, error: String) {
                onResult(null)
            }
        })
    }
}