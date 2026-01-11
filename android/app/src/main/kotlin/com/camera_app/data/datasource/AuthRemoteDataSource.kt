
package com.camera_app.data.datasource
import com.thingclips.smart.android.ble.api.ScanDeviceBean

interface AuthRemoteDataSource {
    suspend fun sendVerifyCode(email: String, countryCode: String, type: Int): Result<Unit>
    suspend fun verifyCode(email: String, countryCode: String, code: String, type: Int): Result<Unit>
    suspend fun register(email: String, password: String, countryCode: String, code: String): Result<Unit>
    suspend fun login(email: String, password: String, countryCode: String): Result<Map<String, Any>>
    suspend fun resetpasswordWithEmail(countryCode: String,email: String, emailCode: String, newPassword: String): Result<Unit>
    suspend fun getUserInfo(): Result<Map<String, Any>>
    suspend fun cancelAccount(): Result<Unit>
    suspend fun updateNickname(nickname: String): Result<Unit>
    suspend fun updateUserLocation(lat: Double, lon: Double): Result<Unit>
    suspend fun logout(): Result<Unit>
    suspend fun addHomeWithName(name: String, lat: Double, lon: Double, geoName: String,rooms: List<String> = listOf("Living Room") ) : Result<Long>
    suspend fun getToken(homeId: Long): Result<String>
    suspend fun startConfigWifiDevice(ssid: String, password: String, token: String, timeout: Long): Result<String>
    suspend fun getHomeDevicesDetail(homeId: Long): Result<Map<String,Any>>
    suspend fun queryHomeList(): Result<List<Map<String, Any?>>>
    suspend fun getRoomCurrentHome(): Result<Map<String, Any?>>
    suspend fun startQrCodePairing(url: String,
                                   homeId: Long,
                                   timeout: Long): Result<String>

    suspend fun startBleScan();
    suspend fun renameDevice(devId: String, newName: String): Result<Unit>;
    suspend fun stopBleScan();
    suspend fun pairComboDevice(
        scanBean: ScanDeviceBean,
        homeId: Long,
        ssid: String,
        password: String,
        token: String
    )
}
