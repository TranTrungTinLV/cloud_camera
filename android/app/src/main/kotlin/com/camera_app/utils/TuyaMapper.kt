import android.util.Log
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.home.sdk.ThingHomeSdk
import com.thingclips.smart.sdk.bean.DeviceBean

object TuyaMapper {
    fun toFlutterSafe(value: Any?): Any? = when (value) {
        null -> null
        is Char -> value.toString()                 // 🔑 'h' -> "h"
        is CharSequence -> value.toString()
        is CharArray -> String(value)
        is Boolean, is Int, is Long, is Double, is String -> value
        is Enum<*> -> value.name
        is java.util.Date -> value.time
        is Map<*, *> -> buildMap<String, Any?> {
            value.forEach { (k, v) -> put(k?.toString() ?: "null", toFlutterSafe(v)) }
        }
        is List<*> -> value.map { toFlutterSafe(it) }
        is org.json.JSONObject -> {
            val map = mutableMapOf<String, Any?>()
            val keys = value.keys()
            while (keys.hasNext()) {
                val k = keys.next()
                map[k] = toFlutterSafe(value.opt(k))
            }
            map
        }
        is org.json.JSONArray -> (0 until value.length()).map { idx -> toFlutterSafe(value.opt(idx)) }
        else -> value.toString()                    // fallback an toàn
    }
     fun modelToDict(deviceModel: DeviceBean): Map<String, Any?> {
        val roomId = ThingHomeSdk.getDataInstance().getDeviceRoomBean(deviceModel.devId)?.roomId
        val groupList = ThingHomeSdk.getDataInstance().getDeviceRoomBean(deviceModel.devId)?.groupList?.map { group ->
            mapOf("groupId" to group.id, "name" to group.name)
        }
        Log.d("groupList", "kết quả groupList: ${groupList}")
//        logFullObject("TuyaDebug", "Full DeviceBean", deviceModel)
        val device = hashMapOf<String, Any?>()
        val dpHelper = ThingIPCSdk.createIPCDpHelper(deviceModel.devId)
        val dps = deviceModel.getDps()             // Map<dpId, value>
        val dpCodes = mutableMapOf<String, String>()   // Map<dpId, dpCode>
        val dpCodeToValue = mutableMapOf<String, Any?>()

        dps.forEach { (dpId, value) ->
            val dpCode = dpHelper.getDPCodeById(dpId)
            dpCodes[dpId] = dpCode
            val currentValue = try {
                dpHelper.getCurrentValue(dpCode, Any::class.java)
            } catch (e: Exception) {
                null // nếu fail thì bỏ qua
            }

            dpCodeToValue[dpCode] = currentValue
            Log.d("TuyaDP", "🧠 dpId=$dpId | dpCode=$dpCode | value=$currentValue")
        }
        device["uiName"] = deviceModel.uiName
        device["devId"] = deviceModel.devId
        device["name"] = deviceModel.getName()
        device["iconUrl"] = deviceModel.getIconUrl()
        device["meta"] = deviceModel.meta
        device["isOnline"] = deviceModel.isOnline
        device["isCloudOnline"] = deviceModel.isCloudOnline
        device["isLocalOnline"] = deviceModel.isLocalOnline
        device["groupList"] = groupList
        device["isShare"] = deviceModel.getIsShare()
        device["dps"] = deviceModel.getDps()
        device["dpCodes"] = deviceModel.getDpCodes()
        device["productId"] = deviceModel.getProductId()
        device["supportGroup"] = deviceModel.isSupportGroup
        device["gwType"] = deviceModel.getGwType()
        device["pv"] = deviceModel.getPv()
        device["latitude"] = deviceModel.getLat()
        device["longitude"] = deviceModel.getLon()
        device["localKey"] = deviceModel.getLocalKey()
        device["uuid"] = deviceModel.getUuid()
        device["roomId"] = roomId ?: 0
        device["timezoneId"] = deviceModel.timezoneId
        device["nodeId"] = deviceModel.nodeId
        device["parentId"] = deviceModel.parentId
        device["devKey"] = deviceModel.devKey
        device["homeDisplayOrder"] = deviceModel.homeDisplayOrder
        device["sharedTime"] = deviceModel.sharedTime
        device["accessType"] = deviceModel.accessType
        device["schema"] = deviceModel.getSchema()
        device["category"] = deviceModel.productBean.category

        device["categoryCode"] = deviceModel.categoryCode
        device["cadv"] = deviceModel.cadv
        device["dpName"] = deviceModel.dpName
        device["productVer"] = deviceModel.getProductVer()
        device["uiId"] = deviceModel.getUi()
        device["ip"] = deviceModel.ip
        device["mac"] = deviceModel.mac
        device["rssi"] = deviceModel.meta
        return device
    }
}