package com.camera_app.data.datasource

import android.content.Context
import android.util.Log
import com.thingclips.smart.android.ble.api.BleScanResponse
import com.thingclips.smart.android.ble.api.LeScanSetting
import com.thingclips.smart.android.ble.api.ScanDeviceBean
import com.thingclips.smart.android.ble.api.ScanType
import com.thingclips.smart.home.sdk.ThingHomeSdk
import com.thingclips.smart.home.sdk.builder.ThingCameraActivatorBuilder
import com.thingclips.smart.home.sdk.builder.ThingQRCodeActivatorBuilder
import com.thingclips.smart.sdk.api.IMultiModeActivatorListener
import com.thingclips.smart.sdk.api.IThingActivator
import com.thingclips.smart.sdk.api.IThingActivatorGetToken
import com.thingclips.smart.sdk.api.IThingCameraDevActivator
import com.thingclips.smart.sdk.api.IThingDataCallback
import com.thingclips.smart.sdk.api.IThingSmartActivatorListener
import com.thingclips.smart.sdk.api.IThingSmartCameraActivatorListener
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException
import com.thingclips.smart.sdk.bean.DeviceBean
import com.thingclips.smart.sdk.bean.MultiModeActivatorBean
import com.thingclips.smart.sdk.bean.QrScanBean
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlin.coroutines.suspendCoroutine
import kotlinx.coroutines.isActive
import org.json.JSONObject

class PairingRemoteDataSource(private val context: Context,private val pairingEventSink: EventChannel.EventSink?,private val pairingResultSink: EventChannel.EventSink?,private val messenger: BinaryMessenger) {
    private var mThingActivator: IThingCameraDevActivator? = null
    private var mQRCodeActivator: IThingActivator? = null
    companion object {
        var lastGeneratedQrUrl: String? = null
    }

    suspend fun getToken(homeId: Long): Result<String> {
        return try {
            suspendCoroutine { cont ->
                ThingHomeSdk.getActivatorInstance().getActivatorToken(
                    homeId,
                    object : IThingActivatorGetToken {
                        override fun onSuccess( token: String) {
                            Log.d("TuyaUser", "✅ Token received: $token")
                            cont.resume(Result.success(token))
                        }
                        override fun onFailure(code: String, error: String) {
                            Log.e("TuyaUser", "❌ Failed to get token: $code - $error")
                            cont.resumeWithException(Exception("Token fetch failed: $code - $error"))
                        }
                    })
            }
        }catch (e: Exception) {
            Result.failure(e)
        }
    }


    suspend fun startConfigWifiDevice(
        ssid: String,
        password: String,
        token: String,
        timeout: Long
    ): Result<String> {
        Log.d("TuyaPairing", "🚀 Start Config with SSID=$ssid, Token=$token")
        return suspendCoroutine { cont ->
            try {
                val builder = ThingCameraActivatorBuilder()
                    .setContext(context)
                    .setSsid(ssid)
                    .setPassword(password)
                    .setToken(token)
                    .setTimeOut(timeout)
                    .setListener(object : IThingSmartCameraActivatorListener {
                        override fun onQRCodeSuccess(qrcodeUrl: String) {
                            Log.d("TuyaPairing", "📸 QR Code success: $qrcodeUrl")

                            try {
                                lastGeneratedQrUrl = qrcodeUrl
                                if (cont.context.isActive) {

                                    cont.resume(Result.success(qrcodeUrl))
                                }
                            } catch (e: Exception) {
                                if (cont.context.isActive) {
                                    cont.resumeWithException(e)
                                }
                            }
                        }

                        override fun onActiveSuccess(devResp: DeviceBean) {

                        }

                        override fun onError(code: String, msg: String) {
                            Log.e("TuyaPairing", "❌ Error: $code - $msg")
                            destroyPairing()
                            if (cont.context.isActive) {
                                cont.resumeWithException(Exception("Pairing failed: $code - $msg"))
                            }
                        }
                    })

                mThingActivator = ThingHomeSdk.getActivatorInstance().newCameraDevActivator(builder)
                mThingActivator?.createQRCode()
                mThingActivator?.start()

            } catch (e: Exception) {
                Log.e("TuyaPairing", "🔥 Start config failed", e)
                if (cont.context.isActive) {
                    cont.resumeWithException(e)
                }
            }
        }
    }


    suspend fun startQrCodePairing(
        url: String,
        homeId: Long,
        timeout: Long
    ): Result<String> {
        return try {
            suspendCoroutine { cont ->
                // Parse QR to get UUID
                ThingHomeSdk.getActivatorInstance().deviceQrCodeParse(url, object :
                    IThingDataCallback<QrScanBean> {
                    override fun onSuccess(result: QrScanBean?) {
                        val actionDataObj = result?.actionData
                        if (actionDataObj is Map<*, *>) {
                            val uuid = actionDataObj["uuid"] as? String
                            if (uuid.isNullOrEmpty()) {
                                Log.e("TuyaPairing", "❌ UUID not found inside actionData map")
                                cont.resumeWithException(Exception("UUID missing"))
                                return
                            }
                            Log.d("TuyaPairing", "✅ UUID from QR: $uuid")
                            val builder = ThingQRCodeActivatorBuilder()
                                .setUuid(uuid)
                                .setHomeId(homeId)
                                .setContext(context)
                                .setTimeOut(timeout)
                                .setListener(object : IThingSmartActivatorListener {
                                    override fun onError(code: String, msg: String) {
                                        Log.e("TuyaPairing", "❌ Pairing failed: code = $code - msg = $msg")
                                        destroyPairing()
                                        pairingEventSink?.success(
                                            mapOf(
                                                "status" to "error",
                                                "message" to msg,
                                                "code" to code
                                            )
                                        )
                                        if (cont.context.isActive) {
                                            cont.resumeWithException(
                                                Exception(
                                                    JSONObject(
                                                        mapOf(
                                                            "errorCode" to code,
                                                            "errorMessage" to msg
                                                        )
                                                    ).toString()
                                                )
                                            )
                                        }
                                    }

                                    override fun onActiveSuccess(devResp: DeviceBean) {
                                        val devId = devResp.devId
                                        val iconUrl = devResp.iconUrl
                                        val deviceName = devResp.name
                                        Log.d("TuyaPairing", "✅ Device paired: ${devId}, $iconUrl, $deviceName")
                                        destroyPairing()
                                        pairingEventSink?.success(mapOf("event" to "device_paired", "devId" to devId,  "status" to "success",))
                                        MethodChannel(messenger, "tuya_device_pairing")
                                            .invokeMethod("devicePaired", mapOf("devId" to devId))
                                        if (cont.context.isActive) {
                                            cont.resume(Result.success(devId))

                                        }
                                    }

                                    override fun onStep(step: String, data: Any?) {
                                        Log.d("TuyaPairing", "📶 Step: $step")
                                        pairingEventSink?.success(mapOf("event" to "pairing_step", "step" to step))
                                    }
                                })

                            mQRCodeActivator = ThingHomeSdk.getActivatorInstance().newQRCodeDevActivator(builder)
                            mQRCodeActivator?.start()
                        } else {
                            Log.e("TuyaPairing", "❌ actionData is NOT a map: $actionDataObj")
                            cont.resumeWithException(Exception("Invalid QR data format"))
                            return
                        }


                    }

                    override fun onError(errorCode: String, errorMessage: String) {
                        Log.e("TuyaPairing", "❌ QR parse error: $errorCode - $errorMessage")
                        cont.resumeWithException(Exception("QR parse failed: $errorMessage"))
                    }
                })
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
    suspend fun startBleScan() {
        val scanSetting = LeScanSetting.Builder()
            .setTimeout(60000)
            .addScanType(ScanType.SINGLE)
            .build()

        ThingHomeSdk.getBleOperator().startLeScan(scanSetting, object : BleScanResponse {
            override fun onResult(bean: ScanDeviceBean?) {
                if (bean == null) return
                val uuid = bean.uuid ?: ""
                val productId = bean.productId ?: ""
                val configType = bean.configType ?: ""
                val deviceType = bean.deviceType
                val address = bean.address ?: ""
                val name = bean.name ?: ""
                val mac = bean.mac ?: ""
                val providerName = bean.providerName ?: ""
                val data = bean.getData()
                val raw =   bean.raw
                Log.d("BLEScan", "📡 data trả về: data = $data, raw = $raw", )
                Log.d("BLEScan", "📡 Found device → uuid=$uuid, productId=$productId,  configType=$configType, deviceType=$deviceType, address=$address, mac = $mac, name = $name, providerName= $providerName", )
                pairingEventSink?.success(
                    mapOf(
                        "uuid" to bean.uuid,
                        "productId" to bean.productId,
                        "mac" to bean.mac,
                        "configType" to bean.configType,
                        "deviceType" to bean.deviceType,
                        "address" to bean.address
                    )
                )
            }
        })
    }

    suspend fun pairComboDevice(
        scanBean: ScanDeviceBean,
        homeId: Long,
        ssid: String,
        password: String,
        token: String
    ) {
        stopBleScan()
        val comboBean = MultiModeActivatorBean(scanBean).apply {
            this.deviceType = scanBean.deviceType
            this.uuid = scanBean.uuid
            this.address = scanBean.address
//            this.mac = scanBean.mac
            this.flag = scanBean.flag
            this.ssid = ssid
            this.pwd = password
            this.token = token
            this.homeId = homeId
            this.timeout = 120_000 // 2 phút
            phase1Timeout = 60_000L
        }
        stopBleScan()
        kotlinx.coroutines.delay(250)
        Log.d("ComboPairing", "🚀 Start pairing combo device UUID=${comboBean.uuid}")

        ThingHomeSdk.getActivator().newMultiModeActivator()
            .startActivator(comboBean, object : IMultiModeActivatorListener {
                override fun onSuccess(deviceBean: DeviceBean?) {
                    Log.d("ComboPairing", "✅ Combo device paired: ${deviceBean?.devId}")
                    pairingResultSink?.success(mapOf("success" to true, "deviceId" to deviceBean?.devId, "deviceName" to deviceBean?.name, "iconUrl" to deviceBean?.iconUrl))
//                    isPairingInProgress = false
                }

                override fun onFailure(code: Int, msg: String?, handle: Any?) {
                    Log.e("ComboPairing", "❌ Pairing failed: $code - $msg")
                    pairingResultSink?.success(mapOf("success" to false, "code" to code, "msg" to msg))
//                    isPairingInProgress = false
                }

            })
    }

    suspend fun stopBleScan() {
        try {
            ThingHomeSdk.getBleOperator().stopLeScan()
            Log.d("BLEScan", "⏹ Stopped BLE scan")
        } catch (e: Exception) {
            Log.e("BLEScan", "⚠️ Error stopping BLE scan", e)
        } finally {
        }
    }

    fun destroyPairing() {
        mThingActivator?.stop()
        mThingActivator?.onDestroy()
        mThingActivator = null
        Log.d("TuyaPairing", "🧹 destroyPairing called")
    }
}