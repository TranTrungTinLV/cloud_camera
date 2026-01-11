package com.camera_app.data.datasource

import android.util.Log
import com.thingclips.smart.android.network.Business
import com.thingclips.smart.android.network.http.BusinessResponse
import com.thingclips.smart.device.DeviceBusinessDataManager
import com.thingclips.smart.device.share.bean.ShareDeviceLinkResultBean
import com.thingclips.smart.device.share.bean.ShareShortLinkResult
import com.thingclips.smart.device.sharedevice.sdk.ThingDeviceShareManager
import com.thingclips.smart.device.sharedevice.sdk.bean.ShareReceiversResponse
import com.thingclips.smart.home.sdk.ThingHomeSdk
import com.thingclips.smart.home.sdk.bean.ShareReceivedUserDetailBean
import com.thingclips.smart.home.sdk.bean.SharedUserInfoBean
import com.thingclips.smart.home.sdk.callback.IThingResultCallback
import com.thingclips.smart.sdk.api.IResultCallback
import io.flutter.plugin.common.MethodChannel
//import logBig
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class ShareRemoteDataSource {
    companion object {
        private val callCounters = mutableMapOf<String, Int>()
        private val dateFormat = SimpleDateFormat("HH:mm:ss.SSS", Locale.getDefault())
        
        private fun logCall(methodName: String, params: String = "") {
            val count = callCounters.getOrDefault(methodName, 0) + 1
            callCounters[methodName] = count
            val timestamp = dateFormat.format(Date())
            Log.w("🔥 ShareAPI", "[$timestamp] [$count] $methodName $params")
            
            // Cảnh báo nếu gọi quá nhiều lần
            if (count > 5) {
                Log.e("⚠️ ShareAPI", "WARNING: $methodName đã được gọi $count lần - có thể bị vòng lặp!")
            }
        }
    }
    fun createShareInfo(
        resId: String,
        resType: Int,
        spaceId: Long,
        shareType: Int,
        shareCount: Int,
        result: MethodChannel.Result
    ) {
        logCall("createShareInfo", "resId=$resId, resType=$resType, spaceId=$spaceId, shareType=$shareType, shareCount=$shareCount")
        Log.d("DeviceShare", "🚀 createShareInfo called with resId=$resId, resType=$resType, spaceId=$spaceId, shareType=$shareType, shareCount=$shareCount")
        val mShareManager = DeviceBusinessDataManager
            .getInstance()
            .getDeviceShareManager()

        mShareManager.createShareLink(
            resId,
            resType,
            spaceId,
            shareType,
            shareCount,
            object : Business.ResultListener<ShareDeviceLinkResultBean> {
                override fun onFailure(
                    bizResponse: BusinessResponse?,
                    bizResult: ShareDeviceLinkResultBean?,
                    apiName: String?
                ) {
                    result.error("CREATE_SHARE_FAILED", bizResponse?.errorMsg ?: "Unknown error", null)
                }

                override fun onSuccess(
                    bizResponse: BusinessResponse?,
                    bizResult: ShareDeviceLinkResultBean?,
                    apiName: String?
                ) {
                    if (bizResult != null) {
                        val map = mapOf(
                            "content" to (bizResult.content ?: ""),
                            "code" to (bizResult.code ?: ""),
                            "shortUrl" to (bizResult.shortUrl ?: "")

                        )
                        result.success(map)
                    } else {
                        result.error("CREATE_SHARE_FAILED", "Result is null", null)
                    }
                }
            }
        )
    }

    fun shareToUser(
        resId: String,
        resType: Int,
        spaceId: Long,
        userAccount: String,
        result: MethodChannel.Result
    ) {
        val manager = ThingDeviceShareManager()
        manager.shareToUser(resId, resType, spaceId, userAccount,
            object : IThingResultCallback<SharedUserInfoBean> {
                override fun onSuccess(bean: SharedUserInfoBean?) {
                    if (bean != null) {
                        val map = mapOf(
                            "memberId" to bean.memeberId,
                            "remarkName" to (bean.remarkName ?: ""),
                            "userName" to (bean.userName ?: ""),
                            "iconUrl" to (bean.iconUrl ?: ""),
                            "mobile" to (bean.mobile ?: ""),
                            "homeId" to bean.homeId,
                            "headPic" to (bean.headPic ?: ""),
                            "userAccount" to (bean.userAccount ?: "")

                        )
                        result.success(map)
                    } else {
                        result.error("SHARE_TO_USER_FAILED", "Result is null", null)
                    }
                }

                override fun onError(errorCode: String?, errorMessage: String?) {
                    result.error("SHARE_TO_USER_FAILED", "$errorCode: $errorMessage", null)
                }
            })
    }


    // Check link validity
    fun parseShortLinkAvailability(code: String, result: MethodChannel.Result) {
        val manager = ThingDeviceShareManager()
        manager.parseShortLinkAvailability(code, object : IThingResultCallback<Boolean> {
            override fun onSuccess(res: Boolean) {
                result.success(res)
            }

            override fun onError(errorCode: String?, errorMessage: String?) {
                result.error("CHECK_LINK_FAILED", "$errorCode: $errorMessage", null)
            }
        })
    }

    // Parse link → get info
    fun parseSharedDeviceLinkResult(code: String, result: MethodChannel.Result) {
        val mShareManager = DeviceBusinessDataManager
            .getInstance()
            .getDeviceShareManager()

        mShareManager.parseSharedDeviceLinkResult(code, object : Business.ResultListener<ShareShortLinkResult> {
            override fun onFailure(bizResponse: BusinessResponse?, bizResult: ShareShortLinkResult?, apiName: String?) {
                result.error("PARSE_LINK_FAILED", bizResponse?.errorMsg ?: "Unknown error", null)
            }

            override fun onSuccess(bizResponse: BusinessResponse?, bizResult: ShareShortLinkResult?, apiName: String?) {
                if (bizResult != null) {
                    val map = mapOf(
                        "resId" to (bizResult.resId ?: ""),
                        "resType" to bizResult.resType,
                        "resName" to bizResult.resName,
                        "nickName" to (bizResult.nickName ?: ""),
                    )
                    result.success(map)
                } else {
                    result.error("PARSE_LINK_FAILED", "Result is null", null)
                }
            }
        })
    }

    // Accept share
    fun acceptShare(code: String, result: MethodChannel.Result) {
        val manager = ThingDeviceShareManager()
        manager.acceptShare(code, object : IResultCallback {
            override fun onSuccess() {
                result.success(true)
            }

            override fun onError(errorCode: String, errorMessage: String) {
                result.error("ACCEPT_SHARE_FAILED", "$errorCode: $errorMessage", null)
            }
        })
    }

    fun getShareReceivedUserList(result: MethodChannel.Result) {
        logCall("getShareReceivedUserList", "")
        val manager = ThingDeviceShareManager()
        manager.getShareReceivedUserList(object : IThingResultCallback<List<SharedUserInfoBean>> {
            override fun onSuccess(res: List<SharedUserInfoBean>) {
                val mapped = res.map { user ->
                    hashMapOf(
                        "memberId" to user.memeberId,
                        "remarkName" to (user.remarkName ?: ""),

                        "userName" to (user.userName ?: ""),
                        "iconUrl" to (user.iconUrl ?: ""),
                        "mobile" to (user.mobile ?: ""),
                        "homeId" to user.homeId,
                        "headPic" to (user.headPic ?: ""),
                        "userAccount" to (user.userAccount ?: "")
                    )
                }
                result.success(mapped) // đảm bảo là List<HashMap<String, Any?>>
            }

            override fun onError(code: String, error: String) {
                result.error("GET_SHARE_USER_FAILED", "$code: $error", null)
            }
        })
    }

    fun getSharerInfoDetail(memberId: Long, result: MethodChannel.Result) {
        logCall("getSharerInfoDetail", "memberId=$memberId")
        val manager = ThingDeviceShareManager()
        manager.getSharerInfoDetail(memberId, object :
            IThingResultCallback<ShareReceivedUserDetailBean> {
            override fun onSuccess(res: ShareReceivedUserDetailBean) {
                val devices = res.devices?.map { dev ->
                    hashMapOf(
                        "devId" to (dev.devId ?: ""),
                        "name" to (dev.deviceName ?: ""),
                        "iconUrl" to (dev.iconUrl ?: ""),
                        "isOnline" to (dev.devId?.let {
                            ThingHomeSdk.getDataInstance().getDeviceBean(it)?.isOnline
                        } ?: false) // fallback false nếu null
                    )
                } ?: emptyList<Map<String, Any?>>()
                val mapped = hashMapOf(
                    "mobile" to (res.mobile ?: ""),

                    "remarkName" to (res.remarkName ?: ""),
                    "nameWithoutRemark" to (res.nameWithoutRemark ?: ""),
                    "devices" to devices
                )

                try {
                    val jsonStr = JSONObject(mapped as Map<*, *>).toString(2) // indent=2
//                    logBig("TuyaShare", "📑 SharerInfoDetail:\n$jsonStr")
                } catch (e: Exception) {
//                    logBig("TuyaShare", "📑 devices mapped=$devices")
                }
                result.success(mapped)
            }

            override fun onError(code: String, error: String) {
                result.error("GET_SHARE_DETAIL_FAILED", "$code: $error", null)
            }
        })
    }
    fun removeReceiver(
        memberId: Long,
        resId: String,
        resType: Int,
        result: MethodChannel.Result
    ) {
        logCall("removeReceiver", "memberId=$memberId, resId=$resId, resType=$resType")
        val manager = ThingDeviceShareManager()
        manager.removeReceiver(memberId, resId, resType, object : IResultCallback {
            override fun onError(code: String, error: String) {
                // Log và trả error về Flutter
                Log.e("TuyaShare", "❌ removeReceiver failed: code=$code, error=$error")
                result.error("REMOVE_RECEIVER_FAILED", "$code: $error", null)
            }

            override fun onSuccess() {
                Log.d("TuyaShare", "✅ removeReceiver success (memberId=$memberId, resId=$resId)")
                result.success(true)
            }
        })
    }
    fun getReceivers(
        resId: String,
        resType: Int,
        page: Int,
        pageSize: Int,
        result: MethodChannel.Result
    ) {
        logCall("getReceivers", "resId=$resId, resType=$resType, page=$page, pageSize=$pageSize")
        val manager = ThingDeviceShareManager()
        manager.getReceivers(resId, resType, page, pageSize,
            object : IThingResultCallback<ShareReceiversResponse> {
                override fun onSuccess(response: ShareReceiversResponse?) {
                    if (response == null || response.shareMembers.isNullOrEmpty()) {
                        result.success(emptyList<Map<String, Any?>>())
                        return
                    }

                    val mapped = response.shareMembers.map { member ->
                        Log.d("GetReceivers", "Member: ${member.memberId}");Log.d("GetReceivers", "uid: ${member.uid}")
                        val memberMap = hashMapOf(
                            "memberId" to (member.memberId ?: 0L),
                            "nickName" to (member.nickName ?: ""),
                            "userName" to (member.userName ?: ""),
                            "iconUrl" to (member.iconUrl ?: ""),
                            "shareMode" to member.shareMode,
                            "endTime" to (member.endTime ?: 0L),
                            "uid" to (member.uid ?: "")
                        )
                        // log từng member ra
                        Log.d("GetReceivers", "Member: $memberMap")
                        memberMap
                    }
                    result.success(mapped)
                }

                override fun onError(errorCode: String?, errorMessage: String?) {
                    result.error(
                        "GET_RECEIVERS_FAILED",
                        "$errorCode: $errorMessage",
                        null
                    )
                }
            })
    }

    fun deleteSharedContact(
        uid: String,
        result: MethodChannel.Result
    ) {
        val mShareManager = DeviceBusinessDataManager.getInstance().getDeviceShareManager()
        mShareManager.deleteSharedContact(uid, object : Business.ResultListener<Boolean> {
            override fun onFailure(bizResponse: BusinessResponse?, bizResult: Boolean?, apiName: String?) {
                Log.e("TuyaShare", "❌ deleteSharedContact failed: ${bizResponse?.errorMsg}")
                result.error("DELETE_CONTACT_FAILED", bizResponse?.errorMsg ?: "Unknown error", null)
            }

            override fun onSuccess(bizResponse: BusinessResponse?, bizResult: Boolean?, apiName: String?) {
                Log.d("TuyaShare", "✅ deleteSharedContact success uid=$uid")
                result.success(bizResult == true)
            }
        })
    }

    fun isSupportDeviceShare(
        resId: String,
        resType: Int,
        result: MethodChannel.Result
    ) {
        logCall("isSupportDeviceShare", "resId=$resId, resType=$resType")
        val manager = ThingDeviceShareManager()
        manager.isSupportDeviceShare(resId, resType, object : IThingResultCallback<Boolean> {
            override fun onSuccess(supported: Boolean?) {
                Log.d("TuyaShare", "✅ isSupportDeviceShare resId=$resId → $supported")
                result.success(supported ?: false)
            }

            override fun onError(errorCode: String?, errorMessage: String?) {
                Log.e("TuyaShare", "❌ isSupportDeviceShare failed: $errorCode - $errorMessage")
                result.error("IS_SUPPORT_DEVICE_SHARE_FAILED", "$errorCode: $errorMessage", null)
            }
        })
    }

    fun querySharedCount(resId: String, shareType: Int,result: MethodChannel.Result){
        logCall("querySharedCount", "resId=$resId, shareType=$shareType")
        val mShareManager = DeviceBusinessDataManager.getInstance().getDeviceShareManager()

        mShareManager.querySharedCount(resId, shareType, object : Business.ResultListener<Long> {
            override fun onSuccess(bizResponse: BusinessResponse?, remaining: Long?, apiName: String?) {
                Log.d("TuyaShare", "Remaining share times: $remaining - $apiName - $bizResponse")
                result.success(remaining ?: 0L)
            }
            override fun onFailure(bizResponse: BusinessResponse?, bizResult: Long?, apiName: String?) {
                val errorMsg = bizResponse?.errorMsg ?: "Unknown error"
                Log.e("TuyaShare", "❌ Query failed: $errorMsg")
                result.error("QUERY_SHARED_COUNT_FAILED", errorMsg, null)
            }
        })
    }

    fun renameReceivedShareNickName(memberId: Long,name: String,result: MethodChannel.Result){
        val manager = ThingDeviceShareManager()
        manager.renameReceivedShareNickname(memberId,name,object : IResultCallback{
            override fun onError(errorCode: String?, errorMessage: String?) {
                Log.e("ShareRemoteDataSource", "❌ rename error: $errorCode - $errorMessage")
                result.error(errorCode ?: "ERROR", errorMessage, null)
            }
            override fun onSuccess() {
                result.success(true)
            }
        })
    }

    fun getSharerName(resId: String,resType: Int,result: MethodChannel.Result){
        val manager = ThingDeviceShareManager()
        manager.getSharerName(resId,resType,object: IThingResultCallback<String>{
            override fun onSuccess(name: String?) {
                Log.d("GETSHARERNAME", "$name")
                result.success(name ?: "")
            }

            override fun onError(errorCode: String?, errorMessage: String?) {
                result.error(
                    "GET_SHARER_NAME_FAILED",
                    "$errorCode: $errorMessage",
                    null
                )
            }
        })
    }
}