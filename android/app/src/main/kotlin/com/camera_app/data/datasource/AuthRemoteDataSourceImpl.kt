package com.camera_app.data.datasource

import GroupRemoteDataSource
import android.content.Context
import android.graphics.Bitmap
import android.net.Uri
import android.util.Log
import com.camera_app.presentation.EventChannelHandler
import com.thingclips.smart.android.ble.api.ScanDeviceBean
import com.thingclips.smart.android.camera.sdk.ThingIPCSdk
import com.thingclips.smart.android.camera.sdk.api.IThingCameraMessage
import com.thingclips.smart.home.sdk.ThingHomeSdk
import com.thingclips.smart.home.sdk.api.IThingHomeChangeListener
import com.thingclips.smart.home.sdk.api.IThingHomeStatusListener
import com.thingclips.smart.home.sdk.bean.HomeBean
import com.thingclips.smart.home.sdk.builder.ThingCameraActivatorBuilder
import com.thingclips.smart.home.sdk.callback.IThingGetHomeListCallback
import com.thingclips.smart.home.sdk.callback.IThingHomeResultCallback
import com.thingclips.smart.home.sdk.callback.IThingResultCallback
import com.thingclips.smart.sdk.api.IResultCallback
import com.thingclips.smart.sdk.api.IThingActivator
import com.thingclips.smart.sdk.api.IThingCameraDevActivator
import com.thingclips.smart.sdk.api.IThingDataCallback
import com.thingclips.smart.sdk.api.IThingSmartCameraActivatorListener
import com.thingclips.smart.sdk.bean.DeviceBean
import com.thingclips.smart.sdk.bean.GroupBean
import com.thingclips.smart.sdk.bean.message.DeviceAlarmNotDisturbVO
import com.thingclips.smart.sdk.bean.message.NodisturbDevicesBean
import com.thingclips.smart.sdk.bean.push.PushStatusBean
import com.thingclips.smart.sdk.bean.push.PushType
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel


class AuthRemoteDataSourceImpl(private val context: Context,private val messenger: BinaryMessenger,private val pairingEventSink: EventChannel.EventSink?, private  val pairingResultSink: EventChannel.EventSink?) : AuthRemoteDataSource {
    private var mThingActivator: IThingCameraDevActivator? = null
    private var mQRCodeActivator: IThingActivator? = null
    private var cameraMessage: IThingCameraMessage? = null
    private val userInfoDataSource = UserInfoRemoteDataSource()
    private val deviceRemoteDataSource = DeviceRemoteDataSource()
    private val homeRemoteDataSource = HomeRemoteDataSource()
    private val shareRemoteDataSource = ShareRemoteDataSource()
    private val getAllMessageRemoteDataSource = GetAllMessageRemoteDataSource()
    private val pairingRemoteDataSource = PairingRemoteDataSource(context,pairingEventSink,pairingResultSink,messenger)
    private val userRemoteDataSource = UserRemoteDataSource(context)


    init {
        ThingHomeSdk.getHomeManagerInstance().registerThingHomeChangeListener(object :
            IThingHomeChangeListener {
            override fun onHomeAdded(homeId: Long) {
                Log.d("TuyaMQTT", "🏠 Home added: $homeId")
                pairingEventSink?.success(mapOf("event" to "home_added", "homeId" to homeId))
            }

            override fun onSharedDeviceList(sharedDeviceList: MutableList<DeviceBean>?) {
                Log.d("TuyaMQTT", "📤 Shared device list changed")
                pairingEventSink?.success(mapOf("event" to "shared_device_changed"))
            }

            override fun onSharedGroupList(sharedGroupList: MutableList<GroupBean>?) {
                Log.d("TuyaMQTT", "📤 Shared group list changed: size=${sharedGroupList?.size ?: 0}")
            }

            override fun onServerConnectSuccess() {
                Log.d("TuyaMQTT", "🔌 MQTT Connected")
                pairingEventSink?.success(mapOf("event" to "server_connected"))
                fetchHomesAndDevices()
            }

            override fun onHomeRemoved(homeId: Long) {}
            override fun onHomeInfoChanged(homeId: Long) {}
            override fun onHomeInvite(homeId: Long, homeName: String?) {}
        })
    }
//    ! Send verify code
    override suspend fun sendVerifyCode(email: String, countryCode: String, type: Int): Result<Unit> {
        return userRemoteDataSource.sendVerifyCode(email, countryCode, type)
    }
// verifyCode
    override suspend fun verifyCode(email: String, countryCode: String, code: String, type: Int): Result<Unit> {
        return userRemoteDataSource.verifyCode(email, countryCode, code, type)
    }

//   loginWithGoogle
suspend fun loginWithGoogle(countryCode: String, idToken: String): Result<Map<String, Any>>{ return userRemoteDataSource.loginWithGoogle(countryCode,idToken)}

// loginFacebook
suspend fun loginFacebook(countryCode: String, idToken: String): Result<Map<String, Any>>{ return userRemoteDataSource.loginFacebook(countryCode,idToken)}

// registerWithEmail
    override suspend fun register(email: String, password: String, countryCode: String, code: String): Result<Unit> {
        return userRemoteDataSource.register(email, password, countryCode, code)
    }
//LoginWithEmail
    override suspend fun login(email: String, password: String, countryCode: String): Result<Map<String,Any>> {
        return userRemoteDataSource.login(email, password, countryCode)
    }

    override suspend fun resetpasswordWithEmail(countryCode: String,email: String, emailCode: String, newPassword: String): Result<Unit> {
        return userRemoteDataSource.resetpasswordWithEmail(countryCode, email, emailCode, newPassword)
    }
    override suspend fun updateNickname(nickname: String): Result<Unit> {
        return userInfoDataSource.updateNickname(nickname)
    }
    override suspend fun renameDevice(devId: String, newName: String): Result<Unit> {
        return deviceRemoteDataSource.renameDevice(devId,newName)
    }


     suspend fun removeDevice(devId: String): Result<Unit> {
         Log.d("TuyaRemove", "🔹 Bắt đầu xoá thiết bị: $devId")
        return deviceRemoteDataSource.removeDevice(devId)
    }
    override suspend fun getUserInfo(): Result<Map<String, Any>> {
        return userInfoDataSource.getUserInfo()
    }
    override suspend fun updateUserLocation(lat: Double, lon: Double): Result<Unit> {
        return userRemoteDataSource.updateUserLocation(lat, lon)
    }

//    ! Xoá tài khoản
    override suspend fun cancelAccount(): Result<Unit> {
        return userRemoteDataSource.cancelAccount()
}
    override suspend fun logout(): Result<Unit> {
        return userRemoteDataSource.logout()
    }

    override suspend fun addHomeWithName(
        name: String,
        lat: Double,
        lon: Double,
        geoName: String,
        rooms: List<String>
    ): Result<Long> {
        return homeRemoteDataSource.addHomeWithName(name, lat, lon, geoName, rooms)
    }


    fun addOrUpdateGroup(
        homeId: Long,
        productId: String,
        groupName: String,
        selectedDeviceIds: List<String>,
        result: MethodChannel.Result
    ) {
        val homeInstance = ThingHomeSdk.newHomeInstance(homeId)

        // 1. Gọi getHomeDetail để lấy groupList hiện tại
        homeInstance.getHomeDetail(object : IThingHomeResultCallback {
            override fun onSuccess(bean: HomeBean?) {
                if (bean == null) {
                    result.error("HOME_DETAIL_FAILED", "HomeBean is null", null)
                    return
                }

                val groups = bean.groupList
                val existingGroup = groups?.firstOrNull { it.productId == productId }

                if (existingGroup != null) {
                    // 2. Nếu group đã tồn tại → update group đó
                    Log.d("TuyaGroup DeviceControl", "📦 Group tồn tại: ${existingGroup.id}, update deviceIds=$selectedDeviceIds")

                    ThingHomeSdk.newGroupInstance(existingGroup.id).updateDeviceList(
                        selectedDeviceIds,
                        object : IResultCallback {
                            override fun onSuccess() {
                                Log.d("TuyaGroup", "✅ Group updated successfully")
                                result.success(mapOf("groupId" to existingGroup.id, "updated" to true))
                            }

                            override fun onError(code: String, error: String) {
                                Log.e("TuyaGroup", "❌ Update group failed: $code - $error")
                                result.error("UPDATE_GROUP_FAILED", "$code: $error", null)
                            }
                        }
                    )
                } else {
                    // 3. Nếu chưa có group → tạo mới
                    Log.d("TuyaGroup", "🚀 Chưa có group nào, tạo mới cho productId=$productId")
                    homeInstance.createGroup(
                        productId,
                        groupName,
                        selectedDeviceIds,
                        object : IThingResultCallback<Long> {
                            override fun onSuccess(groupId: Long) {
                                Log.d("TuyaGroup", "✅ Group created: $groupId")
                                result.success(mapOf("groupId" to groupId, "created" to true))
                            }

                            override fun onError(errorCode: String, errorMsg: String) {
                                Log.e("TuyaGroup", "❌ Create group failed: $errorCode - $errorMsg")
                                result.error("CREATE_GROUP_FAILED", "$errorCode: $errorMsg", null)
                            }
                        }
                    )
                }
            }

            override fun onError(errorCode: String, errorMsg: String) {
                result.error("HOME_DETAIL_FAILED", "$errorCode: $errorMsg", null)
            }
        })
    }

    fun createGroup(
        homeId: Long,
        productId: String,
        groupName: String,
        selectedDeviceIds: List<String>,
        result: MethodChannel.Result
    ) {
        Log.d("TuyaGroup", "🚀 createGroup called, homeId=$homeId, productId=$productId, devices=$selectedDeviceIds")

        ThingHomeSdk.newHomeInstance(homeId).createGroup(
            productId,
            groupName,
            selectedDeviceIds,
            object : IThingResultCallback<Long> {
                override fun onSuccess(groupId: Long) {
                    Log.d("TuyaGroup", "✅ Group created successfully, groupId=$groupId")
                    result.success(mapOf("groupId" to groupId, "name" to groupName))
                }

                override fun onError(errorCode: String, errorMsg: String) {
                    Log.e("TuyaGroup", "❌ Failed to create group: $errorCode - $errorMsg")
                    result.error("CREATE_GROUP_FAILED", "$errorCode: $errorMsg", null)
                }
            }
        )
    }

    fun updateGroup(
        groupId: Long,
        deviceIds: List<String>,
        result: MethodChannel.Result
    ) {
        Log.d("TuyaGroup", "🚀 updateGroup called, groupId=$groupId, devices=$deviceIds")

        ThingHomeSdk.newGroupInstance(groupId).updateDeviceList(
            deviceIds,
            object : IResultCallback {
                override fun onSuccess() {
                    Log.d("TuyaGroup", "✅ Group updated successfully, groupId=$groupId")
                    result.success(mapOf("success" to true))
                }

                override fun onError(code: String, error: String) {
                    Log.e("TuyaGroup", "❌ Failed to update group: $code - $error")
                    result.error("UPDATE_GROUP_FAILED", "$code: $error", null)
                }
            }
        )
    }

//    //////////Sharing Device
fun createShareInfo(
    resId: String,
    resType: Int,
    spaceId: Long,
    shareType: Int,
    shareCount: Int,
    result: MethodChannel.Result
) {
    Log.d("DeviceShare", "🚀 createShareInfo called with resId=$resId, resType=$resType, spaceId=$spaceId, shareType=$shareType, shareCount=$shareCount")
    shareRemoteDataSource.createShareInfo(resId, resType, spaceId, shareType, shareCount, result)
}

    fun shareToUser(
        resId: String,
        resType: Int,
        spaceId: Long,
        userAccount: String,
        result: MethodChannel.Result
    ) {
        shareRemoteDataSource.shareToUser(resId, resType, spaceId, userAccount, result)
    }


    // Check link validity
    fun parseShortLinkAvailability(code: String, result: MethodChannel.Result) {
        shareRemoteDataSource.parseShortLinkAvailability(code, result)
    }

    // Parse link → get info
    fun parseSharedDeviceLinkResult(code: String, result: MethodChannel.Result) {
        shareRemoteDataSource.parseSharedDeviceLinkResult(code, result)
    }

    // Accept share
    fun acceptShare(code: String, result: MethodChannel.Result) {
        shareRemoteDataSource.acceptShare(code, result)
    }

    fun getShareReceivedUserList(result: MethodChannel.Result) {
        shareRemoteDataSource.getShareReceivedUserList(result)
    }

    fun getSharerInfoDetail(memberId: Long, result: MethodChannel.Result) {
        shareRemoteDataSource.getSharerInfoDetail(memberId,result)
    }
    fun removeReceiver(
        memberId: Long,
        resId: String,
        resType: Int,
        result: MethodChannel.Result
    ) {
        shareRemoteDataSource.removeReceiver(memberId, resId, resType, result)
    }
    fun getReceivers(
        resId: String,
        resType: Int,
        page: Int,
        pageSize: Int,
        result: MethodChannel.Result
    ) {
        shareRemoteDataSource.getReceivers(resId, resType, page, pageSize, result)
    }

    fun isSupportDeviceShare(
        resId: String,
        resType: Int,

        result: MethodChannel.Result
    ) {
        shareRemoteDataSource.isSupportDeviceShare(resId, resType,result)
    }



    fun deleteSharedContact(
        uid: String,
        result: MethodChannel.Result
    ) {
        shareRemoteDataSource.deleteSharedContact(uid,result)
    }

    fun querySharedCount(resId: String,shareType: Int,result: MethodChannel.Result){
        shareRemoteDataSource.querySharedCount(resId, shareType, result)
    }

    fun renameReceivedShareNickName(memberId: Long, name:String,result: MethodChannel.Result){
        shareRemoteDataSource.renameReceivedShareNickName(memberId, name, result)
    }

    fun getSharerName(resId: String, resType:Int,result: MethodChannel.Result){
        shareRemoteDataSource.getSharerName(resId, resType, result)
    }
    // ---------------------- FETCH DEVICE GROUP ----------------------
    fun fetchDeviceListBiz(homeId: Long, devId: String, result: MethodChannel.Result) {
        val groupDataSource = GroupRemoteDataSource()
        groupDataSource.fetchDeviceListBiz(homeId, devId,result)
    }
    // ---------------------- CREATE GROUP ----------------------
    fun createOrUpdateGroupBiz(
        homeId: Long,
        devId: String,
        devices: List<String>,
        result: MethodChannel.Result
    ) {
        val groupDataSource = GroupRemoteDataSource()
        groupDataSource.createOrUpdateGroupBiz(homeId, devId, devices, result)
    }
    // ---------------------- DELETE GROUP ----------------------
    fun dismissGroupBiz(
        homeId: Long,
        groupId: Long,
        result: MethodChannel.Result
    ) {
        val groupDataSource = GroupRemoteDataSource()
        groupDataSource.dismissGroupBiz(homeId, groupId, result)
    }
    // ---------------------- UPDATE GROUP ----------------------
    fun updateGroupBiz(
        homeId: Long,
        groupId: Long,
        allSelectDeviceList: List<String>,
        result: MethodChannel.Result
    ) {
        val groupDataSource = GroupRemoteDataSource()
        groupDataSource.updateGroupBiz(homeId,groupId,allSelectDeviceList, result)
    }

//==================================================================================================================================================================================================================

    // ======================== PUSH MESSAGE TOÀN CỤC ========================
    // Kiểm tra trạng thái push tổng
    fun getPushStatus(result: MethodChannel.Result) {
        Log.d("getPushStatus","gọi getPushStatus")
        ThingHomeSdk.getPushInstance().getPushStatus(object : IThingResultCallback<PushStatusBean> {
            override fun onSuccess(bean: PushStatusBean?) {
                Log.d("getPushStatus","gọi getPushStatus thành công ${bean?.isPushEnable}")

                result.success(
                    true
                )
            }

            override fun onError(code: String?, msg: String?) {
                Log.d("getPushStatus","gọi getPushStatus thất bại $code - $msg")
                result.error("PUSH_STATUS_FAILED", msg, null)
            }
        })
    }

    // Bật/tắt toàn bộ push
    fun setPushStatus(isOpen: Boolean, result: MethodChannel.Result) {
        Log.d("setPushStatus","gọi setPushStatus isOpen = $isOpen")
        ThingHomeSdk.getPushInstance().setPushStatus(isOpen, object : IThingDataCallback<Boolean> {
            override fun onSuccess(r: Boolean?) {
                Log.d("setPushStatus","setPushStatus thành công")
                result.success(r == true)
            }
            override fun onError(code: String?, msg: String?) {
                Log.d("setPushStatus","setPushStatus thất bại $code - $msg")
                result.error("SET_PUSH_FAILED", msg, null)
            }
        })
    }

    fun getDevicePushStatus(result: MethodChannel.Result) {
        Log.d("getDevicePushStatus","gọi getDevicePushStatus")
        ThingHomeSdk.getPushInstance().getPushStatusByType(PushType.PUSH_ALARM, object : IThingDataCallback<Boolean> {
            override fun onSuccess(r: Boolean?) {
                Log.d("getDevicePushStatus","gọi getDevicePushStatus Thành công")

                result.success(r == true) }
            override fun onError(code: String?, msg: String?) {
                Log.d("getDevicePushStatus","gọi getDevicePushStatus thất bại $code - $msg")
                result.error("PUSH_TYPE_FAILED", msg, null)
            }
        })
    }

    fun setDevicePushStatus(isOpen: Boolean, result: MethodChannel.Result) {
        ThingHomeSdk.getPushInstance().setPushStatusByType(PushType.PUSH_ALARM, isOpen, object: IThingDataCallback<Boolean> {
            override fun onSuccess(r: Boolean?) { result.success(r == true) }
            override fun onError(code: String?, msg: String?) {

                result.error("SET_PUSH_TYPE_FAILED", msg, null)
            }
        })
    }

    fun setDevicePushStatusSystem(isOpen: Boolean, result: MethodChannel.Result) {
        ThingHomeSdk.getPushInstance().setPushStatusByType(PushType.PUSH_ALARM_SYSTEM, isOpen, object: IThingDataCallback<Boolean> {
            override fun onSuccess(r: Boolean?) {
                Log.d("DevicePushStatusSystem","kết quả trả về là: $r")

                result.success(r == true) }
            override fun onError(code: String?, msg: String?) {

                result.error("SET_PUSH_TYPE_FAILED", msg, null)
            }
        })
    }

    fun getDevicePushStatusSystem(result: MethodChannel.Result) {
        ThingHomeSdk.getPushInstance().getPushStatusByType(PushType.PUSH_ALARM_SYSTEM, object : IThingDataCallback<Boolean> {
            override fun onSuccess(r: Boolean?) { result.success(r == true) }
            override fun onError(code: String?, msg: String?) {
                result.error("PUSH_ALARM_SYSTEM_FAILED", msg, null)
            }
        })
    }


    fun setDevicePushNotify(isOpen: Boolean, result: MethodChannel.Result) {
        ThingHomeSdk.getPushInstance().setPushStatusByType(PushType.PUSH_NOTIFY, isOpen, object: IThingDataCallback<Boolean> {
            override fun onSuccess(r: Boolean?) { result.success(r == true) }
            override fun onError(code: String?, msg: String?) {

                result.error("SET_PUSH_TYPE_FAILED", msg, null)
            }
        })
    }

    fun setDevicePushSms(isOpen: Boolean, result: MethodChannel.Result) {
        ThingHomeSdk.getPushInstance().setPushStatusByType(PushType.PUSH_ALARM_SMS, isOpen, object: IThingDataCallback<Boolean> {
            override fun onSuccess(r: Boolean?) { result.success(r == true) }
            override fun onError(code: String?, msg: String?) {

                result.error("SET_PUSH_TYPE_FAILED", msg, null)
            }
        })
    }

    fun setDevicePushMarketing(isOpen: Boolean, result: MethodChannel.Result) {
        ThingHomeSdk.getPushInstance().setPushStatusByType(PushType.PUSH_MARKETING, isOpen, object: IThingDataCallback<Boolean> {
            override fun onSuccess(r: Boolean?) { result.success(r == true) }
            override fun onError(code: String?, msg: String?) {

                result.error("SET_PUSH_TYPE_FAILED", msg, null)
            }
        })
    }

    fun getDevicePushMarketing( result: MethodChannel.Result) {
        ThingHomeSdk.getPushInstance().getPushStatusByType(PushType.PUSH_MARKETING, object : IThingDataCallback<Boolean> {
            override fun onSuccess(r: Boolean?) { result.success(r == true) }
            override fun onError(code: String?, msg: String?) {
                result.error("PUSH_TYPE_FAILED", msg, null)
            }
        })
    }


    // Kiểm tra trạng thái push theo loại
    fun getFamilyPushStatus(result: MethodChannel.Result) {
        ThingHomeSdk.getPushInstance().getPushStatusByType(PushType.PUSH_FAMILY, object : IThingDataCallback<Boolean> {
            override fun onSuccess(r: Boolean?) { result.success(r == true) }
            override fun onError(code: String?, msg: String?) {
                result.error("PUSH_TYPE_FAILED", msg, null)
            }
        })
    }



    // Bật/tắt push theo loại
    fun setFamilyPushStatus(isOpen: Boolean, result: MethodChannel.Result) {
        ThingHomeSdk.getPushInstance().setPushStatusByType(PushType.PUSH_FAMILY, isOpen, object: IThingDataCallback<Boolean> {
            override fun onSuccess(r: Boolean?) { result.success(r == true) }
            override fun onError(code: String?, msg: String?) {
                result.error("SET_PUSH_TYPE_FAILED", msg, null)
            }
        })
    }
// ======================== DO NOT DISTURB (DND) ========================

    // Lấy danh sách DND định kỳ
    fun getDNDList(result: MethodChannel.Result) {
        ThingHomeSdk.getMessageInstance().getDNDList(object : IThingDataCallback<ArrayList<DeviceAlarmNotDisturbVO>> {
            override fun onSuccess(list: ArrayList<DeviceAlarmNotDisturbVO>?) {
                val mapped = list?.map { mapOf("id" to it.id, "startTime" to it.startTime, "endTime" to it.endTime) }
                result.success(mapped)
            }
            override fun onError(code: String?, msg: String?) {
                result.error("GET_DND_FAILED", msg, null)
            }
        })
    }

    // Lấy danh sách DND một lần
    fun getOnceDNDList(callback: IThingDataCallback<ArrayList<DeviceAlarmNotDisturbVO>>) {
        ThingHomeSdk.getMessageInstance().getOnceDNDList(callback)
    }

    // Lấy danh sách thiết bị có DND
    fun getDNDDeviceList(callback: IThingDataCallback<ArrayList<NodisturbDevicesBean>>) {
        ThingHomeSdk.getMessageInstance().getDNDDeviceList(callback)
    }

    // Kiểm tra trạng thái DND on/off
    fun getDeviceDNDSetting(callback: IThingDataCallback<Boolean>) {
        ThingHomeSdk.getMessageInstance().getDeviceDNDSetting(callback)
    }

    // Bật/tắt DND cho push messages
    fun setDeviceDNDSetting(open: Boolean, callback: IThingDataCallback<Boolean>) {
        ThingHomeSdk.getMessageInstance().setDeviceDNDSetting(open, callback)
    }

// ======================== THÊM / XOÁ / SỬA DND ========================

    // Thêm DND định kỳ
    fun addDNDWithStartTime(startTime: String, endTime: String, devIds: String, loops: String, result: MethodChannel.Result) {
        ThingHomeSdk.getMessageInstance().addDNDWithStartTime(startTime, endTime, devIds, loops, object : IThingDataCallback<Long> {
            override fun onSuccess(timerId: Long?) {
                result.success(mapOf("success" to true, "timerId" to timerId))
            }

            override fun onError(code: String?, msg: String?) {
                result.error("ADD_DND_FAILED", msg, null)
            }
        }
        )
    }

    // Thêm DND một lần
    fun addOnceDNDWithStartTime(startTime: String, endTime: String, devIds: String, result: MethodChannel.Result) {
        ThingHomeSdk.getMessageInstance().addOnceDNDWithStartTime(startTime, endTime, devIds, object : IThingDataCallback<Long> {
            override fun onSuccess(timerId: Long?) {
                result.success(mapOf("success" to true, "timerId" to timerId))
            }

            override fun onError(code: String?, msg: String?) {
                result.error("ADD_ONCE_DND_FAILED", msg, null)
            }
        })
    }

    // Xoá DND theo timerId
    fun removeDNDWithTimerId(id: Long, result: MethodChannel.Result) {
        ThingHomeSdk.getMessageInstance().removeDNDWithTimerId(id, object : IThingDataCallback<Boolean> {
            override fun onSuccess(success: Boolean?) {
                result.success(success == true)
            }

            override fun onError(code: String?, msg: String?) {
                result.error("REMOVE_DND_FAILED", msg, null)
            }
        })
    }

    // Sửa DND định kỳ
    fun modifyDNDWithTimerId(timerId: Long, startTime: String, endTime: String, devIds: String, loops: String, result: MethodChannel.Result) {
        ThingHomeSdk.getMessageInstance().modifyDNDWithTimerId(timerId, startTime, endTime, devIds, loops, object : IThingDataCallback<Boolean> {
            override fun onSuccess(success: Boolean?) {
                result.success(success == true)
            }

            override fun onError(code: String?, msg: String?) {
                result.error("MODIFY_DND_FAILED", msg, null)
            }
        })
    }

    // Sửa DND một lần
    fun modifyOnceDNDWithTimerId(timerId: Long, startTime: String, endTime: String, devIds: String, result: MethodChannel.Result) {
        ThingHomeSdk.getMessageInstance().modifyOnceDNDWithTimerId(timerId, startTime, endTime, devIds, object : IThingDataCallback<Boolean> {
            override fun onSuccess(success: Boolean?) {
                result.success(success == true)
            }

            override fun onError(code: String?, msg: String?) {
                result.error("MODIFY_ONCE_DND_FAILED", msg, null)
            }
        })
    }
    fun getAllMessage(offset: Int, limit: Int, result: MethodChannel.Result) {
        Log.d("TuyaMsg", "getAllMessage(offset=$offset, limit=$limit)")
        getAllMessageRemoteDataSource.getAllMessage(offset,limit,result)
    }

    fun getMessagesByMsgSrcId(offset: Int, limit: Int, msgSrcId: String, result: MethodChannel.Result) {
        Log.d("TuyaMsg", "getAllMessage(offset=$offset, limit=$limit)")
        getAllMessageRemoteDataSource.getMessagesByMsgSrcId(offset,limit,msgSrcId,result)
    }


    fun markAllMessages(
        msgType: Int, msgSrcId: String, result: MethodChannel.Result
    ){
        getAllMessageRemoteDataSource.markMessageAsRead(msgType,msgSrcId,result)
    }

    fun deleMessageByIds(
        msgType: Int,
        ids: List<String>?,
        srcIds: List<String>?,
        result: MethodChannel.Result
    ){
        getAllMessageRemoteDataSource.deleteMessageByIds(msgType, ids, srcIds, result)
    }

    fun bulkDeleteMessages(messageIds: List<String>, result: MethodChannel.Result){
        getAllMessageRemoteDataSource.bulkDeleteMessages(messageIds,result)

    }




    fun queryAlertDays(devId: String, year: Int, month: Int, result: MethodChannel.Result) {
       Log.d("TuyaMSG","queryAlertDay")
        getAllMessageRemoteDataSource.queryAlertDays(devId,year,month,result)
    }



    fun getAlertListForDay(
        devId: String,
        startTime: Int,
        msgCodes: List<String>?,
        result: MethodChannel.Result
    ) {
        Log.d("GetAlertListForDay", "GET AlertListForDay")
        getAllMessageRemoteDataSource.getAlertListForDay(devId,startTime, msgCodes, result)
    }

    override suspend fun getToken(homeId: Long): Result<String> {
        return pairingRemoteDataSource.getToken(homeId)
    }

    override suspend fun startConfigWifiDevice(
        ssid: String,
        password: String,
        token: String,
        timeout: Long
    ): Result<String> {
        return pairingRemoteDataSource.startConfigWifiDevice(ssid, password, token, timeout)
    }


    private var qrActivator: IThingCameraDevActivator? = null
    fun startQrPairing(
        ssid: String,
        password: String,
        token: String,
        result: MethodChannel.Result
    ) {
        val builder = ThingCameraActivatorBuilder()
            .setContext(context)
            .setSsid(ssid)
            .setPassword(password)
            .setToken(token)
            .setTimeOut(1200)
            .setListener(object : IThingSmartCameraActivatorListener {
                override fun onQRCodeSuccess(qrcodeUrl: String) {

                }

                override fun onError(errorCode: String, errorMsg: String) {
                    pairingEventSink?.success(
                        mapOf(
                            "status" to "failed",
                            "errorCode" to errorCode,
                            "errorMessage" to errorMsg
                        )
                    )
                }

                override fun onActiveSuccess(devResp: DeviceBean) {
                    Log.d("activeSuccess","Đã nhận kích hoạt nè")
                    val event = mapOf(
                        "status" to "success",
                        "deviceId" to devResp.devId,
                        "deviceName" to devResp.name,
                        "ssid" to ssid,
                        "password" to password,
                        "token" to token,
                        "errorMessage" to "",
                        "iconUrl" to (devResp.iconUrl ?: "")
                    )
                    pairingEventSink?.success(event)
                }
            })

        qrActivator = ThingHomeSdk.getActivatorInstance().newCameraDevActivator(builder)
        qrActivator?.start() // 👈 Quan trọng

        // Trả kết quả ngay để Dart `await` nhận được true
        result.success(true)
    }


//        @RequiresApi(Build.VERSION_CODES.S)

    override suspend fun startQrCodePairing(
        url: String,
        homeId: Long,
        timeout: Long
    ): Result<String> {
        return pairingRemoteDataSource.startQrCodePairing(url,homeId, timeout)
    }
    override suspend fun startBleScan() {
        return pairingRemoteDataSource.startBleScan()
    }
    override suspend fun pairComboDevice(
        scanBean: ScanDeviceBean,
        homeId: Long,
        ssid: String,
        password: String,
        token: String
    ) {
        return pairingRemoteDataSource.pairComboDevice(scanBean, homeId, ssid, password, token)
    }
    override suspend fun stopBleScan() {
        return pairingRemoteDataSource.stopBleScan()
    }

    fun destroyPairing(){
        pairingRemoteDataSource.destroyPairing()
    }

    override suspend fun queryHomeList(): Result<List<Map<String, Any?>>> {
        return homeRemoteDataSource.queryHomeList()
    }

    suspend fun getOrCreateFirstHomeId(): Result<Long> {
        return homeRemoteDataSource.getOrCreateFirstHomeId()
    }

    fun getDevicesOfRoom(homeId: Long, roomId: Long, result: MethodChannel.Result) {
       homeRemoteDataSource.getDevicesOfRoom(homeId,roomId, result)
    }

    suspend fun addDeviceToRoom(devId: String, roomId: Long): Result<Unit> {
        return deviceRemoteDataSource.addDeviceToRoom(devId, roomId)
    }

    suspend fun removeDeviceFromRoom(devId: String, roomId: Long): Result<Unit> {
        return deviceRemoteDataSource.removeDeviceFromRoom(devId, roomId)
    }
    suspend fun updateRoomName(roomId: Long, homeId: Long, roomName: String): Result<Map<String, Any>> {
        return deviceRemoteDataSource.updateRoomName(roomId, homeId, roomName)
    }
    override suspend fun getRoomCurrentHome(): Result<Map<String, Any?>> {
        return homeRemoteDataSource.getRoomCurrentHome()
    }

    suspend fun addRoomToCurrentHome(roomName: String): Result<Map<String, Any?>> {
        Log.d("TuyaRoom", "📥 addRoomToCurrentHome() called with roomName=$roomName")
        return homeRemoteDataSource.addRoomToCurrentHome(roomName)
    }


    suspend fun removeRoomFromHome(roomId: Long): Result<Boolean> {
        return homeRemoteDataSource.removeRoomFromHome(roomId)
    }

    fun getDeviceById(devId: String, onResult: (Map<String, Any?>?) -> Unit) {
            return deviceRemoteDataSource.getDeviceById(devId,onResult)
    }

    override suspend fun getHomeDevicesDetail(homeId: Long): Result<Map<String, Any>> {
        return homeRemoteDataSource.getHomeDevicesDetail(homeId)
    }


    fun downloadEncryptedImage(imageUrl: String, result: MethodChannel.Result) {
        Log.d("TuyaEncryptedImg", "🔐 Downloading encrypted image: $imageUrl")

        try {
            val uri = Uri.parse(imageUrl)
            val keyId = uri.getQueryParameter("keyId")
            val iv = uri.getQueryParameter("iv")

            if (keyId.isNullOrEmpty() || iv.isNullOrEmpty()) {
                result.error("INVALID_ENCRYPT_PARAMS", "Missing keyId or iv in URL", null)
                return
            }

            val decryptKey = "$keyId|$iv"

            val tool = ThingIPCSdk.getTool()
            if (tool == null) {
                result.error("NULL_TOOL", "ThingIPCSdk.getTool() returned null", null)
                return
            }

            tool.downloadEncryptedImg(imageUrl, decryptKey, object : IThingResultCallback<Bitmap> {
                override fun onSuccess(bitmap: Bitmap) {
                    Log.d("TuyaEncryptedImg", "✅ Downloaded encrypted image successfully")

                    // Convert bitmap to byte[] to send back to Flutter
                    val stream = java.io.ByteArrayOutputStream()
                    bitmap.compress(Bitmap.CompressFormat.JPEG, 100, stream)
                    val byteArray = stream.toByteArray()
                    result.success(byteArray) // Flutter sẽ nhận dạng kiểu Uint8List
                }

                override fun onError(errorCode: String, errorMessage: String) {
                    Log.e("TuyaEncryptedImg", "❌ Failed to download encrypted image: $errorCode - $errorMessage")
                    result.error("DOWNLOAD_FAILED", errorMessage, null)
                }
            })

        } catch (e: Exception) {
            Log.e("TuyaEncryptedImg", "🔥 Exception: ${e.message}", e)
            result.error("DOWNLOAD_EXCEPTION", e.message, null)
        }
    }


    fun downloadAndDecryptToBytes(url: String, key: String, result: MethodChannel.Result) {
        val tool = ThingIPCSdk.getTool()
        if (tool == null) {
            result.error("TOOL_NULL", "ThingIPCSdk.getTool() returned null", null)
            return
        }

        tool.downloadEncryptedImg(url, key, object : com.thingclips.smart.home.sdk.callback.IThingResultCallback<Bitmap> {
            override fun onSuccess(bitmap: Bitmap?) {
                if (bitmap == null) {
                    result.error("BITMAP_NULL", "Decrypted bitmap is null", null)
                    return
                }

                try {
                    val stream = java.io.ByteArrayOutputStream()
                    bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
                    val bytes = stream.toByteArray()
                    stream.close()
                    result.success(bytes)  // Flutter nhận Uint8List
                } catch (e: Exception) {
                    result.error("ENCODE_FAILED", e.message, null)
                }
            }

            override fun onError(errorCode: String?, errorMessage: String?) {
                result.error("DECRYPT_FAILED", "code=$errorCode, msg=$errorMessage", null)
            }
        })
    }


    private fun fetchHomesAndDevices() {
        ThingHomeSdk.getHomeManagerInstance().queryHomeList(object : IThingGetHomeListCallback {
            override fun onSuccess(homeBeans: List<HomeBean>) {
                if (homeBeans.isEmpty()) {
                    pairingEventSink?.success(mapOf("event" to "home_list_empty"))
                    return
                }

                homeBeans.forEach { home ->
                    val homeId = home.homeId
                    val homeInstance = ThingHomeSdk.newHomeInstance(homeId)

                    // Đăng ký listener thiết bị
                    homeInstance.registerHomeStatusListener(object : IThingHomeStatusListener {
                        override fun onDeviceAdded(devId: String?) {
                            Log.d("TuyaHomeStatus", "📥 Device added to Home $homeId: $devId")
                            pairingEventSink?.success(mapOf("event" to "device_added", "devId" to devId))
                        }

                        override fun onDeviceRemoved(devId: String?) {
                            Log.d("TuyaHomeStatus", "🗑️ Device removed from Home $homeId: $devId")
                            pairingEventSink?.success(mapOf("event" to "device_removed", "devId" to devId))
                        }

                        override fun onGroupAdded(groupId: Long) {}
                        override fun onGroupRemoved(groupId: Long) {}
                        override fun onMeshAdded(meshId: String?) {}
                    })

                    // Fetch chi tiết của từng Home
                    homeInstance.getHomeDetail(object : IThingHomeResultCallback {
                        override fun onSuccess(bean: HomeBean?) {
                            Log.d("TuyaHomeDetail", "✅ Home $homeId detail fetched. Device count: ${bean?.deviceList?.size ?: 0}")

                            pairingEventSink?.success(
                                mapOf(
                                    "event" to "home_detail_loaded",
                                    "homeId" to homeId,
                                    "deviceCount" to (bean?.deviceList?.size ?: 0)
                                )
                            )
                        }

                        override fun onError(errorCode: String?, errorMsg: String?) {
                            Log.w("TuyaHomeDetail", "⚠️ Failed to load home $homeId detail: $errorCode - $errorMsg")
                            pairingEventSink?.success(
                                mapOf(
                                    "event" to "home_detail_failed",
                                    "homeId" to homeId,
                                    "error" to errorMsg
                                )
                            )
                        }
                    })
                }
            }

            override fun onError(errorCode: String, error: String) {
                Log.e("TuyaHomeList", "❌ queryHomeList failed: $errorCode - $error")
                pairingEventSink?.success(
                    mapOf("event" to "query_home_list_failed", "error" to error)
                )
            }
        })
    }

    fun getDpJsonValue(dpId: String, devId: String): String? {
        Log.d("getDpJsonValue", "getDpJsonValue dpId=$dpId - devId=$devId")
        return try {
            val dpHelper = ThingIPCSdk.createIPCDpHelper(devId)
            val dpCode = dpHelper.getDPCodeById(dpId) // dpId là số dưới dạng string, ví dụ "107"
            val ptzInstance = ThingIPCSdk.getPTZInstance(devId)
            ptzInstance?.getCurrentValue(dpCode, String::class.java)

        } catch (e: Exception) {
            Log.e("TuyaDP", "❌ Error getting DP JSON value: ${e.message}")
            null
        }
    }
    fun setDpValue(dpNumber: String, enabled: Boolean, result: MethodChannel.Result,devId: String) {
        val dpHelper = ThingIPCSdk.createIPCDpHelper(devId)
        val dpCode = dpHelper.getDPCodeById(dpNumber)
        val supported = dpHelper.querySupportByDPCode(dpCode)
        if (!supported) {
            result.error("UNSUPPORTED_DP", "DP $dpCode is not supported", null)
            return
        }

        dpHelper.publishDps(dpCode, enabled, object : IResultCallback {
            override fun onSuccess() {
                Log.d("TuyaPrivateMode", "✅ DP $dpCode sent: $enabled with dpNumber: $dpNumber")
                // ✅ Gửi sự kiện về Flutter ngay để UI update nhanh
                EventChannelHandler.send("private_mode_changed", mapOf(
                    "devId" to devId,
                    "dpCode" to dpCode,
                    "isPrivate" to enabled
                ))

                result.success(true)
            }
            override fun onError(code: String?, error: String?) {
                Log.e("TuyaPrivateMode", "❌ Failed to send DP $dpCode: $code - $error")
                result.success(false)
            }
        })
    }

}
