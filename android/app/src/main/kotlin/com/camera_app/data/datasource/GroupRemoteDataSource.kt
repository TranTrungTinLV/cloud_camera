import android.util.Log
import com.thingclips.smart.group.manager.GroupInitBuilder
import com.thingclips.smart.group.manager.GroupOperateBuilder
import com.thingclips.smart.group.manager.ThingGroupBizKit
import com.thingclips.smart.group.manager.bean.GroupInfo
import com.thingclips.smart.group.manager.bean.GroupResult
import com.thingclips.smart.group.manager.callback.FailureCallback
import com.thingclips.smart.group.manager.callback.ProcessCallback
import com.thingclips.smart.group.manager.callback.QueryDeviceCallback
import com.thingclips.smart.group.manager.callback.SuccessCallback
import com.thingclips.smart.home.sdk.ThingHomeSdk
import io.flutter.plugin.common.MethodChannel

class GroupRemoteDataSource {
    fun fetchDeviceListBiz(homeId: Long, devId: String, result: MethodChannel.Result) {
        // Khởi tạo builder với devId
        val initBuilder = GroupInitBuilder.Builder()
            .setDevId(devId)
            .build()
        // Lấy groupBizManager theo homeId + initBuilder
        val bizManager = ThingGroupBizKit.getGroupBizManager(homeId, initBuilder)
        // Tạo operateBuilder với callback
        val operateBuilder = GroupOperateBuilder.Builder()
            .setQueryDeviceCallback(object : QueryDeviceCallback {
                override fun result(list: List<GroupInfo>) {
                    val mapped = list.map {
                        mapOf(
                            "devId" to it.devId,
                            "devName" to it.devName,
                            "isChecked" to it.isChecked,
                            "nodeId" to it.nodeId,
                            "isOnline" to it.isOnline,
                            "productId" to it.productId,
                            "iconUrl" to it.iconUrl,
                            "belongHomeName" to it.belongHomeName,
                            "belongRoomName" to it.belongRoomName
                        )
                    }
                    Log.d("TuyaGroup", "📦 Fetched ${mapped.size} devices for devId=$devId: $mapped")
                    result.success(mapOf("devices" to mapped))
                }
            })
            .setFailureCallback(object : FailureCallback {
                override fun onError(
                    errorCode: String?,
                    errorMessage: String?,
                    groupId: Long,
                    failDevices: List<GroupResult>?
                ) {
                    result.error("FETCH_DEVICE_LIST_FAILED", "$errorCode: $errorMessage", null)
                }
            })
            .build()
        // Gọi fetchDeviceList
        bizManager.fetchDeviceList(operateBuilder)
    }
    fun createOrUpdateGroupBiz(
        homeId: Long,
        devId: String,
        allSelectDeviceList: List<String>,
        result: MethodChannel.Result
    ) {
        Log.d("TuyaGroup BizBundle SDK", "🚀 createOrUpdateGroupBiz called with homeId=$homeId, devId=$devId")

        // 1. Lấy group list
        val groups = ThingHomeSdk.getDataInstance().getHomeGroupList(homeId)
        val targetGroup = groups?.firstOrNull() // 👉 luôn lấy groupId đầu tiên

        if (targetGroup != null) {
            Log.d("TuyaGroup BizBundle SDK", "🔄 Group exist → update groupId=${targetGroup.id}")
            val initBuilder = GroupInitBuilder.Builder()
                .setGroupId(targetGroup.id)
                .build()
            val bizManager = ThingGroupBizKit.getGroupBizManager(homeId, initBuilder)

            val updateBuilder = GroupOperateBuilder.Builder()
                .setAllSelectDeviceList(allSelectDeviceList)
                .setSuccessCallback(object : SuccessCallback {
                    override fun result(groupId: Long, failDevices: List<GroupResult>?) {
                        result.success(
                            mapOf(
                                "groupId" to groupId,
                                "updated" to true,
                                "failed" to (failDevices?.map { it.devId } ?: emptyList())
                            )
                        )
                    }
                })
                .setFailureCallback(object : FailureCallback {
                    override fun onError(
                        errorCode: String?,
                        errorMessage: String?,
                        groupId: Long,
                        failDevices: List<GroupResult>?
                    ) {
                        result.error("UPDATE_GROUP_FAILED", "$errorCode: $errorMessage", null)
                    }
                })
                .build()

            bizManager.updateGroup(updateBuilder)

        } else {
            Log.d("TuyaGroup", "🆕 Không có group nào → tạo mới")
            val initBuilder = GroupInitBuilder.Builder()
                .setDevId(devId)
                .build()
            val bizManager = ThingGroupBizKit.getGroupBizManager(homeId, initBuilder)

            val createBuilder = GroupOperateBuilder.Builder()
                .setGroupName("My Camera Group")
                .setAllSelectDeviceList(allSelectDeviceList)
                .setSuccessCallback(object : SuccessCallback {
                    override fun result(groupId: Long, failDevices: List<GroupResult>?) {
                        result.success(
                            mapOf(
                                "groupId" to groupId,
                                "created" to true,
                                "failed" to (failDevices?.map { it.devId } ?: emptyList())
                            )
                        )
                    }
                })
                .setFailureCallback(object : FailureCallback {
                    override fun onError(
                        errorCode: String?,
                        errorMessage: String?,
                        groupId: Long,
                        failDevices: List<GroupResult>?
                    ) {
                        result.error("CREATE_GROUP_FAILED", "$errorCode: $errorMessage", null)
                    }
                })
                .build()

            bizManager.createGroup(createBuilder)
        }
    }
    fun dismissGroupBiz(
        homeId: Long,
        groupId: Long,
        result: MethodChannel.Result
    ) {
        val initBuilder = GroupInitBuilder.Builder()
            .setGroupId(groupId)
            .build()

        val bizManager = ThingGroupBizKit.getGroupBizManager(homeId, initBuilder)
        val operateBuilder = GroupOperateBuilder.Builder()
            .setGroupId(groupId)
            .setSuccessCallback(object : SuccessCallback {
                override fun result(groupId: Long, failDevices: List<GroupResult>?) {
                    Log.d("TuyaGroup", "✅ Group dismissed successfully: $groupId")
                    result.success(
                        mapOf(
                            "success" to true,
                            "groupId" to groupId,
                            "failed" to (failDevices?.map { it.devId } ?: emptyList())
                        )
                    )
                }
            })
            .setFailureCallback(object : FailureCallback {
                override fun onError(
                    errorCode: String?,
                    errorMessage: String?,
                    groupId: Long,
                    failDevices: List<GroupResult>?
                ) {
                    Log.e("TuyaGroup", "❌ Failed to dismiss group $groupId: $errorCode - $errorMessage")
                    result.error("DISMISS_GROUP_FAILED", "$errorCode: $errorMessage", null)
                }
            })
            .build()

        bizManager.dismissGroup(operateBuilder)
    }
    fun updateGroupBiz(
        homeId: Long,
        groupId: Long,
        allSelectDeviceList: List<String>,
        result: MethodChannel.Result
    ) {
        val initBuilder = GroupInitBuilder.Builder()
            .setGroupId(groupId)
            .build()

        val bizManager = ThingGroupBizKit.getGroupBizManager(homeId, initBuilder)

        val operateBuilder = GroupOperateBuilder.Builder()
            .setAllSelectDeviceList(allSelectDeviceList)
            .setSuccessCallback(object : SuccessCallback {
                override fun result(groupId: Long, failDevices: List<GroupResult>?) {
                    result.success(
                        mapOf(
                            "groupId" to groupId,
                            "failed" to (failDevices?.map { it.devId } ?: emptyList())
                        )
                    )
                }
            })
            .setProcessCallback(object : ProcessCallback {
                override fun result(process: Int, size: Int) {
                    Log.d("TuyaGroup", "Update progress: $process / $size")
                }
            })
            .setFailureCallback(object : FailureCallback {
                override fun onError(
                    errorCode: String?,
                    errorMessage: String?,
                    groupId: Long,
                    failDevices: List<GroupResult>?
                ) {
                    result.error("UPDATE_GROUP_FAILED", "$errorCode: $errorMessage", null)
                }
            })
            .build()

        bizManager.updateGroup(operateBuilder)
    }
}