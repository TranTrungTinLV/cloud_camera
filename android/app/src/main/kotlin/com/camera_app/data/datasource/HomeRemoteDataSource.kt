package com.camera_app.data.datasource

import TuyaMapper.modelToDict
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.annotation.RequiresApi
import com.thingclips.smart.family.FamilyManagerCoreKit
import com.thingclips.smart.family.callback.IFamilyDataCallback
import com.thingclips.smart.home.sdk.ThingHomeSdk
import com.thingclips.smart.home.sdk.bean.HomeBean
import com.thingclips.smart.home.sdk.bean.RoomBean
import com.thingclips.smart.home.sdk.callback.IThingGetHomeListCallback
import com.thingclips.smart.home.sdk.callback.IThingHomeResultCallback
import com.thingclips.smart.home.sdk.callback.IThingRoomResultCallback
import com.thingclips.smart.sdk.api.IResultCallback
import io.flutter.plugin.common.MethodChannel
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException
import kotlin.coroutines.suspendCoroutine
import kotlinx.coroutines.withTimeout

class HomeRemoteDataSource {
    suspend fun addHomeWithName(
        name: String,
        lat: Double,
        lon: Double,
        geoName: String,
        rooms: List<String>
    ): Result<Long> {
        return try {
            suspendCoroutine { cont ->
                ThingHomeSdk.getHomeManagerInstance().createHome(
                    name,
                    lon, // đúng thứ tự: lon trước, lat sau
                    lat,
                    geoName,
                    rooms,
                    object : IThingHomeResultCallback {
                        override fun onSuccess(bean: HomeBean?) {
                            if (bean != null) {
                                cont.resume(Result.success(bean.homeId))
                                Log.d("HomeID","HomeID: ${bean.homeId}")
                            } else {
                                cont.resumeWithException(Exception("HomeBean is null"))
                            }
                        }

                        override fun onError(errorCode: String, errorMsg: String) {
                            cont.resumeWithException(Exception("Error $errorCode: $errorMsg"))
                        }
                    }
                )
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    suspend fun getRoomCurrentHome(): Result<Map<String, Any?>> {
        return try {
            suspendCoroutine { cont ->
                ThingHomeSdk.getHomeManagerInstance().queryHomeList(object : IThingGetHomeListCallback {
                    override fun onSuccess(homeBeans: List<HomeBean>) {
                        Log.d("TuyaHome", "📊 [getRoomCurrentHome] Total homes: ${homeBeans.size}")

                        if (homeBeans.isEmpty()) {
                            cont.resumeWithException(Exception("No home found."))
                            return
                        }

                        val currentHome = homeBeans.first()
                        val homeId = currentHome.homeId
                        val homeInstance = ThingHomeSdk.newHomeInstance(homeId)

                        homeInstance.getHomeDetail(object : IThingHomeResultCallback {
                            override fun onSuccess(bean: HomeBean?) {
                                if (bean == null) {
                                    cont.resumeWithException(Exception("Home detail is null"))
                                    return
                                }

                                val homeMap = mapOf(
                                    "homeId" to bean.homeId,
                                    "name" to bean.name,
                                    "geoName" to bean.geoName,
                                    "latitude" to bean.lat,
                                    "longitude" to bean.lon,
                                    "backgroundUrl" to bean.background,
                                    "role" to bean.role,
                                    "homeStatus" to bean.homeStatus,
                                    "managementStatus" to bean.managmentStatus(),
                                    "inviteName" to bean.inviteName
                                )

                                val roomList = bean.rooms?.map {
                                    mapOf(
                                        "roomId" to it.roomId,
                                        "name" to it.name
                                    )
                                } ?: emptyList()

                                // ✅ Wrap lại trong "data" như Flutter mong đợi
                                val response = mapOf(
                                    "data" to mapOf(
                                        "home" to homeMap,
                                        "rooms" to roomList
                                    )
                                )

                                cont.resume(Result.success(response))
                            }

                            override fun onError(errorCode: String?, errorMsg: String?) {
                                cont.resumeWithException(Exception("getHomeDetail failed: $errorCode - $errorMsg"))
                            }
                        })
                    }

                    override fun onError(errorCode: String, error: String) {
                        cont.resumeWithException(Exception("queryHomeList failed: $errorCode - $error"))
                    }
                })
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    suspend fun getOrCreateFirstHomeId(): Result<Long> {
        return try {
            suspendCoroutine { cont ->
                ThingHomeSdk.getHomeManagerInstance().queryHomeList(object : IThingGetHomeListCallback {
                    override fun onSuccess(homeBeans: List<HomeBean>) {
                        Log.d("TuyaHome", "📊 [getOrCreateFirstHomeId] Total homes: ${homeBeans.size}")

                        if (homeBeans.isNotEmpty()) {
                            val firstHomeId = homeBeans[0].homeId
                            Log.d("TuyaHome", "✅ First home ID: $firstHomeId")
                            cont.resume(Result.success(firstHomeId))
                            return
                        }

                        Log.d("TuyaHome", "⚠️ No homes found, will need to create one")
                        cont.resume(Result.failure(Exception("No home found")))
                    }

                    override fun onError(errorCode: String, error: String) {
                        cont.resumeWithException(Exception("queryHomeList failed: $errorCode - $error"))
                    }
                })
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    suspend fun queryHomeList(): Result<List<Map<String, Any?>>> {
        return try {
            withTimeout(10000L) { // 10 giây timeout
                suspendCoroutine { cont ->
                    ThingHomeSdk.getHomeManagerInstance().queryHomeList(object : IThingGetHomeListCallback {
                        override fun onSuccess(homeBeans: List<HomeBean>) {
                            Log.d("TuyaHome", "📊 Total homes found: ${homeBeans.size}")
                            homeBeans.forEachIndexed { index, home ->
                                Log.d("TuyaHome", "   Home #${index + 1}: ${home.name} (ID: ${home.homeId})")
                            }

                            if (homeBeans.isEmpty()) {
                                cont.resume(Result.success(emptyList()))
                                return
                            }

                            // ✅ Lưu thứ tự ban đầu của homes
                            val homeOrderMap = homeBeans.mapIndexed { index, bean ->
                                bean.homeId to index
                            }.toMap()

                            val mappedHomes = Array<Map<String, Any?>?>(homeBeans.size) { null }
                            var remaining = homeBeans.size
                            var hasError = false
                            var isResumed = false

                            // Timeout cho mỗi getHomeDetail
                            val handler = android.os.Handler(android.os.Looper.getMainLooper())
                            val timeoutRunnable = Runnable {
                                if (!isResumed) {
                                    isResumed = true
                                    Log.w("TuyaHome", "⏱️ getHomeDetail timeout, returning homes")
                                    cont.resume(Result.success(mappedHomes.filterNotNull()))
                                }
                            }
                            handler.postDelayed(timeoutRunnable, 8000L) // 8 giây timeout cho tất cả getHomeDetail

                            for (homeBean in homeBeans) {
                                val homeInstance = ThingHomeSdk.newHomeInstance(homeBean.homeId)
                                val originalIndex = homeOrderMap[homeBean.homeId] ?: 0

                                homeInstance.getHomeDetail(object : IThingHomeResultCallback {
                                    override fun onSuccess(bean: HomeBean?) {
                                        if (bean == null) {
                                            remaining--
                                            if (remaining == 0 && !hasError && !isResumed) {
                                                isResumed = true
                                                handler.removeCallbacks(timeoutRunnable)
                                                cont.resume(Result.success(mappedHomes.filterNotNull()))
                                            }
                                            return
                                        }
                                        val homeMap = mutableMapOf<String, Any?>()
                                        homeMap["homeId"] = bean.homeId
                                        homeMap["name"] = bean.name
                                        homeMap["geoName"] = bean.geoName
                                        homeMap["latitude"] = bean.lat
                                        homeMap["longitude"] = bean.lon
                                        homeMap["role"] = bean.role
                                        homeMap["homeStatus"] = bean.homeStatus

                                        // ✅ Merge ownedDevices + sharedDevices, thêm cờ "isShared"
                                        val ownedDevices = bean.deviceList?.map { dev ->
                                            modelToDict(dev).toMutableMap().apply { this["isShared"] = false }
                                        } ?: emptyList()

                                        val sharedDevices = bean.sharedDeviceList?.map { dev ->
                                            modelToDict(dev).toMutableMap().apply { this["isShared"] = true }
                                        } ?: emptyList()

                                        homeMap["deviceList"] = ownedDevices + sharedDevices

                                        // Room list
                                        homeMap["roomList"] = bean.rooms?.map { room ->
                                            mapOf(
                                                "roomId" to room.roomId,
                                                "name" to room.name
                                            )
                                        }

                                        // Group list
                                        homeMap["groupList"] = bean.groupList?.map { group ->
                                            mapOf(
                                                "groupId" to group.id,
                                                "name" to group.name,
                                                "productId" to group.productId
                                            )
                                        }

                                        // Shared groups (nếu cần)
                                        homeMap["sharedGroupList"] = bean.sharedGroupList?.map { group ->
                                            mapOf(
                                                "groupId" to group.id,
                                                "name" to group.name,
                                                "productId" to group.productId
                                            )
                                        }

                                        // ✅ Lưu vào đúng vị trí ban đầu
                                        mappedHomes[originalIndex] = homeMap
                                        remaining--
                                        if (remaining == 0 && !hasError && !isResumed) {
                                            isResumed = true
                                            handler.removeCallbacks(timeoutRunnable)
                                            cont.resume(Result.success(mappedHomes.filterNotNull()))
                                        }
                                    }

                                    override fun onError(errorCode: String?, errorMsg: String?) {
                                        Log.e("TuyaHome", "getHomeDetail error: $errorCode - $errorMsg")
                                        remaining--
                                        if (remaining == 0 && !hasError && !isResumed) {
                                            isResumed = true
                                            handler.removeCallbacks(timeoutRunnable)
                                            cont.resume(Result.success(mappedHomes.filterNotNull()))
                                        }
                                    }
                                })
                            }
                        }

                        override fun onError(errorCode: String, error: String) {
                            cont.resumeWithException(Exception("queryHomeList failed: $errorCode - $error"))
                        }
                    })
                }
            }
        } catch (e: kotlinx.coroutines.TimeoutCancellationException) {
            Log.e("TuyaHome", "❌ queryHomeList timeout after 10 seconds")
            Result.success(emptyList()) // Trả về empty list thay vì failure
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
    fun getDevicesOfRoom(homeId: Long, roomId: Long, result: MethodChannel.Result) {
        ThingHomeSdk.newHomeInstance(homeId).getHomeDetail(object : IThingHomeResultCallback {
            // @RequiresApi(Build.VERSION_CODES.S)
            override fun onSuccess(bean: HomeBean?) {
                if (bean == null) {
                    result.error("NULL_BEAN", "HomeBean is null", null)
                    return
                }

                val inRoomDevices = mutableListOf<Map<String, Any?>>()
                val notInRoomDevices = mutableListOf<Map<String, Any?>>()

                val allDevices = bean.deviceList ?: emptyList()

                for (device in allDevices) {
                    val roomBean = ThingHomeSdk.getDataInstance().getDeviceRoomBean(device.devId)
                    val mapped = modelToDict(device)

                    if (roomBean?.roomId == roomId) {
                        inRoomDevices.add(mapped)
                    } else {
                        notInRoomDevices.add(mapped)
                    }
                }

                result.success(
                    mapOf(
                        "success" to true,
                        "devicesInRoom" to inRoomDevices,
                        "devicesNotInRoom" to notInRoomDevices
                    )
                )
            }

            override fun onError(errorCode: String?, errorMsg: String?) {
                result.success(
                    mapOf(
                        "success" to false,
                        "error" to "Get home detail failed: $errorCode - $errorMsg"
                    )
                )
            }
        })
    }

    suspend fun addRoomToCurrentHome(roomName: String): Result<Map<String, Any?>> {
        Log.d("TuyaRoom", "📥 addRoomToCurrentHome() called with roomName=$roomName")

        return try {
            suspendCoroutine { cont ->
                ThingHomeSdk.getHomeManagerInstance().queryHomeList(object : IThingGetHomeListCallback {
                    override fun onSuccess(homeBeans: MutableList<HomeBean>?) {
                        Log.d("TuyaHome", "📊 [addRoomToCurrentHome] Total homes: ${homeBeans?.size ?: 0}")

                        if (homeBeans.isNullOrEmpty()) {
                            Log.e("TuyaRoom", "❌ No homes found in queryHomeList")
                            cont.resume(Result.failure(Exception("No home found")))
                            return
                        }

                        val home = homeBeans.first()
                        Log.d("TuyaRoom", "🏠 Using homeId=${home.homeId}")

                        val homeInstance = ThingHomeSdk.newHomeInstance(home.homeId)

                        homeInstance.addRoom(roomName, object : IThingRoomResultCallback {
                            override fun onSuccess(roomBean: RoomBean?) {
                                if (roomBean != null) {
                                    Log.d("TuyaRoom", "✅ Room created: ${roomBean.roomId} - ${roomBean.name}")
                                    val roomMap = mapOf(
                                        "roomId" to roomBean.roomId,
                                        "name" to roomBean.name,
                                        "displayOrder" to roomBean.displayOrder
                                    )
                                    cont.resume(Result.success(mapOf("success" to true, "room" to roomMap)))
                                } else {
                                    Log.e("TuyaRoom", "❌ RoomBean is null after addRoom")
                                    cont.resume(Result.failure(Exception("Room creation failed")))
                                }
                            }

                            override fun onError(errorCode: String, errorMsg: String) {
                                Log.e("TuyaRoom", "❌ addRoom failed: $errorCode - $errorMsg")
                                cont.resume(Result.failure(Exception(errorMsg)))
                            }
                        })
                    }

                    override fun onError(errorCode: String?, error: String?) {
                        Log.e("TuyaRoom", "❌ queryHomeList error: $errorCode - $error")
                        cont.resume(Result.failure(Exception(error ?: "queryHomeList failed")))
                    }
                })
            }
        } catch (e: Exception) {
            Log.e("TuyaRoom", "💥 Exception in addRoomToCurrentHome: ${e.message}", e)
            Result.failure(e)
        }
    }

    suspend fun removeRoomFromHome(roomId: Long): Result<Boolean> = suspendCoroutine { cont ->
        ThingHomeSdk.getHomeManagerInstance().queryHomeList(object : IThingGetHomeListCallback {
            override fun onSuccess(homeBeans: MutableList<HomeBean>?) {
                Log.d("TuyaHome", "📊 [removeRoomFromHome] Total homes: ${homeBeans?.size ?: 0}")

                val currentHome = homeBeans?.firstOrNull()
                if (currentHome == null) {
                    cont.resume(Result.failure(Exception("⚠️ No home found")))
                    return
                }

                val homeInstance = ThingHomeSdk.newHomeInstance(currentHome.homeId)

                homeInstance.removeRoom(roomId, object : IResultCallback {
                    override fun onSuccess() {
                        Log.d("TuyaRoom", "✅ Room $roomId removed from home ${currentHome.homeId}")
                        cont.resume(Result.success(true))
                    }

                    override fun onError(code: String, error: String) {
                        Log.e("TuyaRoom", "❌ Failed to remove room $roomId: $code - $error")
                        cont.resume(Result.failure(Exception("Remove failed: [$code] $error")))
                    }
                })
            }

            override fun onError(errorCode: String?, error: String?) {
                cont.resume(Result.failure(Exception("queryHomeList failed: [$errorCode] $error")))
            }
        })
    }
    suspend fun getHomeDevicesDetail(homeId: Long): Result<Map<String, Any>> {
        return try {
            suspendCoroutine {cont ->
                ThingHomeSdk.newHomeInstance(homeId).getHomeDetail(object : IThingHomeResultCallback {
                    override fun onSuccess(bean: HomeBean?) {
                        val devices = arrayListOf<Map<String, Any?>>()

                        bean?.deviceList?.forEach {
                            devices.add(modelToDict(it))
                        }
                        cont.resume(Result.success(mapOf("devices" to devices)))
                    }

                    override fun onError(errorCode: String?, errorMsg: String?) {
                        cont.resumeWithException(Exception("Error $errorCode: $errorMsg"))
                    }
                })
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
}
