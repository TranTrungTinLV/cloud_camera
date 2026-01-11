package com.camera_app.bluetooth

import android.content.Context
import android.util.Log
import com.thingclips.smart.android.ble.api.BleScanResponse
import com.thingclips.smart.android.ble.api.LeScanSetting
import com.thingclips.smart.android.ble.api.ScanDeviceBean
import com.thingclips.smart.android.ble.api.ScanType
import com.thingclips.smart.android.ble.builder.BleConnectBuilder
import com.thingclips.smart.home.sdk.ThingHomeSdk
import com.thingclips.smart.home.sdk.bean.ConfigProductInfoBean
import com.thingclips.smart.sdk.api.IBleActivatorListener
import com.thingclips.smart.sdk.api.IMultiModeActivatorListener
import com.thingclips.smart.sdk.api.IThingDataCallback
import com.thingclips.smart.sdk.bean.BleActivatorBean
import com.thingclips.smart.sdk.bean.DeviceBean
import com.thingclips.smart.sdk.bean.MultiModeActivatorBean
import io.flutter.plugin.common.EventChannel

/**
 * Service quản lý Bluetooth LE theo Tuya SDK
 * Hỗ trợ đầy đủ:
 * - BLE Scanning
 * - Device Info query
 * - Pure BLE pairing
 * - Combo device pairing với chi tiết lỗi
 * - Device connection management
 */
class TuyaBluetoothService(
    private val context: Context,
    private val deviceEventSink: EventChannel.EventSink?,
    private val pairingResultSink: EventChannel.EventSink?
) {
    companion object {
        private const val TAG = "TuyaBluetooth"

        // Device types theo Tuya SDK
        const val DEVICE_TYPE_BLE_200 = 200
        const val DEVICE_TYPE_BLE_300 = 300
        const val DEVICE_TYPE_COMBO_301 = 301
        const val DEVICE_TYPE_COMBO_304 = 304  // Hỗ trợ pairing qua BLE nếu WiFi không khả dụng
        const val DEVICE_TYPE_BLE_400 = 400
        const val DEVICE_TYPE_COMBO_401 = 401
        const val DEVICE_TYPE_COMBO_404 = 404  // Hỗ trợ pairing qua BLE nếu WiFi không khả dụng
    }

    // ========== SCANNING ==========

    /**
     * Bắt đầu scan thiết bị BLE
     * @param timeout Timeout in milliseconds (default 60000)
     * @param scanType ScanType.SINGLE cho BLE devices
     */
    fun startLeScan(timeout: Long = 60000, scanType: ScanType = ScanType.SINGLE) {
        val scanSetting = LeScanSetting.Builder()
            .setTimeout(timeout)
            .addScanType(scanType)
            .setRepeatFilter(true)
            .build()

        ThingHomeSdk.getBleOperator().startLeScan(scanSetting, object : BleScanResponse {
            override fun onResult(bean: ScanDeviceBean?) {
                if (bean == null) return

                Log.d(TAG, "📡 Found device: uuid=${bean.uuid}, productId=${bean.productId}, " +
                        "deviceType=${bean.deviceType}, configType=${bean.configType}")

                // Gửi về Flutter
                deviceEventSink?.success(mapOf(
                    "uuid" to (bean.uuid ?: ""),
                    "productId" to (bean.productId ?: ""),
                    "mac" to (bean.mac ?: ""),
                    "configType" to (bean.configType ?: ""),
                    "deviceType" to bean.deviceType,
                    "address" to (bean.address ?: ""),
                    "name" to (bean.name ?: ""),
                    "flag" to bean.flag,
                    "isBind" to bean.isbind,
                    "isSupport5G" to ((bean.flag and 0x01) == 1),
                    "isShared" to (((bean.flag shr 2) and 0x01) == 1),
                    "supportBleOnlyPairing" to (((bean.flag shr 3) and 0x01) == 1),
                    "requireQrScan" to (((bean.flag shr 4) and 0x01) == 1),
                    "isPureBle" to isPureBleDevice(bean.deviceType)
                ))
            }
        })

        Log.d(TAG, "🔍 Started BLE scan with timeout: ${timeout}ms")
    }

    /**
     * Dừng scan
     */
    fun stopLeScan() {
        ThingHomeSdk.getBleOperator().stopLeScan()
        Log.d(TAG, "⏹ Stopped BLE scan")
    }

    // ========== DEVICE INFO ==========

    /**
     * Lấy thông tin thiết bị (tên, icon) từ cloud
     * API: getActivatorDeviceInfo
     */
    fun getDeviceInfo(
        productId: String,
        uuid: String,
        mac: String?,
        callback: (Result<Map<String, Any?>>) -> Unit
    ) {
        ThingHomeSdk.getActivatorInstance().getActivatorDeviceInfo(
            productId,
            uuid,
            mac,
            object : IThingDataCallback<ConfigProductInfoBean> {
                override fun onSuccess(result: ConfigProductInfoBean?) {
                    val info = mapOf(
                        "name" to (result?.name ?: ""),
                        "icon" to (result?.icon ?: ""),
                        "productId" to productId,
                        "uuid" to uuid
                    )
                    Log.d(TAG, "✅ Got device info: name=${result?.name}, icon=${result?.icon}")
                    callback(Result.success(info))
                }

                override fun onError(errorCode: String?, errorMessage: String?) {
                    Log.e(TAG, "❌ Failed to get device info: $errorCode - $errorMessage")
                    callback(Result.failure(Exception("$errorCode: $errorMessage")))
                }
            }
        )
    }

    // ========== PURE BLE PAIRING ==========

    /**
     * Kiểm tra xem thiết bị có phải là BLE thuần hay không
     */
    fun isPureBleDevice(deviceType: Int): Boolean {
        return deviceType == DEVICE_TYPE_BLE_200 ||
               deviceType == DEVICE_TYPE_BLE_300 ||
               deviceType == DEVICE_TYPE_BLE_400
    }

    /**
     * Pairing thiết bị BLE thuần (không cần WiFi)
     */
    fun startPureBleActivator(
        scanBean: ScanDeviceBean,
        homeId: Long,
        timeout: Long = 60000
    ) {
        stopLeScan()  // Dừng scan trước khi pairing

        val bleActivatorBean = BleActivatorBean(scanBean).apply {
            this.homeId = homeId
            this.address = scanBean.address
            this.deviceType = scanBean.deviceType
            this.uuid = scanBean.uuid
            this.productId = scanBean.productId
            this.isShare = ((scanBean.flag shr 2) and 0x01) == 1
            this.timeout = timeout
        }

        Log.d(TAG, "🚀 Starting Pure BLE pairing for UUID: ${scanBean.uuid}")

        ThingHomeSdk.getActivator().newBleActivator().startActivator(
            bleActivatorBean,
            object : IBleActivatorListener {
                override fun onSuccess(deviceBean: DeviceBean?) {
                    Log.d(TAG, "✅ Pure BLE pairing success: ${deviceBean?.devId}")
                    pairingResultSink?.success(mapOf(
                        "success" to true,
                        "deviceId" to deviceBean?.devId,
                        "deviceName" to deviceBean?.name,
                        "iconUrl" to deviceBean?.iconUrl,
                        "pairingType" to "pure_ble"
                    ))
                }

                override fun onFailure(code: Int, msg: String?, handle: Any?) {
                    Log.e(TAG, "❌ Pure BLE pairing failed: $code - $msg")
                    pairingResultSink?.success(mapOf(
                        "success" to false,
                        "errorCode" to code,
                        "errorMessage" to msg,
                        "pairingType" to "pure_ble"
                    ))
                }
            }
        )
    }

    /**
     * Dừng pairing BLE thuần
     */
    fun stopPureBleActivator(uuid: String) {
        ThingHomeSdk.getBleManager().stopBleConfig(uuid)
        Log.d(TAG, "⏹ Stopped Pure BLE pairing for UUID: $uuid")
    }

    // ========== COMBO DEVICE PAIRING ==========

    /**
     * Pairing thiết bị combo (BLE + WiFi) với chi tiết lỗi
     */
    fun startComboActivator(
        scanBean: ScanDeviceBean,
        homeId: Long,
        ssid: String,
        password: String,
        token: String,
        timeout: Long = 120000,
        phase1Timeout: Long = 60000
    ) {
        stopLeScan()

        val comboBean = MultiModeActivatorBean(scanBean).apply {
            this.deviceType = scanBean.deviceType
            this.uuid = scanBean.uuid
            this.address = scanBean.address
            this.mac = scanBean.mac
            this.flag = scanBean.flag
            this.ssid = ssid
            this.pwd = password
            this.token = token
            this.homeId = homeId
            this.timeout = timeout
            this.phase1Timeout = phase1Timeout
        }

        Log.d(TAG, "🚀 Starting Combo pairing for UUID: ${scanBean.uuid}")

        ThingHomeSdk.getActivator().newMultiModeActivator()
            .startActivator(comboBean, object : IMultiModeActivatorListener {
                override fun onSuccess(deviceBean: DeviceBean?) {
                    Log.d(TAG, "✅ Combo pairing success: ${deviceBean?.devId}")
                    pairingResultSink?.success(mapOf(
                        "success" to true,
                        "deviceId" to deviceBean?.devId,
                        "deviceName" to deviceBean?.name,
                        "iconUrl" to deviceBean?.iconUrl,
                        "pairingType" to "combo"
                    ))
                }

                override fun onFailure(code: Int, msg: String?, handle: Any?) {
                    Log.e(TAG, "❌ Combo pairing failed: $code - $msg")

                    // Gửi errorCode về Flutter, dùng error_handler.dart để dịch
                    pairingResultSink?.success(mapOf(
                        "success" to false,
                        "errorCode" to code,
                        "errorMessage" to msg,
                        "pairingType" to "combo"
                    ))
                }
            })
    }

    /**
     * Dừng pairing combo
     */
    fun stopComboActivator(uuid: String) {
        ThingHomeSdk.getActivator().newMultiModeActivator().stopActivator(uuid)
        Log.d(TAG, "⏹ Stopped Combo pairing for UUID: $uuid")
    }

    // ========== DEVICE CONNECTION MANAGEMENT ==========

    /**
     * Kiểm tra thiết bị có online qua BLE local không
     */
    fun isBleLocalOnline(devId: String): Boolean {
        return ThingHomeSdk.getBleManager().isBleLocalOnline(devId)
    }

    /**
     * Kiểm tra thiết bị có online không (bao gồm cả cloud)
     */
    fun isDeviceOnline(devId: String): Boolean {
        return ThingHomeSdk.getDataInstance().getDeviceBean(devId)?.isOnline ?: false
    }

    /**
     * Kết nối đến thiết bị BLE offline
     */
    fun connectBleDevice(devId: String, scanTimeout: Long = 10000, forceConnect: Boolean = false) {
        val builderList = mutableListOf<BleConnectBuilder>()

        val builder = BleConnectBuilder().apply {
            setDevId(devId)
            setScanTimeout(scanTimeout.toInt())
            if (forceConnect) {
                setLevel(BleConnectBuilder.Level.FORCE)
            }
        }
        builderList.add(builder)

        ThingHomeSdk.getBleManager().connectBleDevice(builderList)
        Log.d(TAG, "🔗 Connecting to BLE device: $devId")
    }

    /**
     * Ngắt kết nối thiết bị BLE
     */
    fun disconnectBleDevice(devId: String) {
        val builderList = mutableListOf<BleConnectBuilder>()
        builderList.add(BleConnectBuilder().apply { setDevId(devId) })

        ThingHomeSdk.getBleManager().disconnectBleDevice(builderList)
        Log.d(TAG, "🔌 Disconnecting BLE device: $devId")
    }

}
