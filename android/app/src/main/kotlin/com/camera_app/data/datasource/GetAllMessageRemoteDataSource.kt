package com.camera_app.data.datasource

import TuyaMapper.toFlutterSafe
import android.util.Log
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.android.user.api.IBooleanCallback
import com.thingclips.smart.home.sdk.ThingHomeSdk
import com.thingclips.smart.home.sdk.bean.HomeBean
import com.thingclips.smart.home.sdk.bean.MessageHasNew
import com.thingclips.smart.home.sdk.bean.RoomBean
import com.thingclips.smart.home.sdk.callback.IThingGetHomeListCallback
import com.thingclips.smart.home.sdk.callback.IThingHomeResultCallback
import com.thingclips.smart.home.sdk.callback.IThingResultCallback
import com.thingclips.smart.ipc.messagecenter.bean.CameraMessageBean
import com.thingclips.smart.personal.message.core.api.PersonalMessageCore
import com.thingclips.smart.sdk.api.IThingDataCallback
import com.thingclips.smart.sdk.bean.DeviceBean

import com.thingclips.smart.sdk.bean.message.MessageListBean
import com.thingclips.smart.sdk.bean.message.MessageType

import io.flutter.plugin.common.MethodChannel
//import logBig
import java.util.TimeZone

class GetAllMessageRemoteDataSource {
    private var cameraMessage: com.thingclips.smart.android.camera.sdk.api.IThingCameraMessage? = null
    fun getAllMessage(offset: Int, limit: Int, result: MethodChannel.Result) {
        if (!ThingHomeSdk.getUserInstance().isLogin) {
            Log.e("TuyaMsg", "⚠️ User not logged in, cannot getMessageList")
            result.error("NOT_LOGGED_IN", "User session expired, please login again", null)
            return
        }

        Log.d("TuyaMsg", "getAllMessage(offset=$offset, limit=$limit)")

        // 1) Gom device map (devId -> info) INLINE, không tạo hàm mới
        val devMap = mutableMapOf<String, MutableMap<String, Any?>>()

        // Sau khi gom xong devMap thì mới gọi lấy messages
        fun proceedWithMessages() {
            // Sử dụng getMessageList() để lấy TẤT CẢ loại message (alert + system notification)
            ThingHomeSdk.getMessageInstance().getMessageList(offset, limit,
                object : IThingDataCallback<MessageListBean> {
                    override fun onSuccess(listBean: MessageListBean?) {
                        val datas = listBean?.datas ?: emptyList()
                            Log.d("TuyaMsg", "📦 Raw MessageListBean size=${datas.size}")
                        // 🧩 Print all MessageBean fields for Tuya support
                        datas.forEachIndexed { idx, item ->
                            try {
                                val json = org.json.JSONObject().apply {
                                    put("id", item.id)
                                    put("msgType", item.msgType)
                                    put("msgTypeContent", item.msgTypeContent)
                                    put("msgCode", item.msgCode)
                                    put("msgSrcId", item.msgSrcId)
                                    put("msgContent", item.msgContent)
                                    put("hasNotRead", item.isHasNotRead)
                                    put("time", item.time)
                                    put("dateTime", item.dateTime)
                                    put("icon", item.icon)
                                    put("extendParams", item.extendParams)
                                    put("attachPics", item.attachPics)
                                    put("attachVideos", item.attachVideos)
                                    put("attachAudios", item.attachAudios)

                                }.toString(2)
                                Log.d("TuyaMsg", "🧩 [${idx + 1}] Full MessageBean:\n$json")
                            } catch (e: Exception) {
                                Log.e("TuyaMsg", "⚠️ Failed to log MessageBean: ${e.message}")
                            }
                        }

                        val messages = datas.mapIndexed { index, item ->
                            Log.d("TuyaMsg", "📦 [${index + 1}] msgId=${item.id}, msgType=${item.msgType}, msgCode=${item.msgCode}, msgSrcId=${item.msgSrcId}")
                            // devId ưu tiên từ msgSrcId; nếu trống thì cố gắng lụm trong extendParams
                            val devId: String? = item.msgSrcId ?: run {
                                val ex = item.extendParams ?: ""
                                Regex("\"?devId\"?\\s*:\\s*\"([^\"]+)\"").find(ex)?.groups?.get(1)?.value
                            }

                            val info = if (!devId.isNullOrEmpty()) devMap[devId] ?: mutableMapOf() else mutableMapOf()

                            // Fallback nhanh nếu map chưa có mà SDK đang giữ DeviceBean
                            if (!devId.isNullOrEmpty() && info.isEmpty()) {
                                try {
                                    val bean = ThingHomeSdk.getDataInstance().getDeviceBean(devId)
                                    if (bean != null) {
                                        val roomId = ThingHomeSdk.getDataInstance().getDeviceRoomBean(devId)?.roomId ?: 0L
                                        info["devId"] = bean.devId
                                        info["name"] = (bean.name ?: bean.getName() ?: "")
                                        info["deviceName"] = (bean.name ?: bean.getName() ?: "")
                                        info["iconUrl"] = (bean.iconUrl ?: "")
                                        info["roomId"] = roomId
                                        info["roomName"] = "" // không có API nhanh => để trống
                                        info["homeId"] = (item.homeId ?: 0L)
                                        info["homeName"] = (item.homeName ?: "")
                                    }
                                } catch (_: Throwable) { /* ignore */ }
                            }

                            // Try to get deviceName from deviceList first, then fallback to name
                            val deviceList = info["deviceList"] as? List<Map<String, Any?>>
                            // Debug log
                            Log.d("TuyaMsg_DeviceList", "🔍 devId=$devId, hasInfo=${info.isNotEmpty()}, deviceListSize=${deviceList?.size}")
                            deviceList?.forEach { 
                                Log.d("TuyaMsg_DeviceList", "  - Device: devId=${it["devId"]}, name=${it["deviceName"]}")
                            }
                            val deviceNameFromList = deviceList?.find {
                                it["devId"] == devId
                            }?.get("deviceName") as? String
                            val devName = (info["name"] as? String).orEmpty()
                            var deviceName = deviceNameFromList ?: (info["deviceName"] as? String).orEmpty()
                            
                            // 🔥 Fallback: Parse deviceName from msgContent if still empty
                            if (deviceName.isEmpty() && !item.msgContent.isNullOrEmpty()) {
                                // "Security Camera has detected movement" → "Security Camera"
                                val patterns = listOf(
                                    "(.+?)\\s+has detected",
                                    "(.+?)\\s+đã phát hiện",
                                    "(.+?)\\s+detected",
                                    "You have a call from\\s+(.+)"
                                )
                                for (pattern in patterns) {
                                    val match = Regex(pattern, RegexOption.IGNORE_CASE).find(item.msgContent)
                                    if (match != null) {
                                        deviceName = match.groupValues[1].trim()
                                        Log.d("TuyaMsg_Fallback", "📝 Parsed deviceName from msgContent: \"$deviceName\"")
                                        break
                                    }
                                }
                            }
                            
                            val devIcon = (info["iconUrl"] as? String).orEmpty()
                            val roomId = (info["roomId"] as? Long) ?: 0L
                            val roomName = (info["roomName"] as? String).orEmpty()
                            val homeId = (info["homeId"] as? Long) ?: (item.homeId ?: 0L)
                            val homeName = (info["homeName"] as? String) ?: (item.homeName ?: "")
                            val formattedTime = item.dateTime ?: item.time?.let {
                                java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss", java.util.Locale.getDefault())
                                    .format(java.util.Date(it))
                            }
                            val title = if (devName.isNotEmpty() && !item.msgContent.isNullOrEmpty()) {
                                "$devName ${item.msgContent}"
                            } else {
                                item.msgContent ?: item.msgTypeContent ?: ""
                            }
                            val source = when {
                                deviceNameFromList != null -> "fromList"
                                info["deviceName"] != null -> "fromCache"
                                deviceName.isNotEmpty() -> "fromMsgContent"
                                else -> "empty"
                            }
                            Log.d(
                                "TuyaMsgDetail",
                                "[${index + 1}] msgId=${item.id}, code=${item.msgCode}, devId=$devId, title=\"$title\", time=$formattedTime, deviceName=\"$deviceName\" (source=$source)"
                            )
                            val videos = item.attachVideos ?: emptyList()
                            val audios = item.attachAudios ?: emptyList()

                            mapOf(
                                // ids
                                "id" to item.id,
                                "msgId" to item.id,
                                "msgSrcId" to item.msgSrcId,

                                // device enrich
                                "devId" to devId,
                                "devName" to devName,
                                "deviceName" to deviceName,
                                "devIcon" to devIcon,
                                "roomId" to roomId,
                                "roomName" to roomName,
                                "homeId" to homeId,
                                "homeName" to homeName,

                                // types
                                "msgType" to item.msgType,
                                "msgTypeContent" to item.msgTypeContent,

                                "msgCode" to item.msgCode,

                                // content
                                "title" to title,
                                "msgContent" to item.msgContent,
                                "actionURL" to item.actionURL,

                                // time
                                "time" to item.time,
                                "dateTime" to item.dateTime,

                                // media
                                "icon" to item.icon,
                                "attachPics" to item.attachPics,
                                "attachVideos" to item.attachVideos,
                                "attachAudios" to ArrayList(audios),

                                // flags & extras
                                "hasNotRead" to item.isHasNotRead,
                                "alarmType" to item.alarmType,
                                "isExpirePics" to item.isExpirePics,
                                "isExpireVideos" to item.isExpireVideos,
                                "encryptKey" to item.encryptKey,
                                "extendParams" to item.extendParams,
                                "imageRotate" to item.imageRotate
                            )
                        }

                        Log.d("TuyaMsg", "✅ messages=${messages.size}, enriched=${devMap.isNotEmpty()}")
                        result.success(messages)
                    }

                    override fun onError(errorCode: String?, errorMessage: String?) {
                        Log.e("TuyaMsg", "❌ getMessageList error: code=$errorCode, msg=$errorMessage")
                        result.error("GET_MESSAGES_FAILED", errorMessage ?: "Unknown error", null)
                    }
                }
            )
        }

        // 2) Lấy home + device list (INLINE), build devMap rồi proceed
        ThingHomeSdk.getHomeManagerInstance().queryHomeList(object : IThingGetHomeListCallback {
            override fun onSuccess(homes: List<HomeBean>) {
                if (homes.isEmpty()) {
                    Log.w("TuyaMsg", "ℹ️ No homes -> skip device enrichment")
                    proceedWithMessages()
                    return
                }

                // đếm home xử lý xong
                var pending = homes.size
                homes.forEach { home ->
                    ThingHomeSdk.newHomeInstance(home.homeId).getHomeDetail(object :
                        IThingHomeResultCallback {
                        override fun onSuccess(bean: HomeBean?) {
                            val roomsById: Map<Long, String> = (bean?.rooms ?: emptyList<RoomBean>())
                                .associate { it.roomId to (it.name ?: "") }
                            // Build deviceList map first
                            val deviceListMap = bean?.deviceList?.map { device ->
                                mapOf(
                                    "devId" to device.devId,
                                    "deviceName" to (device.name ?: device.getName() ?: ""),
                                    "iconUrl" to device.iconUrl,
                                    "isOnline" to device.isOnline,
                                    "category" to device.categoryCode,
                                    "productId" to device.productId,
                                )
                            } ?: emptyList()

                            (bean?.deviceList ?: emptyList<DeviceBean>()).forEach { d ->
                                val roomId = try {
                                    ThingHomeSdk.getDataInstance().getDeviceRoomBean(d.devId)?.roomId ?: 0L
                                } catch (_: Throwable) { 0L }
                                
                                // Find deviceName from deviceList
                                val deviceNameFromList = deviceListMap.find { 
                                    it["devId"] == d.devId 
                                }?.get("deviceName") as? String ?: ""
                                
                                devMap[d.devId] = mutableMapOf<String, Any?>(
                                    "devId" to d.devId,
                                    "deviceList" to deviceListMap,
                                    "name" to (d.name ?: d.getName() ?: ""),
                                    "deviceName" to deviceNameFromList.ifEmpty { d.name ?: d.getName() ?: "" },
                                    "iconUrl" to (d.iconUrl ?: ""),
                                    "uiName" to d.uiName,
                                    "homeId" to home.homeId,
                                    "homeName" to (bean?.name ?: ""),
                                    "roomId" to roomId,
                                    "roomName" to (roomsById[roomId] ?: "")
                                )
                            }

                            pending -= 1
                            if (pending == 0) {
                                Log.d("TuyaMsg", "🔎 Device map built: ${devMap.size} devices")
                                runCatching {
                                    val first3 = devMap.entries.take(3).associate { (k, v) -> k to v }
                                    val json = org.json.JSONObject(first3 as Map<*, *>).toString(2)
//                                    logBig("TuyaMsg", "🧭 devMap sample (3 items):\n$json")
                                }
                                proceedWithMessages()
                            }
                        }

                        override fun onError(errorCode: String, errorMsg: String) {
                            Log.e("TuyaMsg", "⚠️ getHomeDetail failed: $errorCode - $errorMsg")
                            pending -= 1
                            if (pending == 0) proceedWithMessages()
                        }
                    })
                }
            }

            override fun onError(errorCode: String, errorMsg: String) {
                Log.e("TuyaMsg", "⚠️ queryHomeList failed: $errorCode - $errorMsg")
                // vẫn tiếp tục lấy message, chỉ là không enrich device
                proceedWithMessages()
            }
        })
    }

//     deleteMessage



    fun queryAlertDays(devId: String, year: Int, month: Int, result: MethodChannel.Result) {
        val message = ThingIPCSdk.getMessage()
        cameraMessage = message?.createCameraMessage()
        cameraMessage?.queryMotionDaysByMonth(
            devId, year, month, TimeZone.getDefault().id,
            object : IThingResultCallback<List<String>> {
                override fun onSuccess(resultList: List<String>) {
                    Log.d("Alert_day", "${resultList}, ${devId}")


                    result.success(resultList)
                }

                override fun onError(errorCode: String, errorMessage: String) {
                    Log.e("TuyaMsg", "❌ queryAlertDays error: $errorCode - $errorMessage")
                    result.error("QUERY_ALERT_DAYS_FAILED", errorMessage, null)
                }
            }
        ) ?: result.error("NULL_MESSAGE", "Message manager is null", null)
    }

    fun getAlertListForDay(
        devId: String,
        startTime: Int,
        msgCodes: List<String>?,
        result: MethodChannel.Result
    ) {
        val endTime = startTime + 86400 // 1 ngày sau (giây)
        val codeArray = msgCodes?.toTypedArray()
        val message = ThingIPCSdk.getMessage()
        cameraMessage = message?.createCameraMessage()

        cameraMessage?.getAlarmDetectionMessageList(
            devId, startTime, endTime, codeArray, 0, 100,
            object : IThingResultCallback<List<CameraMessageBean>> {
                override fun onSuccess(alerts: List<CameraMessageBean>) {
                    val mapped = alerts.mapIndexed { index, it ->
                        val picList = if (it.attachPics?.isNotEmpty() == true) it.attachPics else emptyList<String>()

                        val vid = it.attachVideos?.firstOrNull()
                        val formattedTime = it.dateTime ?: it.time?.let {
                            java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss", java.util.Locale.getDefault())
                                .format(java.util.Date(it))
                        }
                        Log.d("Tuya_Alert getAlertListForDay", "[${index + 1}] id=${it.id}, time=${it.time}, pic=$picList, vid=$vid")
                        Log.d(
                            "TuyaMsgDetail getAlertListForDay",
                            "[${index + 1}] msgId=${it.id}, code=${it.msgCode}, devId=$devId, title=\"$it\",time=$formattedTime, attachPics= ${it.attachPics}, msgType= ${it.msgType}"
                        )
                        val map = mapOf(
                            "id" to it.id,
                            "msgId" to it.id,
                            "msgSrcId" to it.msgSrcId,
                            "msgType" to it.msgType,
                            "msgTypeContent" to it.msgTypeContent,
                            "msgCode" to it.msgCode,
                            "msgContent" to it.msgContent,
                            "time" to it.time,
                            "dateTime" to it.dateTime,
                            "deviceName" to it.msgTitle,
                            "icon" to it.icon,
                            "attachPics" to listOfNotNull(it.attachPics?.toString()),
                            "attachVideos" to (it.attachVideos?.toList() ?: emptyList<String>()),
                            "attachAudios" to (it.attachAudios?.toList() ?: emptyList<String>()),
                        )

                        Log.d("🔥Tuya_Alert getAlertListForDay", "\n📦 Alert [$index]:\n" + map.entries.joinToString("\n") { (k, v) -> "  $k = $v" })
                        return@mapIndexed map
                    }

                    Log.d("Tuya_Alert getAlertListForDay", "✅ Done. alerts.size=${mapped.size}")
                    result.success(toFlutterSafe(mapped))
                }

                override fun onError(code: String, msg: String) {
                    Log.e("Tuya_Alert getAlertListForDay", "❌ Failed to get alert list: $code - $msg")
                    result.error("GET_ALERTS_FAILED", msg, null)
                }
            }
        ) ?: result.error("NULL_MESSAGE", "Message manager is null", null)
    }





//    fun markMessageAsRead(result: MethodChannel.Result) {
//        try {
//            Log.d("TuyaMsg", "📩 requestMessageNew() - marking messages as read via Tuya SDK")
//            ThingHomeSdk.getMessageInstance().requestMessageNew(object :
//               IThingDataCallback<MessageHasNew> {
//                override fun onSuccess(data: MessageHasNew?) {
//                    Log.d(
//                        "TuyaMsg",
//                        "✅ requestMessageNew success: alarm=${data?.isAlarm}, family=${data?.isFamily}, notification=${data?.isNotification}, "
//                    )
//                    // Tuya SDK auto marks messages as read internally
//                    result.success(true)
//                }
//
//                override fun onError(errorCode: String?, errorMessage: String?) {
//                    Log.e("TuyaMsg", "❌ requestMessageNew failed: $errorCode - $errorMessage")
//                    result.error("REQUEST_MESSAGE_NEW_FAILED", errorMessage, null)
//                }
//            })
//        } catch (e: Exception) {
//            Log.e("TuyaMsg", "⚠️ requestMessageNew exception: ${e.message}")
//            result.error("EXCEPTION", e.message, null)
//        }
//    }


    fun markMessageAsRead(
        msgType: Int, msgSrcId: String, result: MethodChannel.Result
    ){
        Log.d("TuyaMsg", "📩 markMessageAsRead msgType=$msgType msgSrcId=$msgSrcId")
        try {
            PersonalMessageCore.newThingSmartMessageCore().readMessageByIds(msgType,
                msgSrcId,object : IThingDataCallback<Boolean>{
                    override fun onSuccess(success: Boolean?) {
                        Log.d("TuyaMsg", "✅ markMessageAsRead success = $success")
                        result.success(success == true)
                    }

                    override fun onError(errorCode: String?, errorMessage: String?) {
                        Log.e("TuyaMsg", "❌ markMessageAsRead failed: $errorCode - $errorMessage")
                        result.error("READ_FAILED", errorMessage, null)
                    }

                })
        }catch (e: Exception) {
            result.error("READ_EXCEPTION", e.message, null)
        }
    }

    fun deleteMessageByIds(
        msgType: Int,
        idList: List<String>?,
        msgSrcIdList: List<String>?,
        result: MethodChannel.Result
    ){
        Log.d("TuyaMsg", "🗑️ deleteMessageByIds msgType=$msgType, ids=$idList, srcIds=$msgSrcIdList")
        try {
            PersonalMessageCore.newThingSmartMessageCore().deleteMessageByIds(msgType,idList,msgSrcIdList,object : IBooleanCallback{
                override fun onSuccess() {
                    Log.d("TuyaMsg", "✅ deleteMessageByIds success")
                    result.success(true)
                }

                override fun onError(code: String?, error: String?) {
                    Log.e("TuyaMsg", "❌ deleteMessageByIds failed: $code - $error")
                    result.error("DELETE_FAILED", error, null)
                }
            })
        }catch (e: Exception) {
            result.error("DELETE_EXCEPTION", e.message, null)
        }

    }

    fun bulkDeleteMessages(messageIds: List<String>, result: MethodChannel.Result) {
        Log.d("TuyaMsg", "🗑️ bulkDeleteMessages ids=$messageIds")
        try {
            ThingHomeSdk.getMessageInstance().deleteMessages(
                messageIds,
                object : IBooleanCallback {
                    override fun onSuccess() {
                        Log.d("TuyaMsg", "✅ bulkDeleteMessages success")
                        result.success(true)
                    }

                    override fun onError(code: String?, error: String?) {
                        Log.e("TuyaMsg", "❌ bulkDeleteMessages failed: $code - $error")
                        result.error("BULK_DELETE_FAILED", error, null)
                    }
                }
            )
        } catch (e: Exception) {
            result.error("BULK_DELETE_EXCEPTION", e.message, null)
        }
    }

    /**
     * Get messages by msgSrcId (device ID) - For TODAY's messages filtered by device
     * Uses getMessageListByMsgSrcId API as per Tuya documentation
     */
    fun getMessagesByMsgSrcId(offset: Int, limit: Int, msgSrcId: String, result: MethodChannel.Result) {
        if (!ThingHomeSdk.getUserInstance().isLogin) {
            Log.e("TuyaMsg", "⚠️ User not logged in, cannot getMessagesByMsgSrcId")
            result.error("NOT_LOGGED_IN", "User session expired, please login again", null)
            return
        }

        Log.d("TuyaMsg", "getMessagesByMsgSrcId(offset=$offset, limit=$limit, msgSrcId=$msgSrcId)")

        // Build device map first for enrichment
        val devMap = mutableMapOf<String, MutableMap<String, Any?>>()

        fun proceedWithMessages() {
            ThingHomeSdk.getMessageInstance().getMessageListByMsgSrcId(
                offset, limit,
                MessageType.MSG_REPORT, // msgType = 1 (alert)
                msgSrcId,
                object : IThingDataCallback<MessageListBean> {
                    override fun onSuccess(listBean: MessageListBean?) {
                        val datas = listBean?.datas ?: emptyList()
                        Log.d("TuyaMsg", "📦 getMessagesByMsgSrcId Raw size=${datas.size}")

                        // Log all MessageBean fields for debugging
                        datas.forEachIndexed { idx, item ->
                            try {
                                val json = org.json.JSONObject().apply {
                                    put("id", item.id)
                                    put("msgType", item.msgType)
                                    put("msgTypeContent", item.msgTypeContent)
                                    put("msgCode", item.msgCode)
                                    put("msgSrcId", item.msgSrcId)
                                    put("msgContent", item.msgContent)
                                    put("hasNotRead", item.isHasNotRead)
                                    put("time", item.time)
                                    put("dateTime", item.dateTime)
                                    put("icon", item.icon)
                                    put("extendParams", item.extendParams)
                                    put("attachPics", item.attachPics)
                                    put("attachVideos", item.attachVideos)
                                    put("attachAudios", item.attachAudios)
                                }.toString(2)
                                Log.d("TuyaMsg", "🧩 [${idx + 1}] MessageBean:\n$json")
                            } catch (e: Exception) {
                                Log.e("TuyaMsg", "⚠️ Failed to log MessageBean: ${e.message}")
                            }
                        }

                        val messages = datas.mapIndexed { index, item ->
                            Log.d("TuyaMsg", "📦 [${index + 1}] msgId=${item.id}, msgType=${item.msgType}, msgCode=${item.msgCode}, msgSrcId=${item.msgSrcId}")
                            
                            val devId: String? = item.msgSrcId ?: run {
                                val ex = item.extendParams ?: ""
                                Regex("\"?devId\"?\\s*:\\s*\"([^\"]+)\"").find(ex)?.groups?.get(1)?.value
                            }

                            val info = if (!devId.isNullOrEmpty()) devMap[devId] ?: mutableMapOf() else mutableMapOf()

                            // Fallback if map is empty but SDK has DeviceBean
                            if (!devId.isNullOrEmpty() && info.isEmpty()) {
                                try {
                                    val bean = ThingHomeSdk.getDataInstance().getDeviceBean(devId)
                                    if (bean != null) {
                                        val roomId = ThingHomeSdk.getDataInstance().getDeviceRoomBean(devId)?.roomId ?: 0L
                                        info["devId"] = bean.devId
                                        info["name"] = (bean.name ?: bean.getName() ?: "")
                                        info["deviceName"] = (bean.name ?: bean.getName() ?: "")
                                        info["iconUrl"] = (bean.iconUrl ?: "")
                                        info["roomId"] = roomId
                                        info["roomName"] = ""
                                        info["homeId"] = (item.homeId ?: 0L)
                                        info["homeName"] = (item.homeName ?: "")
                                    }
                                } catch (_: Throwable) { /* ignore */ }
                            }

                            val deviceList = info["deviceList"] as? List<Map<String, Any?>>
                            val deviceNameFromList = deviceList?.find {
                                it["devId"] == devId
                            }?.get("deviceName") as? String
                            val devName = (info["name"] as? String).orEmpty()
                            var deviceName = deviceNameFromList ?: (info["deviceName"] as? String).orEmpty()

                            // Fallback: Parse deviceName from msgContent if still empty
                            if (deviceName.isEmpty() && !item.msgContent.isNullOrEmpty()) {
                                val patterns = listOf(
                                    "(.+?)\\s+has detected",
                                    "(.+?)\\s+đã phát hiện",
                                    "(.+?)\\s+detected",
                                    "You have a call from\\s+(.+)"
                                )
                                for (pattern in patterns) {
                                    val match = Regex(pattern, RegexOption.IGNORE_CASE).find(item.msgContent)
                                    if (match != null) {
                                        deviceName = match.groupValues[1].trim()
                                        Log.d("TuyaMsg_Fallback", "📝 Parsed deviceName from msgContent: \"$deviceName\"")
                                        break
                                    }
                                }
                            }

                            val devIcon = (info["iconUrl"] as? String).orEmpty()
                            val roomId = (info["roomId"] as? Long) ?: 0L
                            val roomName = (info["roomName"] as? String).orEmpty()
                            val homeId = (info["homeId"] as? Long) ?: (item.homeId ?: 0L)
                            val homeName = (info["homeName"] as? String) ?: (item.homeName ?: "")
                            val formattedTime = item.dateTime ?: item.time?.let {
                                java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss", java.util.Locale.getDefault())
                                    .format(java.util.Date(it))
                            }
                            val title = if (devName.isNotEmpty() && !item.msgContent.isNullOrEmpty()) {
                                "$devName ${item.msgContent}"
                            } else {
                                item.msgContent ?: item.msgTypeContent ?: ""
                            }

                            val videos = item.attachVideos ?: emptyList()
                            val audios = item.attachAudios ?: emptyList()

                            mapOf(
                                "id" to item.id,
                                "msgId" to item.id,
                                "msgSrcId" to item.msgSrcId,
                                "devId" to devId,
                                "devName" to devName,
                                "deviceName" to deviceName,
                                "devIcon" to devIcon,
                                "roomId" to roomId,
                                "roomName" to roomName,
                                "homeId" to homeId,
                                "homeName" to homeName,
                                "msgType" to item.msgType,
                                "msgTypeContent" to item.msgTypeContent,
                                "msgCode" to item.msgCode,
                                "title" to title,
                                "msgContent" to item.msgContent,
                                "actionURL" to item.actionURL,
                                "time" to item.time,
                                "dateTime" to item.dateTime,
                                "icon" to item.icon,
                                "attachPics" to item.attachPics,
                                "attachVideos" to item.attachVideos,
                                "attachAudios" to ArrayList(audios),
                                "hasNotRead" to item.isHasNotRead,
                                "alarmType" to item.alarmType,
                                "isExpirePics" to item.isExpirePics,
                                "isExpireVideos" to item.isExpireVideos,
                                "encryptKey" to item.encryptKey,
                                "extendParams" to item.extendParams,
                                "imageRotate" to item.imageRotate
                            )
                        }

                        Log.d("TuyaMsg", "✅ getMessagesByMsgSrcId messages=${messages.size}")
                        result.success(messages)
                    }

                    override fun onError(errorCode: String?, errorMessage: String?) {
                        Log.e("TuyaMsg", "❌ getMessagesByMsgSrcId error: code=$errorCode, msg=$errorMessage")
                        result.error("GET_MESSAGES_BY_SRC_ID_FAILED", errorMessage ?: "Unknown error", null)
                    }
                }
            )
        }

        // Build device map first
        ThingHomeSdk.getHomeManagerInstance().queryHomeList(object : IThingGetHomeListCallback {
            override fun onSuccess(homes: List<HomeBean>) {
                if (homes.isEmpty()) {
                    Log.w("TuyaMsg", "ℹ️ No homes -> skip device enrichment")
                    proceedWithMessages()
                    return
                }

                var pending = homes.size
                homes.forEach { home ->
                    ThingHomeSdk.newHomeInstance(home.homeId).getHomeDetail(object :
                        IThingHomeResultCallback {
                        override fun onSuccess(bean: HomeBean?) {
                            val roomsById: Map<Long, String> = (bean?.rooms ?: emptyList<RoomBean>())
                                .associate { it.roomId to (it.name ?: "") }

                            val deviceListMap = bean?.deviceList?.map { device ->
                                mapOf(
                                    "devId" to device.devId,
                                    "deviceName" to (device.name ?: device.getName() ?: ""),
                                    "iconUrl" to device.iconUrl,
                                    "isOnline" to device.isOnline,
                                    "category" to device.categoryCode,
                                    "productId" to device.productId,
                                )
                            } ?: emptyList()

                            (bean?.deviceList ?: emptyList<DeviceBean>()).forEach { d ->
                                val roomId = try {
                                    ThingHomeSdk.getDataInstance().getDeviceRoomBean(d.devId)?.roomId ?: 0L
                                } catch (_: Throwable) { 0L }

                                val deviceNameFromList = deviceListMap.find {
                                    it["devId"] == d.devId
                                }?.get("deviceName") as? String ?: ""

                                devMap[d.devId] = mutableMapOf<String, Any?>(
                                    "devId" to d.devId,
                                    "deviceList" to deviceListMap,
                                    "name" to (d.name ?: d.getName() ?: ""),
                                    "deviceName" to deviceNameFromList.ifEmpty { d.name ?: d.getName() ?: "" },
                                    "iconUrl" to (d.iconUrl ?: ""),
                                    "uiName" to d.uiName,
                                    "homeId" to home.homeId,
                                    "homeName" to (bean?.name ?: ""),
                                    "roomId" to roomId,
                                    "roomName" to (roomsById[roomId] ?: "")
                                )
                            }

                            pending -= 1
                            if (pending == 0) {
                                Log.d("TuyaMsg", "🔎 Device map built: ${devMap.size} devices")
                                proceedWithMessages()
                            }
                        }

                        override fun onError(errorCode: String, errorMsg: String) {
                            Log.e("TuyaMsg", "⚠️ getHomeDetail failed: $errorCode - $errorMsg")
                            pending -= 1
                            if (pending == 0) proceedWithMessages()
                        }
                    })
                }
            }

            override fun onError(errorCode: String, errorMsg: String) {
                Log.e("TuyaMsg", "⚠️ queryHomeList failed: $errorCode - $errorMsg")
                proceedWithMessages()
            }
        })
    }
}
