package com.camera_app
import android.os.Build
import android.os.Bundle
import androidx.lifecycle.lifecycleScope
import com.camera_app.data.datasource.AuthRemoteDataSourceImpl
import com.camera_app.data.datasource.PairingRemoteDataSource
import com.camera_app.domain.repository.AuthRepositoryImpl
import com.camera_app.domain.usecase.LoginUserUseCase
import com.camera_app.domain.usecase.RegisterUserUseCase
import com.thingclips.smart.home.sdk.ThingHomeSdk
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.launch
import android.util.Log
import com.camera_app.domain.usecase.AddHomeWithNameUseCase
import com.camera_app.domain.usecase.CancelAccountUseCase
import com.camera_app.domain.usecase.LogOutUserUseCase
import com.camera_app.presentation.TuyaCameraPlatformViewFactory
import com.thingclips.smart.sdk.api.IResultCallback
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.wifi.WifiInfo
import android.net.wifi.WifiManager
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.camera_app.presentation.EncryptedImageViewFactory
import com.camera_app.presentation.LiveCameraPlatformView
import com.camera_app.presentation.TimelinePlatformViewFactory
import com.camera_app.presentation.TuyaCameraPlatformViewRegistry
import com.camera_app.multi_camera.TuyaMultiCameraManager
import com.camera_app.multi_camera.TuyaMultiCameraPlugin
import com.camera_app.multi_camera.TuyaMultiCameraViewFactory
import com.thing.smart.miniappclient.ThingMiniAppClient
import com.thingclips.smart.android.ble.api.ScanDeviceBean
import com.thingclips.smart.android.camera.sdk.bean.CollectionPointBean
import com.thingclips.smart.api.MicroContext
import com.thingclips.smart.bizbundle.initializer.BizBundleInitializer
import com.thingclips.smart.home.sdk.callback.IThingResultCallback
import com.thingclips.smart.scene.business.api.IThingSceneBusinessService
import com.thingclips.smart.sdk.api.WifiSignalListener


import com.camera_app.cloud_playback.CloudRenderViewFactory
import com.camera_app.cloud_playback.TuyaCloudPlaybackPlugin

import java.util.UUID


class MainActivity : FlutterActivity() {
    private var iThingSceneBusinessService: IThingSceneBusinessService? = null

    private val CHANNEL = "tuya_auth"
    private var pairingEventSink: EventChannel.EventSink? = null
    private var pairingResultSink: EventChannel.EventSink? = null
    private var pairingEventTuya: EventChannel.EventSink? = null
    private var qrPairingStatusSink: EventChannel.EventSink? = null

    // 🔥 Native System PiP Control
    private var isPiPEnabled = false
    private val PIP_CHANNEL = "pip_controller"
    private var pipMethodChannel: MethodChannel? = null

    // 🎥 Multi-Camera Plugin
    private var multiCameraPlugin: TuyaMultiCameraPlugin? = null


    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        ThingMiniAppClient
            .initialClient()
            .initialize();

        requestPermissionsIfNeeded()
        BizBundleInitializer.onLogin()

        // 🔔 Handle doorbell push notification if app was opened from one
        handleDoorbellIntent(intent)

                try {
            iThingSceneBusinessService = MicroContext.findServiceByInterface(
                IThingSceneBusinessService::class.java.name
            )
        } catch (e: Exception) {
            Log.e("TuyaScene", "⚠️ Scene service chưa sẵn sàng: ${e.message}")
            iThingSceneBusinessService = null
        }
        // Đăng ký home service (quan trọng cho VAS/Family)

        TuyaSmartSceneHandler(this, flutterEngine!!.dartExecutor.binaryMessenger)
        TuyaCloudStorageHandler(this, flutterEngine!!.dartExecutor.binaryMessenger)
        flutterEngine?.dartExecutor?.binaryMessenger?.let {
            MethodChannel(it, CHANNEL).setMethodCallHandler { call, result ->
                when (call.method) {
                    "sendVerifyCode" -> {
                        val email = call.argument<String>("email") ?: ""
                        val countryCode = call.argument<String>("countryCode") ?: ""
                        val type = call.argument<Int>("type") ?: 1

                        val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                        lifecycleScope.launch {
                            try {
                                val sendResult = dataSource.sendVerifyCode(email, countryCode, type)
                                if (sendResult.isSuccess) {
                                    result.success("success")
                                } else {
                                    result.error("SEND_FAILED", sendResult.exceptionOrNull()?.message, null)
                                }
                            } catch (e: Exception) {
                                result.error("SEND_FAILED", e.message, null)
                            }
                        }
                    }
                    "verifyCode" -> {
                        val email = call.argument<String>("email") ?: ""
                        val countryCode = call.argument<String>("countryCode") ?: ""
                        val code = call.argument<String>("code") ?: ""
                        val type = call.argument<Int>("type") ?: 1
                        val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                        lifecycleScope.launch {
                            try {
                                val verifyResult = dataSource.verifyCode(email, countryCode, code, type)
                                if (verifyResult.isSuccess) {
                                    result.success("success")
                                } else {
                                    result.error("VERIFY_FAILED", verifyResult.exceptionOrNull()?.message, null)
                                }
                            } catch (e: Exception) {
                                result.error("VERIFY_FAILED", e.message, null)
                            }
                        }
                    }
                    "updateNickname" -> {
                        val nickname = call.argument<String>("nickname") ?: ""
                        val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                        lifecycleScope.launch {
                            try {
                                val resultNickname = dataSource.updateNickname(nickname)
                                if (resultNickname.isSuccess) {
                                    result.success("success")
                                } else {
                                    result.error("UPDATE_NICKNAME_FAILED", resultNickname.exceptionOrNull()?.message, null)
                                }
                            } catch (e: Exception) {
                                result.error("UPDATE_NICKNAME_FAILED", e.message, null)
                            }
                        }
                    }


                    "reset_password" -> {
                        val email = call.argument<String>("email") ?: ""
                        val countryCode = call.argument<String>("countryCode") ?: ""
                        val emailCode = call.argument<String>("emailCode") ?: ""
                        val newPassword = call.argument<String>("newPassword") ?: ""
                        val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                        lifecycleScope.launch {
                            try {
                                val resetResult = dataSource.resetpasswordWithEmail(countryCode, email, emailCode, newPassword)
                                if(resetResult.isSuccess){
                                    result.success("success")
                                }else{
                                    result.error("RESET_FAILED", resetResult.exceptionOrNull()?.message, null)
                                }
                            }catch (e: Exception) {
                                result.error("RESET_FAILED", e.message, null)
                            }
                        }
                    }
                    "tuya_login" -> {
                        val account = call.argument<String>("account") ?: ""
                        val password = call.argument<String>("password") ?: ""
                        val countryCode = call.argument<String>("countryCode") ?: ""
                        val method = call.argument<String>("method") ?: if (account.contains("@")) "email" else "phone"
                        val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                        val repository = AuthRepositoryImpl(dataSource)
                        val loginUseCase = LoginUserUseCase(repository)

                        lifecycleScope.launch {
                            try {
                                val loginResult = when (method) {
                                    "email" -> loginUseCase(account, password, countryCode)
//////////////////////////////////////////////////////////////////////////////////////////

                                    else -> throw IllegalArgumentException("Method không hợp lệ: $method")
                                }

                                if (loginResult.isSuccess) {

                                    result.success(loginResult.getOrNull())  // 👈 Fix here: trả về JSON Map thay vì "success"
                                } else {
                                    result.error("LOGIN_FAILED", loginResult.exceptionOrNull()?.message, null)
                                }
                            } catch (e: Exception) {
                                result.error("LOGIN_FAILED", e.message, null)
                            }
                        }
                    }

                    "loginGoogle" -> {
                        val idToken = call.argument<String>("idToken") ?: ""
                        val countryCode = call.argument<String>("countryCode") ?: "84"

                        if (idToken.isEmpty()) {
                            result.error("INVALID_TOKEN", "Google ID Token is missing", null)
                            return@setMethodCallHandler
                        }

                        val dataSource = AuthRemoteDataSourceImpl(
                            this,
                            flutterEngine!!.dartExecutor.binaryMessenger,
                            pairingEventSink,
                            pairingResultSink
                        )

                        lifecycleScope.launch {
                            try {
                                val loginResult = dataSource.loginWithGoogle(countryCode, idToken)

                                if (loginResult.isSuccess) {
                                    // 🔥 Return JSON Map to Flutter
                                    result.success(loginResult.getOrNull())
                                } else {
                                    result.error("GOOGLE_LOGIN_FAILED", loginResult.exceptionOrNull()?.message, null)
                                }
                            } catch (e: Exception) {
                                result.error("GOOGLE_LOGIN_FAILED", e.message, null)
                            }
                        }
                    }



                    "loginFacebook" -> {
                        val idToken = call.argument<String>("token") ?: ""
                        val countryCode = call.argument<String>("countryCode") ?: "84"

                        if (idToken.isEmpty()) {
                            result.error("INVALID_TOKEN", "Google ID Token is missing", null)
                            return@setMethodCallHandler
                        }

                        val dataSource = AuthRemoteDataSourceImpl(
                            this,
                            flutterEngine!!.dartExecutor.binaryMessenger,
                            pairingEventSink,
                            pairingResultSink
                        )

                        lifecycleScope.launch {
                            try {
                                val loginResult = dataSource.loginFacebook(countryCode, idToken)

                                if (loginResult.isSuccess) {
                                    // 🔥 Return JSON Map to Flutter
                                    result.success(loginResult.getOrNull())
                                } else {
                                    result.error("GOOGLE_LOGIN_FAILED", loginResult.exceptionOrNull()?.message, null)
                                }
                            } catch (e: Exception) {
                                result.error("GOOGLE_LOGIN_FAILED", e.message, null)
                            }
                        }
                    }

                    //    ! Xoá tài khoản
                    "cancel_account" -> {
                        val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                        val repository = AuthRepositoryImpl(dataSource)


                        val cancelUseCase = CancelAccountUseCase(repository)

                        lifecycleScope.launch {
                            try {
                                val cancelResult = cancelUseCase()
                                if (cancelResult.isSuccess) {
                                    result.success("success")
                                } else {
                                    result.error("CANCEL_FAILED", cancelResult.exceptionOrNull()?.message, null)
                                }
                            } catch (e: Exception) {
                                result.error("CANCEL_FAILED", e.message, null)
                            }
                        }
                    }

                    "logout" -> {
                        val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                        val repository = AuthRepositoryImpl(dataSource)


                        val logoutUseCase = LogOutUserUseCase(repository)

                        lifecycleScope.launch {
                            try {
                                val logout = logoutUseCase()
                                if (logout.isSuccess) {
                                    BizBundleInitializer.onLogout(this@MainActivity)
                                    result.success("success")
                                } else {
                                    result.error("LOGOUT_FAILED", logout.exceptionOrNull()?.message, null)
                                }
                            } catch (e: Exception) {
                                result.error("LOGOUT_FAILED", e.message, null)
                            }
                        }
                    }
                    "check_session" -> {
                        val isLoggedIn = ThingHomeSdk.getUserInstance().isLogin
                        if (isLoggedIn) {
                            val user = ThingHomeSdk.getUserInstance().user

                            result.success(
                                hashMapOf(
                                    "isLogin" to true,
                                    "uid" to (user?.uid),
                                    "username" to (user?.username ?: ""),
                                    "email" to (user?.email ?: ""),
                                    "phone" to (user?.mobile ?: ""),
                                    "sid" to (user?.sid ?: "")
                                )
                            )
                        } else {
                            result.success(mapOf("isLoggedIn" to false))
                        }
                    }
                    "registerWithEmail" -> {
                        val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                        val repository = AuthRepositoryImpl(dataSource)

                        val  registerUseCase = RegisterUserUseCase(repository)
                        val email = call.argument<String>("email") ?: ""
                        val password = call.argument<String>("password") ?: ""
                        val countryCode = call.argument<String>("countryCode") ?: ""
                        val code = call.argument<String>("code") ?: "1"


                        lifecycleScope.launch {

                            try {
                                val registerResult = registerUseCase(email, password, countryCode, code)
                                if (registerResult.isSuccess) {
                                    val userMap = mapOf(
                                        "id" to UUID.randomUUID().toString(),
                                        "name" to email.substringBefore("@"),
                                        "email" to email,
                                        "phone" to "",
                                        "profilePicture" to ""
                                    )
                                    result.success(userMap)  // ✅ trả về Map<String, Any>
                                } else {
                                    result.error("REGISTER_FAILED", registerResult.exceptionOrNull()?.message, null)
                                }
                            } catch (e: Exception) {
                                result.error("REGISTER_FAILED", e.message, null)
                            }
                        }
                    }

                    else -> {
                        result.notImplemented()
                    }
                }
            }


            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger,  "tuya_user_profile")
                .setMethodCallHandler { call, result ->
                    when (call.method) {

                        "getUserInfo" -> {
                            val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                            lifecycleScope.launch {
                                try {
                                    val userInfoResult = dataSource.getUserInfo()
                                    if (userInfoResult.isSuccess) {
                                        result.success(userInfoResult.getOrNull()) // 👈 Trả về Map<String, Any>
                                    } else {
                                        result.error("GET_USER_INFO_FAILED", userInfoResult.exceptionOrNull()?.message, null)
                                    }
                                } catch (e: Exception) {
                                    result.error("GET_USER_INFO_FAILED", e.message, null)
                                }
                            }
                        }
                        "updateNickname" -> {
                            val nickname = call.argument<String>("nickname") ?: ""
                            val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                            lifecycleScope.launch {
                                try {
                                    val resultNickname = dataSource.updateNickname(nickname)
                                    if (resultNickname.isSuccess) {
                                        result.success("success")
                                    } else {
                                        result.error("UPDATE_NICKNAME_FAILED", resultNickname.exceptionOrNull()?.message, null)
                                    }
                                } catch (e: Exception) {
                                    result.error("UPDATE_NICKNAME_FAILED", e.message, null)
                                }
                            }
                        }
                        "updateUserLocation" -> {
                            val lat = call.argument<Double>("lat") ?: 0.0
                            val lon = call.argument<Double>("lon") ?: 0.0
                            val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)

                            lifecycleScope.launch {
                                try {
                                    Log.d("TuyaDebug", "🛰 Calling SDK with lat=$lat, lon=$lon")
                                    val res = dataSource.updateUserLocation(lat, lon)
                                    if (res.isSuccess) {
                                        Log.d("TuyaDebug", "✅ Update location success")
                                        result.success("success")
                                    } else {
                                        Log.e("TuyaDebug", "❌ SDK failed: ${res.exceptionOrNull()?.message}")
                                        result.error("LOCATION_UPDATE_FAILED", res.exceptionOrNull()?.message, null)
                                    }
                                } catch (e: Exception) {
                                    Log.e("TuyaDebug", "❌ Exception: ${e.message}")
                                    result.error("LOCATION_UPDATE_FAILED", e.message, null)
                                }
                            }
                        }




                        else -> {
                            result.notImplemented()
                        }
                    }
                }


            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger,  "smart_scenes")
                .setMethodCallHandler { call, result ->
                    when (call.method) {
                        "getSimpleSceneList" -> {}
                    }}

            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, "tuya_device_pairing").setMethodCallHandler { call, result ->
                when (call.method) {
                    "getToken" -> {
                        val homeIdNumber = call.argument<Number>("homeId")
                        val homeId = homeIdNumber?.toLong()

                        if (homeId == null || homeId <= 0) {
                            Log.e("FlutterMethodCall", "❌ Invalid or missing homeId")
                            result.error("INVALID_HOME_ID", "homeId is missing or invalid", null)
                            return@setMethodCallHandler
                        }

                        val dataSource = AuthRemoteDataSourceImpl(
                            this,
                            flutterEngine!!.dartExecutor.binaryMessenger,
                            pairingEventSink,
                            pairingResultSink
                        )
                        val repository = AuthRepositoryImpl(dataSource)

                        lifecycleScope.launch {
                            try {
                                Log.d("FlutterMethodCall", "🔑 Getting token for homeId=$homeId")
                                val tokenResult = repository.getToken(homeId)
                                if (tokenResult.isSuccess) {
                                    val token = tokenResult.getOrNull()
                                    Log.d("FlutterMethodCall", "✅ Got token: $token")
                                    result.success(token)
                                } else {
                                    val errorMsg = tokenResult.exceptionOrNull()?.message
                                    Log.e("FlutterMethodCall", "❌ Get token failed: $errorMsg")
                                    result.error("GET_TOKEN_FAILED", errorMsg, null)
                                }
                            } catch (e: Exception) {
                                Log.e(
                                    "FlutterMethodCall",
                                    "💥 Exception in getToken: ${e.message}",
                                    e
                                )
                                result.error("GET_TOKEN_FAILED", e.message, null)
                            }
                        }
                    }
                    "generateQRCode" -> {
                        val ssid = call.argument<String>("ssid") ?: ""
                        val password = call.argument<String>("password") ?: ""
                        val token = call.argument<String>("token") ?: ""
                        val timeout = call.argument<Int>("timeout")?.toLong() ?: 1200

                        val dataSource = AuthRemoteDataSourceImpl(
                            this,
                            flutterEngine!!.dartExecutor.binaryMessenger,
                            null,
                            null
                        )

                        lifecycleScope.launch {
                            try {
                                val resultQr =
                                    dataSource.startConfigWifiDevice(ssid, password, token, timeout)
                                if (resultQr.isSuccess) {
                                    result.success(resultQr.getOrNull()) // Trả về URL QR code cho Flutter render
                                } else {
                                    result.error(
                                        "START_PAIRING_FAILED",
                                        resultQr.exceptionOrNull()?.message,
                                        null
                                    )
                                }
                            } catch (e: Exception) {
                                result.error("START_PAIRING_FAILED", e.message, null)
                            }
                        }
                    }

//                    ! Pair with QR Code on Device
                    "startPairingQRCode" -> {
                        val ssid = call.argument<String>("ssid") ?: ""
                        val password = call.argument<String>("password") ?: ""
                        val token = call.argument<String>("token") ?: ""
                        val timeout = call.argument<Int>("timeout") ?: 100
                        val dataSource = AuthRemoteDataSourceImpl(
                            this,
                            flutterEngine!!.dartExecutor.binaryMessenger,
                            pairingEventTuya,          // EventChannel name = tuya_pairing_events
                            pairingResultSink          // EventSink để bắn sự kiện về Flutter
                        )

                        lifecycleScope.launch {
                            try {
                                dataSource.startQrPairing(
                                    ssid = ssid,
                                    password = password,
                                    token = token,
                                    result = result          // MethodChannel.Result để trả về true/false cho Flutter
                                )
                            } catch (e: Exception) {
                                result.error("START_PAIRING_FAILED", e.message, null)
                            }
                        }
                    }

                    //    ! Pair device khi scan QR code trên thiết bị
                    "startQrCodeDevicePairing" -> {
                        val url = call.argument<String>("url") ?: ""
                        val homeIdNumber = call.argument<Number>("homeId")
                        val homeId = homeIdNumber?.toLong() ?: 0L
                        val timeout = call.argument<Int>("timeout")?.toLong() ?: 100L

                        if (url.isEmpty()) {
                            result.error("INVALID_URL", "URL from QR code is empty", null)
                            return@setMethodCallHandler
                        }

                        // Sử dụng PairingRemoteDataSource thay vì AuthRemoteDataSource
                        val pairingDataSource = PairingRemoteDataSource(
                            context = this,
                            pairingEventSink = pairingEventTuya,
                            pairingResultSink = pairingResultSink,
                            messenger = flutterEngine!!.dartExecutor.binaryMessenger
                        )

                        lifecycleScope.launch {
                            try {
                                Log.d("QRPairing", "🚀 Starting QR device pairing with URL: $url")
                                val pairingResult = pairingDataSource.startQrCodePairing(url, homeId, timeout)

                                if (pairingResult.isSuccess) {
                                    val devId = pairingResult.getOrNull()
                                    qrPairingStatusSink?.success(
                                        mapOf(
                                            "status" to "success",
                                            "devId" to devId
                                        )
                                    )

                                    result.success(mapOf(
                                        "success" to true,
                                        "devId" to devId
                                    ))
                                } else {
                                    val errorMsg = pairingResult.exceptionOrNull()?.message
                                    qrPairingStatusSink?.success(
                                        mapOf(
                                            "status" to "error",
                                            "message" to errorMsg
                                        )
                                    )

                                    result.error(
                                        "QR_DEVICE_PAIRING_FAILED",
                                        errorMsg,
                                        null
                                    )
                                }
                            } catch (e: Exception) {
                                Log.e("QRPairing", "💥 Exception during pairing: ${e.message}")
                                result.error("QR_DEVICE_PAIRING_FAILED", e.message, null)
                            }
                        }
                    }


//                    "destroy_pairing" -> {
//
//                        pairingDataSource.destroyPairing()
//                        result.success(true)
//                    }
                }}
                    MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger,  "tuya_home")
                .setMethodCallHandler { call, result ->
                    val dataSource = AuthRemoteDataSourceImpl(
                        this,
                        flutterEngine!!.dartExecutor.binaryMessenger,
                        pairingEventSink,
                        pairingResultSink
                    )
                    when (call.method) {
                          "createHome" -> {
                            val name = call.argument<String>("name") ?: "My Home"
                            val lat = call.argument<Double>("lat") ?: 0.0
                            val lon = call.argument<Double>("lon") ?: 0.0
                            val geoName = call.argument<String>("geoName") ?: "Vietnam"
                            val rooms = call.argument<List<String>>("rooms") ?: listOf("Living Room")
                            val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                            val repository = AuthRepositoryImpl(dataSource)
                            val addHomeUseCase = AddHomeWithNameUseCase(repository)
                            lifecycleScope.launch {
                                try {
                                    val resultAdd = addHomeUseCase(name, lat, lon, geoName, rooms)
                                    if (resultAdd.isSuccess) {
                                        val homeId = resultAdd.getOrNull()
                                        result.success(mapOf("homeId" to homeId)) // ✅ trả về Map<String, dynamic>
                                    } else {
                                        result.error("ADD_HOME_FAILED", resultAdd.exceptionOrNull()?.message, null)
                                    }
                                } catch (e: Exception) {
                                    result.error("ADD_HOME_FAILED", e.message, null)
                                }
                            }
                        }

//
                        "queryHomeList" -> {
                            lifecycleScope.launch {
                                Log.d("queryHomeList","Gọi nè")
                                try {
                                    val resultList = dataSource.queryHomeList()
                                    if (resultList.isSuccess) {
                                        Log.d("FlutterMethodCall", "✅ Query home list success")
                                        result.success(resultList.getOrNull())
                                    } else {
                                        result.error("QUERY_HOME_LIST_FAILED", resultList.exceptionOrNull()?.message, null)
                                    }
                                } catch (e: Exception) {
                                    result.error("QUERY_HOME_LIST_FAILED", e.message, null)
                                }
                            }
                        }

                        "getRoomCurrentHome" -> {
                            val dataSource = AuthRemoteDataSourceImpl(this, flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                            lifecycleScope.launch {
                                Log.d("queryHomeList","Gọi getCurrentHome")
                                try {
                                    val resultList = dataSource.getRoomCurrentHome()
                                    if (resultList.isSuccess) {
                                        Log.d("FlutterMethodCall", "✅ Get current home list success")
                                        result.success(resultList.getOrNull())
                                    } else {
                                        result.error("QUERY_HOME_LIST_FAILED", resultList.exceptionOrNull()?.message, null)
                                    }
                                } catch (e: Exception) {
                                    result.error("QUERY_HOME_LIST_FAILED", e.message, null)
                                }
                            }
                        }

//                        Create Group================================================================================================
                        "createGroup" -> {
                            val homeId = call.argument<Number>("homeId")?.toLong() ?: 0L
                            val productId = call.argument<String>("productId") ?: ""
                            val name = call.argument<String>("name") ?: "My Group"
                            val deviceIds = call.argument<List<String>>("deviceIds") ?: emptyList()

                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )
                            dataSource.createGroup(homeId, productId, name, deviceIds, result)
                        }

                        "addOrUpdateGroup" -> {
                            val homeId = call.argument<Number>("homeId")?.toLong() ?: 0L
                            val productId = call.argument<String>("productId") ?: ""
                            val name = call.argument<String>("name") ?: "My Group"
                            val deviceIds = call.argument<List<String>>("deviceIds") ?: emptyList()

                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )
                            dataSource.addOrUpdateGroup(homeId, productId, name, deviceIds, result)
                        }


                        "updateGroup" -> {
                            val groupId = call.argument<Number>("groupId")?.toLong() ?: 0L
                            val deviceIds = call.argument<List<String>>("deviceIds") ?: emptyList()

                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )
                            dataSource.updateGroup(groupId, deviceIds, result)
                        }
//  ------------------------------------- BizBundle DEVICE -------------------------------------
                        "fetchDeviceListBiz" -> {
                            val homeId = call.argument<Number>("homeId")?.toLong() ?: 0L
                            val devId = call.argument<String>("devId") ?: ""
                            dataSource.fetchDeviceListBiz(homeId, devId, result)
                        }
                        "createOrUpdateGroupBiz" -> {
                            val homeId = call.argument<Number>("homeId")?.toLong() ?: 0L
                            val devId = call.argument<String>("devId") ?: ""
                            val devices = call.argument<List<String>>("deviceIds") ?: emptyList()
                            dataSource.createOrUpdateGroupBiz(homeId, devId, devices, result)
                        }
                        "updateGroupBiz" -> {
                            val homeId = call.argument<Number>("homeId")?.toLong() ?: 0L
                            val groupId = call.argument<Number>("groupId")?.toLong() ?: 0L
                            val devices = call.argument<List<String>>("deviceIds") ?: emptyList()
                            dataSource.updateGroupBiz(homeId, groupId, devices, result)
                        }
                        "dismissGroupBiz" -> {
                            val homeId = call.argument<Number>("homeId")?.toLong() ?: 0L
                            val groupId = call.argument<Number>("groupId")?.toLong() ?: 0L
                            dataSource.dismissGroupBiz(homeId, groupId, result)
                        }
//  ================================================================================================================================================================
                        "removeRoomFromHome" -> {
                            val roomId = call.argument<Number>("roomId")?.toLong()
                            Log.d("RemoveTuyaRoom", "🚀 remove called with: $roomId")

                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )

                            if (roomId == null) {
                                result.success(mapOf("success" to false, "error" to "Missing or invalid roomId"))
                                return@setMethodCallHandler
                            }

                            lifecycleScope.launch {
                                val success = dataSource.removeRoomFromHome(roomId)
                                success.fold(
                                    onSuccess = {
                                        result.success(mapOf("success" to true)) // ✅ Fix tại đây
                                    },
                                    onFailure = {
                                        result.success(mapOf("success" to false, "error" to it.message)) // Để Flutter đọc error['error']
                                    }
                                )
                            }
                        }
                        "getDevicesOfRoom" -> {
                            val homeId = call.argument<Number>("homeId")?.toLong()
                            val roomId = call.argument<Number>("roomId")?.toLong()
                            if (homeId == null || roomId == null) {
                                result.success(mapOf("success" to false, "error" to "Thiếu homeId hoặc roomId"))
                                return@setMethodCallHandler
                            }
                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )
                            lifecycleScope.launch {
                                dataSource.getDevicesOfRoom(homeId, roomId, result) // ✅ gọi hàm của bạn ở đây
                            }
                        }
                        "addDeviceToRoom" -> {
                            val devId = call.argument<String>("devId") ?: ""
                            val homeIdStr = call.argument<String>("homeId")
                            val roomId = call.argument<Number>("roomId")?.toLong()
                            val homeId =  homeIdStr?.toLongOrNull()
                            if (homeId == null || roomId == null) {
                                result.success(mapOf("success" to false, "error" to "Thiếu homeId hoặc roomId"))
                                return@setMethodCallHandler
                            }
                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )
                            lifecycleScope.launch {
                                val addDeviceToRoomResult  =   dataSource.addDeviceToRoom(devId,roomId)
                                if (addDeviceToRoomResult.isSuccess) {
                                    result.success(mapOf("success" to true))
                                } else {
                                    result.success(mapOf(
                                        "success" to false,
                                        "error" to addDeviceToRoomResult.exceptionOrNull()?.message
                                    ))
                                }
                            }
                        }

                        "removeDeviceFromRoom" -> {
                            val devId = call.argument<String>("devId") ?: ""
                            val homeIdStr = call.argument<String>("homeId")
                            val roomId = call.argument<Number>("roomId")?.toLong()
                            val homeId =  homeIdStr?.toLongOrNull()
                            if (homeId == null || roomId == null) {
                                result.success(mapOf("success" to false, "error" to "Thiếu homeId hoặc roomId"))
                                return@setMethodCallHandler
                            }
                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )
                            lifecycleScope.launch {
                             val removeDeviceFromRoomResult =    dataSource.removeDeviceFromRoom(devId,roomId)
                                if (removeDeviceFromRoomResult.isSuccess) {
                                    result.success(mapOf("success" to true))
                                } else {
                                    result.success(mapOf(
                                        "success" to false,
                                        "error" to removeDeviceFromRoomResult.exceptionOrNull()?.message
                                    ))
                                }
                            }
                        }
                        "getCurrentHomeId" -> {
                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )
                            val repository = AuthRepositoryImpl(dataSource)
                            val addHomeUseCase = AddHomeWithNameUseCase(repository)

                            lifecycleScope.launch {
                                try {
                                    // ✅ Dùng getOrCreateFirstHomeId() giống Swift để lấy đúng home đầu tiên
                                    val homeIdResult = dataSource.getOrCreateFirstHomeId()
                                    var homeId: Long? = null

                                    if (homeIdResult.isSuccess) {
                                        homeId = homeIdResult.getOrNull()
                                        Log.d("HOMEID", "✅ Home đầu tiên là: $homeId (luôn cố định)")
                                    } else {
                                        // Nếu chưa có → tạo mới
                                        Log.d("HOMEID", "⚠️ Chưa có home, tạo mới...")
                                        val addResult = addHomeUseCase("My Home", 0.0, 0.0, "Vietnam", listOf("Living Room"))
                                        if (addResult.isFailure) {
                                            result.error("ADD_HOME_FAILED", addResult.exceptionOrNull()?.message, null)
                                            return@launch
                                        }
                                        homeId = addResult.getOrNull()
                                    }

                                    if (homeId != null) {
                                        result.success(mapOf("homeId" to homeId))
                                    } else {
                                        result.success(null)
                                    }

                                } catch (e: Exception) {
                                    result.error("GET_HOME_ID_FAILED", e.message, null)
                                }
                            }
                        }





                        "updateRoomName" ->{
                            val roomId = call.argument<Number>("roomId")?.toLong()
                            val homeIdStr = call.argument<String>("homeId")
                            val homeId =  homeIdStr?.toLongOrNull()
                            if (homeId == null || roomId == null) {
                                result.success(mapOf("success" to false, "error" to "Thiếu homeId hoặc roomId"))
                                return@setMethodCallHandler
                            }
                            val roomName = call.argument<String>("roomName") ?: ""
                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )
                            lifecycleScope.launch {
                                val updateResult = dataSource.updateRoomName(roomId, homeId, roomName)
                                if (updateResult.isSuccess) {
                                    result.success(mapOf("success" to true))
                                } else {
                                    result.success(mapOf(
                                        "success" to false,
                                        "error" to updateResult.exceptionOrNull()?.message
                                    ))
                                }
                            }

                        }


                        "addRoomToCurrentHome" -> {
                            val roomName = call.argument<String>("roomName")
                            Log.d("TuyaRoom", "🚀 addRoomToCurrentHome called with: $roomName")

                            if (roomName == null || roomName.isEmpty()) {
                                Log.e("TuyaRoom", "❌ roomName is null or empty")
                                result.success(mapOf("success" to false, "error" to "Missing room name"))
                                return@setMethodCallHandler
                            }

                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )

                            lifecycleScope.launch {
                                try {
                                    Log.d("TuyaRoom", "🔧 Calling dataSource.addRoomToCurrentHome...")
                                    val addResult = dataSource.addRoomToCurrentHome(roomName)
                                    if (addResult.isSuccess) {
                                        Log.d("TuyaRoom", "✅ Room added: ${addResult.getOrNull()}")
                                        result.success(addResult.getOrNull())
                                    } else {
                                        Log.e("TuyaRoom", "❌ Failed to add room: ${addResult.exceptionOrNull()?.message}")
                                        result.success(mapOf("success" to false, "error" to addResult.exceptionOrNull()?.message))
                                    }
                                } catch (e: Exception) {
                                    Log.e("TuyaRoom", "💥 Exception during addRoomToCurrentHome: ${e.message}", e)
                                    result.success(mapOf("success" to false, "error" to e.message))
                                }
                            }
                        }


                        "getDeviceById" -> {
                            val devId = call.argument<String>("devId") ?: ""
                            Log.d("TuyaDebug", "📥 Đã nhận getDeviceById với devId=$devId")
                            val dataSource = AuthRemoteDataSourceImpl(this, flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)

                            dataSource.getDeviceById(devId) { deviceMap ->
                                if (deviceMap != null) {
                                    result.success(deviceMap)
                                } else {
                                    result.error("NOT_FOUND", "Không tìm thấy thiết bị với devId $devId", null)
                                }
                            }
                        }
                        "getDpList" -> {
                            val devId = call.argument<String>("devId") ?: return@setMethodCallHandler result.error("INVALID_DEV_ID", "Missing devId", null)
                            val deviceBean = ThingHomeSdk.getDataInstance().getDeviceBean(devId)

                            if (deviceBean == null) {
                                result.error("DEVICE_NOT_FOUND", "Device with devId $devId not found", null)
                                return@setMethodCallHandler
                            }

                            val schemaMap = deviceBean.getSchemaMap()
                            if (schemaMap == null) {
                                result.error("NO_SCHEMA", "No schemaMap found", null)
                                return@setMethodCallHandler
                            }

                            val dpList = schemaMap.map { (dpCode, schema) ->
                                mapOf(
                                    "dpId" to schema.id,
                                    "dpCode" to dpCode,
                                    "type" to schema.type,
                                    "mode" to schema.mode
                                )
                            }



                            result.success(dpList)
                        }
                        "getHomeDevicesDetail" -> {
                            val homeIdNumber = call.argument<Number>("homeId")
                            val homeId = homeIdNumber!!.toLong()
                            val dataSource = AuthRemoteDataSourceImpl(this, flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)

                            lifecycleScope.launch {
                                try {
                                    val resultDevices = dataSource.getHomeDevicesDetail(homeId)
                                    if (resultDevices.isSuccess) {
                                        result.success(resultDevices.getOrNull()) // Trả về Map<String, dynamic> cho Flutter
                                    } else {
                                        result.error("GET_HOME_DEVICES_FAILED", resultDevices.exceptionOrNull()?.message, null)
                                    }
                                } catch (e: Exception) {
                                    result.error("GET_HOME_DEVICES_FAILED", e.message, null)
                                }
                            }
                        }
                        "destroyPairing" -> {
                            val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                            dataSource.destroyPairing() // 👈 Gọi hàm destroy bên dataSource
                            result.success("destroyed")
                        }



                        "updateNameDevice" -> {
                            val deviceId = call.argument<String>("deviceId") ?: ""
                            val newName = call.argument<String>("newName") ?: "Unknown"
                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )
                            lifecycleScope.launch {
                                val renameResult = dataSource.renameDevice(deviceId, newName)
                                if (renameResult.isSuccess) {
                                    result.success(true)
                                } else {
                                    result.error("RENAME_FAILED", renameResult.exceptionOrNull()?.message, null)
                                }
                            }
                        }
                        else -> {
                            result.notImplemented()
                        }
                    }
                }

            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, "tuya_device_camera").setMethodCallHandler{call, result -> when (call.method){
                "getThumbnailPath" -> {
                    val deviceId = call.argument<String>("deviceId")
                    val path = context.getSharedPreferences("tuya_thumbnails", Context.MODE_PRIVATE)
                        .getString(deviceId, null)
                    result.success(path)
                }
                "deleteDevice" -> {
                    val deviceId = call.argument<String>("devId") ?: ""
                    val dataSource = AuthRemoteDataSourceImpl(
                        this,
                        flutterEngine!!.dartExecutor.binaryMessenger,
                        pairingEventSink,
                        pairingResultSink
                    )
                    lifecycleScope.launch {
                        val removeResult = dataSource.removeDevice(deviceId)
                        if (removeResult.isSuccess) {
                            result.success(true)
                        } else {
                            Log.e("TuyaRemove", "❌ Xoá thất bại: ${removeResult.exceptionOrNull()?.message}")
                            result.success(false) // ✅ Trả false thay vì throw PlatformException
                        }
                    }
                }

                "getWifiSignalStrength" -> {
                    val devId = call.argument<String>("deviceId")
                        ?: return@setMethodCallHandler result.error("INVALID_DEVICE_ID", "Missing devId", null)

                    // 🔎 Lấy SSID (Android 12+ dùng ConnectivityManager, thấp hơn thì WifiManager)
                    val ssid: String = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
                        val net = cm.activeNetwork
                        val caps = cm.getNetworkCapabilities(net)
                        val wi = caps?.transportInfo as? WifiInfo
                        (wi?.ssid?.removeSurrounding("\""))
                            ?.takeUnless { it.equals("<unknown ssid>", true) }
                            ?: "Unknown"
                    } else {
                        @Suppress("DEPRECATION")
                        val info = (applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager).connectionInfo
                        (info?.ssid?.removeSurrounding("\""))
                            ?.takeUnless { it.equals("<unknown ssid>", true) }
                            ?: "Unknown"
                    }
                    Log.d("TuyaWifi", "devId=$devId, ssid=$ssid")
                    val device = ThingHomeSdk.newDeviceInstance(devId)

                    var replied = false // tránh double-callback
                    device.requestWifiSignal(object : WifiSignalListener {
                        override fun onSignalValueFind(signal: String?) {
                            if (!replied) {
                                replied = true
                                result.success(
                                    mapOf(
                                        "success" to true,
                                        "signalStrength" to signal, // tuya trả gì gửi nấy
                                        "ssid" to ssid
                                    )
                                )
                            }
                        }

                        override fun onError(errorCode: String?, errorMsg: String?) {
                            if (!replied) {
                                replied = true
                                result.success(
                                    mapOf(
                                        "success" to false,
                                        "error" to errorMsg,
                                        "ssid" to ssid // vẫn gửi kèm SSID để debug cho tiện
                                    )
                                )
                            }
                        }
                    })
                }


            }
          }

            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, "tuya_device_sharing_control").setMethodCallHandler{call, result -> when (call.method){
                    "getDeviceShareMemberList" -> {}
                "getMemberListSharedWDevId" -> {}

                else -> {
                    result.notImplemented()
                }
            } }
//! tuya_bluetooth_scanner
            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, "tuya_bluetooth_scanner").setMethodCallHandler{call, result ->
                // Tạo service mỗi lần để lấy giá trị sink mới nhất
                val bluetoothService = com.camera_app.bluetooth.TuyaBluetoothService(this, pairingEventSink, pairingResultSink)
                Log.d("TuyaBluetooth", "📡 Method called: ${call.method}, eventSink=${pairingEventSink != null}")

                when(call.method){
                //! Scan device Bluetooth
                "startBleScan" -> {
                    val args = call.arguments as? Map<*, *>
                    val timeout = (args?.get("timeout") as? Number)?.toLong() ?: 60000L
                    bluetoothService.startLeScan(timeout)
                    result.success("started")
                }

                "stopBleScan" -> {
                    bluetoothService.stopLeScan()
                    result.success("stopped")
                }

                //! Get device info (name, icon) from cloud
                "getDeviceInfo" -> {
                    val args = call.arguments as Map<*, *>
                    val productId = args["productId"] as String
                    val uuid = args["uuid"] as String
                    val mac = args["mac"] as? String

                    bluetoothService.getDeviceInfo(productId, uuid, mac) { res ->
                        res.fold(
                            onSuccess = { info -> result.success(info) },
                            onFailure = { e -> result.error("GET_DEVICE_INFO_FAILED", e.message, null) }
                        )
                    }
                }

                //! Start Pure BLE pairing (no WiFi needed)
                "startPureBleActivator" -> {
                    val args = call.arguments as Map<*, *>
                    val scanBean = ScanDeviceBean().apply {
                        uuid = args["uuid"] as String
                        productId = args["productId"] as String
                        address = args["address"] as? String
                        deviceType = (args["deviceType"] as? Number)?.toInt() ?: 0
                        flag = (args["flag"] as? Number)?.toInt() ?: 0
                    }
                    val homeId = (args["homeId"] as? Number)?.toLong() ?: 0L
                    val timeout = (args["timeout"] as? Number)?.toLong() ?: 60000L

                    if (homeId > 0) {
                        bluetoothService.startPureBleActivator(scanBean, homeId, timeout)
                        result.success("started")
                    } else {
                        // Tự động lấy homeId nếu không truyền
                        val dataSource = AuthRemoteDataSourceImpl(this, flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink, pairingResultSink)
                        val repository = AuthRepositoryImpl(dataSource)
                        lifecycleScope.launch {
                            val homeListResult = repository.queryHomeList()
                            val fetchedHomeId = homeListResult.getOrNull()?.firstOrNull()?.get("homeId")?.let { it as? Number }?.toLong()
                            if (fetchedHomeId != null && fetchedHomeId > 0) {
                                bluetoothService.startPureBleActivator(scanBean, fetchedHomeId, timeout)
                                result.success("started")
                            } else {
                                result.error("NO_HOME_ID", "Không có homeId", null)
                            }
                        }
                    }
                }

                //! Stop Pure BLE pairing
                "stopPureBleActivator" -> {
                    val uuid = call.argument<String>("uuid") ?: ""
                    bluetoothService.stopPureBleActivator(uuid)
                    result.success("stopped")
                }

                //! Start Combo pairing (BLE + WiFi) - existing logic with new service
                "startPairingDeviceBluetooth" -> {
                    val args = call.arguments as Map<*, *>
                    val scanBean = ScanDeviceBean().apply {
                        uuid = args["uuid"] as String
                        productId = args["productId"] as String
                        address = args["address"] as? String
                        deviceType = (args["deviceType"] as? Number)?.toInt() ?: 0
                        configType = args["configType"] as? String
                        flag = (args["flag"] as? Number)?.toInt() ?: 0
                        mac = args["mac"] as? String
                    }
                    val ssid = args["ssid"] as String
                    val password = args["password"] as String

                    val dataSource = AuthRemoteDataSourceImpl(
                        this,
                        flutterEngine!!.dartExecutor.binaryMessenger,
                        pairingEventSink,
                        pairingResultSink
                    )
                    val repository = AuthRepositoryImpl(dataSource)
                    val addHomeUseCase = AddHomeWithNameUseCase(repository)

                    lifecycleScope.launch {
                        // 1. Query home list trước
                        val homeListResult = repository.queryHomeList()
                        var homeId = homeListResult
                            .getOrNull()
                            ?.firstOrNull()
                            ?.get("homeId")
                            ?.let { it as? Number }
                            ?.toLong()

                        // 2. Nếu chưa có home → tạo mới
                        if (homeId?.takeIf { it > 0 } == null) {
                            val addResult = addHomeUseCase(
                                "My Home",
                                0.0,
                                0.0,
                                "Vietnam",
                                listOf("Living Room")
                            )
                            if (addResult.isFailure) {
                                result.error("ADD_HOME_FAILED", addResult.exceptionOrNull()?.message, null)
                                return@launch
                            }
                            homeId = addResult.getOrNull()
                        }

                        // 3. Nếu có homeId hợp lệ → xin token rồi pairing
                        val finalHomeId = homeId?.takeIf { it > 0 }
                        if (finalHomeId != null) {
                            val tokenResult = repository.getToken(finalHomeId)
                            if (tokenResult.isSuccess) {
                                val token = tokenResult.getOrNull().orEmpty()
                                try {
                                    bluetoothService.startComboActivator(
                                        scanBean = scanBean,
                                        homeId = finalHomeId,
                                        ssid = ssid,
                                        password = password,
                                        token = token
                                    )
                                    result.success("started")
                                } catch (e: Exception) {
                                    result.error("PAIR_COMBO_FAILED", e.message, null)
                                }
                            } else {
                                result.error("GET_TOKEN_FAILED", tokenResult.exceptionOrNull()?.message, null)
                            }
                        } else {
                            result.error("NO_HOME_ID", "Không thể lấy homeId", null)
                        }
                    }
                }

                //! Stop Combo pairing
                "stopComboPairing" -> {
                    val uuid = call.argument<String>("uuid") ?: ""
                    bluetoothService.stopComboActivator(uuid)
                    result.success("stopped")
                }

                //! Connect to offline BLE device
                "connectDevice" -> {
                    val devId = call.argument<String>("devId") ?: ""
                    val timeout = call.argument<Number>("timeout")?.toLong() ?: 10000L
                    val forceConnect = call.argument<Boolean>("forceConnect") ?: false

                    if (devId.isNotEmpty()) {
                        bluetoothService.connectBleDevice(devId, timeout, forceConnect)
                        result.success(true)
                    } else {
                        result.error("INVALID_DEV_ID", "devId is required", null)
                    }
                }

                //! Disconnect BLE device
                "disconnectDevice" -> {
                    val devId = call.argument<String>("devId") ?: ""
                    if (devId.isNotEmpty()) {
                        bluetoothService.disconnectBleDevice(devId)
                        result.success(true)
                    } else {
                        result.error("INVALID_DEV_ID", "devId is required", null)
                    }
                }

                //! Check if device is online (local BLE)
                "isBleLocalOnline" -> {
                    val devId = call.argument<String>("devId") ?: ""
                    val isOnline = bluetoothService.isBleLocalOnline(devId)
                    result.success(isOnline)
                }

                //! Check if device is online (cloud + local)
                "isDeviceOnline" -> {
                    val devId = call.argument<String>("devId") ?: ""
                    val isOnline = bluetoothService.isDeviceOnline(devId)
                    result.success(isOnline)
                }

                else -> result.notImplemented()
            } }

            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, "tuya_playback")
                .setMethodCallHandler { call, result ->
                    val devId = call.argument<String>("devId") ?: call.argument<String>("deviceId") ?:  ""
                    // ✅ FIX: Try devId first, fallback to lastPlaybackView
                    val view = TuyaCameraPlatformViewRegistry.getPlaybackView(devId)
                        ?: TuyaCameraPlatformViewRegistry.lastPlaybackView
                    when (call.method) {
                        "queryRecordDays" -> {
                            val year = call.argument<Int>("year") ?: 2025
                            val month = call.argument<Int>("month") ?: 7
                            view?.queryRecordDays(year, month, result)
                        }

                        "queryRecordTimeSliceByDay" -> {
                            val year = call.argument<Int>("year") ?: 2025
                            val month = call.argument<Int>("month") ?: 7
                            val day = call.argument<Int>("day") ?: 1

                            // 🔥 DEBUG: Log to verify this is called
                            Log.d("TuyaPlayback", "🔍 MainActivity.queryRecordTimeSliceByDay called for $year-$month-$day")

                            if (view == null) {
                                Log.e("TuyaPlayback", "❌ lastPlaybackView is NULL! Cannot query segments")
                                result.error("NO_VIEW", "PlaybackCameraPlatformView not found", null)
                            } else {
                                Log.d("TuyaPlayback", "✅ Calling view.queryRecordTimeSliceByDay()")
                                view.queryRecordTimeSliceByDay(year, month, day, result)
                            }
                        }

                        "startPlayback" -> {
                            val start = call.argument<Int>("start")
                            val end = call.argument<Int>("end")
                            val play = call.argument<Int>("play")

                            if (start == null || end == null || play == null) {
                                result.error("INVALID_TIME", "Missing start, end, or play timestamp", null)
                                return@setMethodCallHandler
                            }

                            Log.d("TuyaPlayback", "🎬 startPlayback $start → $end (play from $play)")

                            view?.startPlayback(start, end, play, result)
                        }
                        "downloadVideo" -> {
                            val startTime = call.argument<Int>("startTime") ?: 0
                            val duration = call.argument<Int>("duration") ?: 0
                            view?.downloadPlaybackVideo(startTime, duration, result)
                        }
                        "seekTo" -> {
                            val timestamp = call.argument<Int>("timestamp") ?: 0
                            view?.seekToTimestamp(timestamp, result)
                        }
                        "resumePlayback" -> {



                            view?.resumePlayback(result)
                        }

                        "pausePlayback" -> {
                            view?.pausePlayback(result)
                        }

                        "stopPlayback" -> {
                            view?.stopPlayback(result)
                        }
                        "forceDisconnect" -> {
                            view?.forceDisconnect(result)
                        }
                        "toggleMute" -> {
                            val mute = call.argument<Int>("mute") ?: return@setMethodCallHandler result.error("MISSING", "Missing mute", null)
                            view?.setMute(mute, result)
                        }
                        "setMute" -> {
                            val mute = call.argument<Int>("mute") ?: return@setMethodCallHandler result.error("MISSING", "Missing mute", null)
                            view?.setMute(mute, result)
                        }
                        "playback_speed_changed" -> {}
                        "getSupportedPlaybackSpeeds" -> {
                            view?.getSupportedPlaybackSpeeds(result)
                        }
                        "setPlaybackSpeed" -> {
                            val speed = call.argument<Int>("speed") ?: 1
                            view?.setPlayBackSpeed(speed,result)
                        }
                        // ============= NEW AUDIO/VIDEO FEATURES =============

                        "checkTalkSupport" -> {
                            view?.checkTalkSupport(result)
                        }
                        "startTwoWayTalk" -> {
                            view?.startTwoWayTalk(result)
                        }
                        "stopTwoWayTalk" -> {
                            view?.stopTwoWayTalk(result)
                        }
                        "setAudioEffect" -> {
                            val effectType = call.argument<Int>("effectType") ?: 0
                            view?.setAudioEffect(effectType, result)
                        }
                        "getVideoClarity" -> {
                            view?.getVideoClarity(result)
                        }
                        "setVideoClarity" -> {
                            val clarity = call.argument<Int>("clarity") ?: 2
                            view?.setVideoClarity(clarity, result)
                        }
                        "getVideoBitRate" -> {
                            view?.getVideoBitRate(result)
                        }
                        "setEnableIVA" -> {
                            val enable = call.argument<Boolean>("enable") ?: false
                            view?.setEnableIVA(enable, result)
                        }
                        "setSmartRectFeatures" -> {
                            val featuresJson = call.argument<String>("featuresJson") ?: "{}"
                            view?.setSmartRectFeatures(featuresJson, result)
                        }
                        "setDeviceFeatures" -> {
                            val renderFeaturesJson = call.argument<String>("renderFeaturesJson") ?: "{}"
                            view?.setDeviceFeatures(renderFeaturesJson, result)
                        }
                        "applyVideoScaling" -> {
                            val containerWidth = call.argument<Int>("containerWidth") ?: 0
                            val containerHeight = call.argument<Int>("containerHeight") ?: 0
                            val videoWidth = call.argument<Int>("videoWidth") ?: 1920
                            val videoHeight = call.argument<Int>("videoHeight") ?: 1080
                            val rotation = call.argument<Int>("rotation") ?: 0
                            val mirror = call.argument<Int>("mirror") ?: 0
                            view?.applyVideoScaling(containerWidth, containerHeight, videoWidth, videoHeight, rotation, mirror, result)
                        }
                        "checkAOVSupport" -> {
                            view?.checkAOVSupport(result)
                        }
                        else -> {
                            result.notImplemented()
                        }
                    }
                }

            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, "device_share_link_channel")
                .setMethodCallHandler { call, result ->
                    val dataSource = AuthRemoteDataSourceImpl(
                        this,
                        flutterEngine!!.dartExecutor.binaryMessenger,
                        pairingEventSink,
                        pairingResultSink
                    )
                    when (call.method) {
                        "createShareInfo" -> {
                            val resId = call.argument<String>("resId") ?: ""
                            val resType = if ((call.argument<String>("resType") ?: "device") == "device") 1 else 2
                            val spaceId = call.argument<Int>("spaceId")?.toLong() ?: 0L
                            val shareType = when (call.argument<String>("shareType")) {
                                "account" -> 0
                                "QQ" -> 1
                                "wechat" -> 2
                                "message" -> 3
                                "email" -> 4
                                "copy" -> 5
                                "more" -> 6
                                "contact" -> 7
                                else -> 5
                            }
                            val shareCount = call.argument<Int>("shareCount") ?: 1
                            dataSource.createShareInfo(resId, resType, spaceId, shareType, shareCount, result)
                        }

                        "checkLink" -> {
                            val code = call.argument<String>("code") ?: ""
                            dataSource.parseShortLinkAvailability(code, result)
                        }
                        "parseLink" -> {
                            val code = call.argument<String>("code") ?: ""
                            dataSource.parseSharedDeviceLinkResult(code, result)
                        }
                        "acceptShare" -> {
                            val code = call.argument<String>("code") ?: ""
                            dataSource.acceptShare(code, result)
                        }
                        "getShareReceivedUserList" -> {
                            dataSource.getShareReceivedUserList(result)
                        }

                        "getSharerInfoDetail" -> {
                            val memberId = call.argument<Int>("memberId") ?: 0
                            dataSource.getSharerInfoDetail(memberId.toLong(),result)
                        }
                        "getReceivers" -> {
                            val resId = call.argument<String>("resId") ?: ""
                            val resType = call.argument<Int>("resType") ?: 1
                            dataSource.getReceivers(resId,resType,1,20,result)
                        }
                        "isSupportDeviceShare" -> {
                            val resId = call.argument<String>("resId") ?: ""
                            val resType = call.argument<Int>("resType") ?: 1
                            dataSource.isSupportDeviceShare(resId,resType,result)
                        }
                        "removeReceiver" -> {
                            val resId = call.argument<String>("resId") ?: ""
                            val memberId = call.argument<Int>("memberId") ?: 0
                            val resType = call.argument<Int>("resType") ?: 0
                            dataSource.removeReceiver(memberId.toLong(),resId,resType,result)
                        }
                        "deleteSharedContact" -> {
                            val uid = call.argument<String>("uid") ?: ""
                            dataSource.deleteSharedContact(uid,result)
                        }

                        "querySharedCount" -> {
                            val resId = call.argument<String>("resId") ?: ""
                            val sharedType = call.argument<Int>("sharedType") ?: 0
                            Log.d("TuyaShare", "resId = $resId - sharedType = $sharedType")
                            dataSource.querySharedCount(resId,sharedType,result)
                        }
                        "renameReceivedShareNickName" -> {
                            val memberId = call.argument<Int>("memberId") ?: 0
                            val name = call.argument<String>("name") ?: "aaa"
                            dataSource.renameReceivedShareNickName(memberId.toLong(),name,result)
                        }
                        "getSharerName" -> {
                            val resId = call.argument<String>("resId") ?: ""
                            val resType = call.argument<Int>("resType") ?: 1
                            dataSource.getSharerName(resId,resType,result)
                        }
                        else -> result.notImplemented()
                    }
                }
            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, "tuya_alert_message")
                .setMethodCallHandler { call, result ->
                    val devId = call.argument<String>("devId") ?: call.argument<String>("deviceId") ?:  ""
                    val view = (TuyaCameraPlatformViewRegistry.getView(devId) as? LiveCameraPlatformView)
                    val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                    when (call.method) {
                        "queryAlertDays" -> {
                            Log.d("queryAlertDay", "$devId")
                            val year = call.argument<Int>("year")!!
                            val month = call.argument<Int>("month")!!
                            lifecycleScope.launch {
                                try {
                                    dataSource.queryAlertDays(devId, year,month,result) // bạn đã có hàm này ở data source
                                } catch (e: Exception) {
                                    result.error("GET_ALL_MESSAGES_FAILED", e.message, null)
                                }
                            }
                        }
                        "getAlertListForDay" -> {
                            val devId = call.argument<String>("devId") ?: ""
                            val start = call.argument<Int>("startTime")!!
                            val msgCodes = listOf("ipc_motion", "ipc_human", "ipc_bang", "ipc_dev_link","ipc_passby","ipc_linger","ipc_leave_msg","ipc_connected","ipc_unconnected","ipc_refuse","ipc_cat","ipc_car","ipc_baby_cry","ipc_antibreak")
                            lifecycleScope.launch {
                                try {
                                    dataSource.getAlertListForDay(devId, start,msgCodes,result) // bạn đã có hàm này ở data source
                                } catch (e: Exception) {
                                    result.error("GET_ALL_MESSAGES_FAILED", e.message, null)
                                }
                            }
                        }
                        "getAllMessages" -> {
                            val offset = (call.argument<Int>("offset") ?: 0)
                            val limit  = (call.argument<Int>("limit") ?: 30)
                            lifecycleScope.launch {
                                try {
                                    dataSource.getAllMessage(offset, limit,result) // bạn đã có hàm này ở data source

                                } catch (e: Exception) {
                                    result.error("GET_ALL_MESSAGES_FAILED", e.message, null)
                                }
                            }
                        }

                        "getMessagesByMsgSrcId" -> {
                            val offset = (call.argument<Int>("offset") ?: 0)
                            val limit  = (call.argument<Int>("limit") ?: 100)
                            val msgSrcId = call.argument<String>("msgSrcId") ?: ""
                            lifecycleScope.launch {
                                try {
                                    dataSource.getMessagesByMsgSrcId(offset, limit, msgSrcId, result)
                                } catch (e: Exception) {
                                    result.error("GET_MESSAGES_BY_SRC_ID_FAILED", e.message, null)
                                }
                            }
                        }

                        "markMessageAsRead" -> {
                            val msgType = call.argument<Int>("msgType") ?: 0
                            val msgSrcId = call.argument<String>("msgSrcId") ?: ""
                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )

                            lifecycleScope.launch {
                                dataSource.markAllMessages(msgType, msgSrcId, result)
                            }
                        }

                        "deleteMessageByIds" -> {
                            val msgType = call.argument<Int>("msgType") ?: 0
                            val ids = call.argument<List<String>>("ids")
                            val srcIds = call.argument<List<String>>("srcIds")
                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )

                            lifecycleScope.launch {
                                dataSource.deleMessageByIds(msgType, ids, srcIds, result)
                            }
                        }

                        "bulkDeleteMessages" -> {
                            val ids = call.argument<List<String>>("ids") ?: emptyList()
                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )

                            lifecycleScope.launch {
                                dataSource.bulkDeleteMessages(ids, result)
                            }
                        }


                        "downloadEncryptedImage" -> {
                            val url = call.argument<String>("url") ?: ""

                            lifecycleScope.launch {
                                try {
                                    dataSource.downloadEncryptedImage(url,result) // bạn đã có hàm này ở data source

                                } catch (e: Exception) {
                                    result.error("DOWLOAD_ENCRYPTED_IMAGE", e.message, null)
                                }
                            }
                        }
                        "downloadAndDecryptToBytes" -> {
                            val url = call.argument<String>("url") ?: ""
                            val key = call.argument<String>("key") ?: ""



                            val dataSource = AuthRemoteDataSourceImpl(
                                this,
                                flutterEngine!!.dartExecutor.binaryMessenger,
                                pairingEventSink,
                                pairingResultSink
                            )

                            dataSource.downloadAndDecryptToBytes(url, key, result)
                        }

                        "getMessagesByDeviceId" -> {
                            val offset = call.argument<Int>("offset") ?: 0
                            val limit  = call.argument<Int>("limit") ?: 30
                            view?.getMessagesByDeviceId(offset,limit,result)
                            Log.d("TuyaMsg", "📨 getMessagesByDeviceId(offset=$offset, limit=$limit)")

                        }

                        "getAlertClassifications" -> view?.getAlertClassifications(result)



                        else -> result.notImplemented()
                    }
                }

            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, "tuya_audio_talk_control")
                .setMethodCallHandler { call, result ->
                    val devId = call.argument<String>("devId") ?: call.argument<String>("deviceId") ?:  ""

                    // ✅ FIX: Check multi-camera first, then fall back to single camera view
                    val multiCameraInstance = if (devId.isNotEmpty()) TuyaMultiCameraManager.getCamera(devId) else null
                    val tuyaView = TuyaCameraPlatformViewRegistry.lastLiveView

                    Log.d("TuyaAudioTalkControl", "📡 devId=$devId, multiCamera=${multiCameraInstance != null}, liveView=${tuyaView != null}")

                    when (call.method) {
                        "startAudioTalk" -> {
                            if (multiCameraInstance != null) {
                                multiCameraInstance.startAudioTalk(result)
                            } else if (tuyaView != null) {
                                tuyaView.startTalk(result)
                            } else {
                                result.error("NOT_FOUND", "No active camera view", null)
                            }
                        }
                        "stopAudioTalk" -> {
                            if (multiCameraInstance != null) {
                                multiCameraInstance.stopAudioTalk(result)
                            } else if (tuyaView != null) {
                                tuyaView.stopTalk(result)
                            } else {
                                result.error("NOT_FOUND", "No active camera view", null)
                            }
                        }
                        "toggleMute" -> {
                            val mute = call.argument<Int>("mute") ?: 1
                            if (multiCameraInstance != null) {
                                multiCameraInstance.setMute(mute, result)
                            } else {
                                tuyaView?.setMute(mute, result)
                            }
                        }
                        "takeScreenshot" -> {
                            val isFavorite = call.argument<Boolean>("isFavorite") ?: false
                            if (multiCameraInstance != null) {
                                multiCameraInstance.takeScreenshot(result, isFavorite)
                            } else if (tuyaView != null) {
                                tuyaView.takeScreenshot(result, isFavorite)
                            } else {
                                result.error("NOT_FOUND", "No active camera view", null)
                            }
                        }
                        "startRecording" -> {
                            if (multiCameraInstance != null) {
                                multiCameraInstance.startRecording(result)
                            } else if (tuyaView != null) {
                                tuyaView.startRecording(result)
                            } else {
                                result.error("NOT_FOUND", "No active camera view", null)
                            }
                        }
                        "stopRecording" -> {
                            if (multiCameraInstance != null) {
                                multiCameraInstance.stopRecording(result)
                            } else if (tuyaView != null) {
                                tuyaView.stopRecording(result)
                            } else {
                                result.error("NOT_FOUND", "No active camera view", null)
                            }
                        }
                        "setDpValue" -> {
                            val enabled = call.argument<Boolean>("enabled") ?: false
                            val dpCode = call.argument<String>("dpCode") ?: "105"

                            val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                            lifecycleScope.launch {
                                try {
                                    dataSource.setDpValue(dpCode, enabled, result,devId)

                                } catch (e: Exception) {
                                    result.error("NULL_VALUE", e.message, null)
                                }
                            }
                        }
                        "setDpJsonValue" -> {
                            val dps = call.argument<Map<String, Any>>("dps") ?: return@setMethodCallHandler result.error("NO_DPS", "Missing DPS map", null)
                            tuyaView?.setDpJsonValue(dps,result)
                        }
                        "getDpJsonValue" -> {
                            val dpCode = call.argument<String>("dpCode") ?: return@setMethodCallHandler result.error("NO_DP", "Missing dpCode", null)
                            val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                            lifecycleScope.launch {
                                try {
                                  val value =  dataSource.getDpJsonValue(dpCode,devId)
                                    result.success(value) // 👈 phải trả về cho Flutter ở đây
                                } catch (e: Exception) {
                                    result.error("NULL_VALUE", e.message, null)
                                }
                            }
                        }
                        "takeLiveSnapshot" -> {
                            if (tuyaView != null) {
                                tuyaView.takeSnapshotForMotionArea(result)
                            } else {
                                // Không có live view đang mở → báo để Flutter fallback thumbnail
                                result.error("NO_VIEW", "No active PlatformView for ", null)
                            }
                        }
                        "setVideoQuality" -> {
                            val quality = call.argument<Int>("quality") ?: return@setMethodCallHandler result.error("MISSING_QUALITY", "quality missing", null)

                                tuyaView?.setVideoQuality(devId, quality, result)

                        }


                        "getVideoClarity" -> {
                            tuyaView?.getVideoQuality(result)
                        }

                        "getSupportedQualities" -> {
                            tuyaView?.getSupportedQualities(result)
                        }

                        "getMotionSensitivity" -> {

                            tuyaView?.getMotionSensitivity(devId,result)
                        }
                        "setMotionSensitivity" -> {
                            val level = call.argument<Int>("level") ?: 1


                            tuyaView?.setMotionSensitivity(devId,level, result)
                        }
                // ===========Advance
                        "checkTalkSupport" -> {
                            tuyaView?.checkTalkSupport(result)
                        }
                        "startTwoWayTalk" -> {
                            tuyaView?.startTwoWayTalk(result)
                        }
                        "stopTwoWayTalk" -> {
                            tuyaView?.stopTwoWayTalk(result)
                        }
                        "setAudioEffect" -> {
                            val effectType = call.argument<Int>("effectType") ?: 0
                            tuyaView?.setAudioEffect(effectType, result)
                        }
                        "getVideoBitRate" -> {
                            tuyaView?.getVideoBitRate(result)
                        }
                        "setEnableIVA" -> {
                            val enable = call.argument<Boolean>("enable") ?: false
                            tuyaView?.setEnableIVA(enable, result)
                        }
                        "setSmartRectFeatures" -> {
                            val featuresJson = call.argument<String>("featuresJson") ?: "{}"
                            tuyaView?.setSmartRectFeatures(featuresJson, result)
                        }
                        "setDeviceFeatures" -> {
                            val renderFeaturesJson = call.argument<String>("renderFeaturesJson") ?: "{}"
                            tuyaView?.setDeviceFeatures(renderFeaturesJson, result)
                        }
                        "applyVideoScaling" -> {
                            val containerWidth = call.argument<Int>("containerWidth") ?: 0
                            val containerHeight = call.argument<Int>("containerHeight") ?: 0
                            val videoWidth = call.argument<Int>("videoWidth") ?: 1920
                            val videoHeight = call.argument<Int>("videoHeight") ?: 1080
                            val rotation = call.argument<Int>("rotation") ?: 0
                            val mirror = call.argument<Int>("mirror") ?: 0
                            tuyaView?.applyVideoScaling(containerWidth, containerHeight, videoWidth, videoHeight, rotation, mirror, result)
                        }
                        "checkAOVSupport" -> {
                            tuyaView?.checkAOVSupport(result)
                        }

                        else -> result.notImplemented()
                    }
                }

            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, "tuya_push_message")
                .setMethodCallHandler { call, result ->
                    val dataSource = AuthRemoteDataSourceImpl(this,flutterEngine!!.dartExecutor.binaryMessenger, pairingEventSink,pairingResultSink)
                    when (call.method) {
                        "getPushStatus" -> {
                            dataSource.getPushStatus(result)
                        }
//                        ! bật toàn bộ quyền
                        "setPushStatus" -> { //
                            val enable = call.argument<Boolean>("enable") ?: false
                            dataSource.setPushStatus(enable,result)
                        }
                        "getDevicePushStatus" -> {
                            dataSource.getDevicePushStatus(result)
                        }
                        "setDevicePushStatus" -> { //
                            val enable = call.argument<Boolean>("enable") ?: false
                            dataSource.setDevicePushStatus(enable,result)
                        }
                        "getFamilyPushStatus" -> {
                            dataSource.getFamilyPushStatus(result)
                        }
                        "setFamilyPushStatus" -> { //
                            val enable = call.argument<Boolean>("enable") ?: false
                            dataSource.setFamilyPushStatus(enable,result)
                        }
                        "setDeviceStatusSystem" -> {
                            val enable = call.argument<Boolean>("enable") ?: false
                            dataSource.setDevicePushStatusSystem(enable,result)
                        }
                        "getDevicePushStatusSystem" -> {
                            dataSource.getDevicePushStatusSystem(result)
                        }

                        "getDevicePushMarketing" -> {
                            dataSource.getDevicePushMarketing(result)
                        }
                        "setDevicePushNotify" -> {
                            val enable = call.argument<Boolean>("enable") ?: false
                            dataSource.setDevicePushNotify(enable,result)
                        }
                        "setDevicePushSms" -> {
                            val enable = call.argument<Boolean>("enable") ?: false
                            dataSource.setDevicePushSms(enable,result)
                        }
                        "setDevicePushMarketing" -> {
                            val enable = call.argument<Boolean>("enable") ?: false
                            dataSource.setDevicePushMarketing(enable,result)
                        }
                        else -> result.notImplemented()
                    }
                }

            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, "tuya_ptz_preset")
                .setMethodCallHandler { call, result ->

                    val devId = call.argument<String>("devId") ?: call.argument<String>("deviceId") ?:  ""
                    val view = (TuyaCameraPlatformViewRegistry.getView(devId) as? LiveCameraPlatformView)
                        ?: TuyaCameraPlatformViewRegistry.lastLiveView

                    if (view == null) {
                        result.error("NOT_FOUND", "No active camera view", null)
                        return@setMethodCallHandler
                    }
                    // init PTZ (ông đang có sẵn initPtz bên ptz_control)
                    view.initPtz()
                    val ptz = view.ptzManager
                    if (ptz == null) {
                        result.error("PTZ_NULL", "PTZ not initialized", null)
                        return@setMethodCallHandler
                    }

                    fun listNow(onDone: ((List<CollectionPointBean>) -> Unit)? = null) {
                        ptz.requestCollectionPointList(object : IThingResultCallback<List<CollectionPointBean>> {
                            override fun onSuccess(list: List<CollectionPointBean>) {
                                // 🔎 log toàn bộ list
                                Log.d("PTZ", "✅ requestCollectionPointList size=${list.size}")
                                list.forEachIndexed { i, bean ->
                                    Log.d(
                                        "PTZ",
                                        "[$i] id=${bean.id}, mpId=${bean.mpId}, name=${bean.name}, " +
                                                "pos=${bean.pos}, devId=${bean.devId}, pic=${bean.pic}, encryption=${bean.encryption}"
                                    )
                                }

                                if (onDone != null) {
                                    onDone(list)
                                } else {
                                    val mapped = list.map {
                                        mapOf(
                                            "id" to it.id,
                                            "devId" to it.devId,
                                            "pos" to it.pos,
                                            "name" to it.name,
                                            "pic" to it.pic,
                                            "mpId" to it.mpId,
                                            "encryption" to it.encryption
                                        )
                                    }
                                    result.success(mapped)
                                }
                            }
                            override fun onError(code: String, error: String) {
                                Log.e("PTZ", "❌ requestCollectionPointList error: code=$code, msg=$error")
                                if (onDone != null) return result.error(code, error, null)
                                result.error(code, error, null)
                            }
                        })
                    }
                    when (call.method) {
                        // 📜 Lấy danh sách site favorites
                        "listFavorites" -> {
                            listNow(null)
                        }
                        "stopCruiseThen" -> {
                            Log.d("SetCruiseMode","Vô òi nè")
                            ptz.setCruiseMode("1", object : IResultCallback {
                                override fun onSuccess() {
                                    val mode = ptz.getCurrentValue("cruise_mode", String::class.java)
                                    Log.d("SetCruiseMode", "📦 cruise_mode hiện tại: $mode")
                                    result.success(null) // trả về Flutter
                                }
                                override fun onError(code: String, error: String) {
                                    // vẫn coi như success để Flutter không treo
                                    result.success(null)
                                }
                            })
                        }
                        // ➕ Thêm 1 favorite (name)
                        "addFavorite" -> {
                            val devIdArg = call.argument<String>("devId")
                            val name = (call.argument<String>("name") ?: "Preset").ifBlank { "Preset" }
                            Log.d("PTZ", "📌 addFavorite called devId=$devIdArg name=$name")

                            // guard: tránh double-callback
                            var responded = false
                            fun ok(v: Any?) { if (!responded) { responded = true; result.success(v) } }
                            fun err(code: String, msg: String) { if (!responded) { responded = true; result.error(code, msg, null) } }

                            fun listNow(onDone: ((List<CollectionPointBean>) -> Unit)? = null) {
                                ptz.requestCollectionPointList(object : IThingResultCallback<List<CollectionPointBean>> {
                                    override fun onSuccess(list: List<CollectionPointBean>) {
                                        Log.d("PTZ", "📥 list after add size=${list.size}")
                                        onDone?.invoke(list)
                                    }
                                    override fun onError(code: String, error: String) {
                                        Log.e("PTZ", "❌ list error code=$code msg=$error")
                                        onDone?.invoke(emptyList())
                                    }
                                })
                            }


                            fun addOnce() {
                                val t0 = System.currentTimeMillis()
                                ptz.addCollectionPoint(name, object : IResultCallback {
                                    override fun onSuccess() {
                                        val dt = System.currentTimeMillis() - t0
                                        Log.d("PTZ", "✅ addFavorite success name=$name (${dt}ms)")
                                        // Trả về list mới để Flutter refresh ngay
                                        listNow { list ->
                                            val mapped = list.map {
                                                mapOf(
                                                    "id" to it.id,
                                                    "devId" to it.devId,
                                                    "pos" to it.pos,
                                                    "name" to it.name,
                                                    "pic" to it.pic,
                                                    "mpId" to it.mpId,
                                                    "encryption" to it.encryption
                                                )
                                            }
                                            ok(mapped) // 👈 success trả list
                                        }
                                    }
                                    override fun onError(code: String, error: String) {
                                        Log.e("PTZ", "❌ addFavorite error code=$code msg=$error")
                                        when {
                                            code == "-1431" || code == "-2001" -> {
                                                Log.w("PTZ", "⚠️ đang cruise → stop cruise & retry")
                                                ptz.setCruiseMode("1", object : IResultCallback {
                                                    override fun onSuccess() {
                                                        Log.d("PTZ", "✅ Đã stop cruise, retry add sau 500ms")
                                                        Handler(Looper.getMainLooper()).postDelayed({ addOnce() }, 500)
                                                    }
                                                    override fun onError(stopCode: String, stopError: String) {
                                                        Log.e("PTZ", "❌ Stop cruise failed: $stopCode $stopError")
                                                        err(code, "$error (stop cruise failed: $stopError)")
                                                    }
                                                })
                                            }
                                            // P2P chưa connect / live chưa lên
                                            error.contains("connect does not exist", true) || code.equals("NOT_EXISTS", true) -> {
                                                Log.w("PTZ", "🔌 P2P chưa sẵn → delay 1s rồi retry 1 lần")
                                                Handler(Looper.getMainLooper()).postDelayed({ addOnce() }, 1000)
                                            }
                                            else -> err(code, error)
                                        }
                                    }
                                })
                            }
                            addOnce()
                        }

                        // ✏️ Đổi tên favorite (truyền id hoặc mpId; fallback theo name nếu muốn)
                        "renameFavorite" -> {
                            val id = call.argument<String>("id")
                            val mpId = call.argument<String>("mpId")
                            val newName = call.argument<String>("name") ?: return@setMethodCallHandler result.error("ARGS", "Missing name", null)

                            listNow { list ->
                                val bean = list.firstOrNull { it.id == id || it.mpId == mpId }
                                if (bean == null) {
                                    result.error("NOT_FOUND", "favorite not found", null)
                                    return@listNow
                                }
                                ptz.modifyCollectionPoint(bean, newName, object : IResultCallback {
                                    override fun onSuccess() = result.success(true)
                                    override fun onError(code: String, error: String) = result.error(code, error, null)
                                })
                            }
                        }

                        // 🗑️ Xoá nhiều favorites (ids: List<String> hoặc mpIds: List<String>)
                        "deleteFavorites" -> {
                            val ids = call.argument<List<String>>("ids") ?: emptyList()
                            val mpIds = call.argument<List<String>>("mpIds") ?: emptyList()

                            if (ids.isEmpty() && mpIds.isEmpty()) {
                                result.error("ARGS", "Provide ids or mpIds", null); return@setMethodCallHandler
                            }

                            listNow { list ->
                                val toDelete = list.filter { ids.contains(it.id) || mpIds.contains(it.mpId) }
                                if (toDelete.isEmpty()) {
                                    result.error("NOT_FOUND", "no favorites matched", null)
                                    return@listNow
                                }
                                ptz.deleteCollectionPoints(toDelete, object : IResultCallback {
                                    override fun onSuccess() = result.success(true)
                                    override fun onError(code: String, error: String) = result.error(code, error, null)
                                })
                            }
                        }

                        // 👀 Di chuyển camera tới 1 favorite (view)
                        "viewFavorite" -> {
                            val id = call.argument<String>("id")
                            val mpId = call.argument<String>("mpId")

                            listNow { list ->
                                val bean = list.firstOrNull { it.id == id || it.mpId == mpId }
                                if (bean == null) {
                                    result.error("NOT_FOUND", "favorite not found", null)
                                    return@listNow
                                }
                                ptz.viewCollectionPoint(bean, object : IResultCallback {
                                    override fun onSuccess() = result.success(true)
                                    override fun onError(code: String, error: String) = result.error(code, error, null)
                                })
                            }
                        }

                        else -> result.notImplemented()
                    }
                }

            MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, "tuya_ptz_control")
                .setMethodCallHandler { call, result ->
                    // Lấy devId từ arguments để chọn đúng camera (accept both devId and deviceId)
                    val devId = call.argument<String>("devId") ?: call.argument<String>("deviceId")
                    if (devId == null) {
                        result.error("MISSING_PARAM", "devId is required", null)
                        return@setMethodCallHandler
                    }

                    // 🎥 PRIORITY: Check multi-camera first, then fall back to live view
                    val multiCameraInstance = TuyaMultiCameraManager.getCamera(devId)
                    val multiPtzManager = multiCameraInstance?.ptzManager

                    // Lấy view theo devId, fallback về lastLiveView nếu không tìm thấy
                    val baseView = TuyaCameraPlatformViewRegistry.getView(devId)
                    val liveView = (baseView as? LiveCameraPlatformView)
                        ?: TuyaCameraPlatformViewRegistry.lastLiveView

                    // Use multi-camera PTZ if available, otherwise use live view PTZ
                    val ptzManager = if (multiPtzManager != null) {
                        Log.d("PTZControl", "🎥 Using multi-camera PTZ for devId: $devId")
                        multiCameraInstance.initPtz()
                        multiCameraInstance.ptzManager
                    } else if (liveView != null) {
                        Log.d("PTZControl", "🎯 Using live view PTZ for devId: $devId")
                        liveView.initPtz()
                        liveView.ptzManager
                    } else {
                        null
                    }

                    if (ptzManager == null) {
                        result.error("NOT_FOUND", "No active camera view for devId: $devId", null)
                        return@setMethodCallHandler
                    }

                    when (call.method) {
                        "ptzControl" -> {
                            val dpCode = call.argument<String>("dpCode") ?: return@setMethodCallHandler
                            val value = call.argument<Any>("value") ?: return@setMethodCallHandler
                            Log.d("PTZControl", " dpCode = $dpCode, value = $value")
                            ptzManager.publishDps(dpCode, value.toString(), object : IResultCallback {
                                override fun onSuccess() = result.success("success")
                                override fun onError(code: String, error: String) =
                                    result.error("PTZ_ERROR", error, null)
                            })
                        }

                        // ✅ Dừng PTZ
                        "ptzStop" -> {
                            ptzManager.publishDps("ptz_stop", true, object : IResultCallback {
                                override fun onSuccess() = result.success("success")
                                override fun onError(code: String, error: String) = result.error("PTZ_STOP_ERROR", error, null)
                            })
                        }
                        // Phóng to/thu nhỏ
                        "zoomControl" -> {
                            val supported = ptzManager.querySupportByDPCode("zoom_control")
                            Log.d("ZoomSupport", "zoom_control supported? $supported")
                            val direction = call.argument<String>("direction") ?: "stop"
                            val dpCode = "zoom_control"
                            val value = when (direction) {
                                "in" -> "0"
                                "out" -> "1"
                                else -> null
                            }

                            Log.d("ZoomControl", "📤 Received zoomControl - devId: $devId, direction: $direction, value: $value")

                            if (value != null) {
                                ptzManager.publishDps(dpCode, value, object : IResultCallback {
                                    override fun onSuccess() {
                                        Log.d("ZoomControl", "✅ Zoom $direction success for $devId")
                                        result.success("zoom_$direction success")
                                    }

                                    override fun onError(code: String, error: String) {
                                        Log.e("ZoomControl", "❌ Zoom $direction failed - code: $code, error: $error")
                                        result.error("ZOOM_FAILED", error, null)
                                    }
                                })
                            } else {
                                Log.d("ZoomControl", "🛑 Sending zoom_stop for $devId")
                                ptzManager.publishDps("zoom_stop", true, object : IResultCallback {
                                    override fun onSuccess() {
                                        Log.d("ZoomControl", "✅ Zoom stopped for $devId")
                                        result.success("zoom_stopped")
                                    }

                                    override fun onError(code: String, error: String) {
                                        Log.e("ZoomControl", "❌ Zoom stop failed - code: $code, error: $error")
                                        result.error("ZOOM_STOP_FAILED", error, null)
                                    }
                                })
                            }
                        }

                        // ✅ PTZ Site Favorites (Collection Points) handlers
                        "initializePtz" -> {
                            // PTZ is already initialized above when getting ptzManager
                            Log.d("PTZControl", "✅ PTZ initialized for devId: $devId")
                            result.success(mapOf("success" to true))
                        }

                        "isSupportCollectionPoint" -> {
                            val supported = ptzManager.querySupportByDPCode("memory_point_set")
                            Log.d("PTZControl", "📍 Collection point support for $devId: $supported")
                            result.success(supported)
                        }

                        "getCollectionPointList" -> {
                            Log.d("PTZControl", "📍 Getting collection point list for $devId")
                            ptzManager.requestCollectionPointList(object : IThingResultCallback<List<CollectionPointBean>> {
                                override fun onSuccess(list: List<CollectionPointBean>?) {
                                    val data = list?.map { point ->
                                        // 🔥 FIX: encryption from Tuya is a Map object or JSON string, extract key
                                        val encryptionKey = try {
                                            val encryptionObj = point.encryption
                                            Log.d("PTZControl", "📍 Raw encryption for ${point.name}: $encryptionObj (type: ${encryptionObj?.javaClass?.simpleName})")
                                            when (encryptionObj) {
                                                is Map<*, *> -> {
                                                    // Map object: {"key": "21720776c2f944a3"}
                                                    encryptionObj["key"]?.toString() ?: ""
                                                }
                                                is String -> {
                                                    if (encryptionObj.contains("\"key\"")) {
                                                        // JSON string: {"key":"21720776c2f944a3"}
                                                        val json = org.json.JSONObject(encryptionObj)
                                                        json.optString("key", "")
                                                    } else {
                                                        encryptionObj
                                                    }
                                                }
                                                else -> encryptionObj?.toString() ?: ""
                                            }
                                        } catch (e: Exception) {
                                            Log.e("PTZControl", "❌ Error parsing encryption: ${e.message}")
                                            ""
                                        }

                                        mapOf(
                                            "id" to (point.id ?: ""),
                                            "devId" to (point.devId ?: devId),
                                            "mpId" to (point.mpId ?: ""),
                                            "name" to (point.name ?: ""),
                                            "pic" to (point.pic ?: ""),
                                            "pos" to (point.pos ?: ""),
                                            "encryption" to encryptionKey
                                        )
                                    } ?: emptyList()
                                    Log.d("PTZControl", "✅ Got ${data.size} collection points:")
                                    data.forEachIndexed { index, point ->
                                        Log.d("PTZControl", "  📍 [$index] id=${point["id"]}, mpId=${point["mpId"]}, name=${point["name"]}")
                                        Log.d("PTZControl", "       pic=${point["pic"]?.toString()?.take(80)}...")
                                        Log.d("PTZControl", "       encryption=${point["encryption"]}")
                                    }
                                    result.success(mapOf("success" to true, "data" to data))
                                }
                                override fun onError(errorCode: String?, errorMessage: String?) {
                                    Log.e("PTZControl", "❌ Get collection points failed: $errorMessage")
                                    result.success(mapOf("success" to false, "message" to errorMessage))
                                }
                            })
                        }

                        "addCollectionPoint" -> {
                            val name = call.argument<String>("name") ?: "Preset"
                            Log.d("PTZControl", "📍 Adding collection point: $name")
                            ptzManager.addCollectionPoint(name, object : IResultCallback {
                                override fun onSuccess() {
                                    Log.d("PTZControl", "✅ Collection point added: $name")
                                    result.success(mapOf("success" to true))
                                }
                                override fun onError(code: String, error: String) {
                                    Log.e("PTZControl", "❌ Add collection point failed: $error")
                                    result.error("ADD_POINT_ERROR", error, code)
                                }
                            })
                        }

                        "viewCollectionPoint" -> {
                            val model = call.argument<Map<String, Any>>("model")
                            if (model == null) {
                                result.error("MISSING_PARAM", "model is required", null)
                                return@setMethodCallHandler
                            }
                            Log.d("PTZControl", "📍 Viewing collection point: ${model["name"]}")
                            val pointBean = CollectionPointBean().apply {
                                id = model["pointId"] as? String ?: model["id"] as? String ?: ""
                                mpId = model["mpId"] as? String ?: ""
                                name = model["name"] as? String ?: ""
                                pic = model["pic"] as? String ?: ""
                                pos = model["pos"] as? String ?: ""
                                encryption = model["encryption"] as? String ?: ""
                                this.devId = devId
                            }
                            ptzManager.viewCollectionPoint(pointBean, object : IResultCallback {
                                override fun onSuccess() {
                                    Log.d("PTZControl", "✅ Moved to collection point")
                                    result.success(mapOf("success" to true))
                                }
                                override fun onError(code: String, error: String) {
                                    Log.e("PTZControl", "❌ View collection point failed: $error")
                                    result.error("VIEW_POINT_ERROR", error, code)
                                }
                            })
                        }

                        "deleteCollectionPoints" -> {
                            val models = call.argument<List<Map<String, Any>>>("models")
                            if (models == null) {
                                result.error("MISSING_PARAM", "models is required", null)
                                return@setMethodCallHandler
                            }
                            Log.d("PTZControl", "📍 Deleting ${models.size} collection points")
                            models.forEachIndexed { index, model ->
                                Log.d("PTZControl", "  📍 [$index] pointId=${model["pointId"]}, mpId=${model["mpId"]}, name=${model["name"]}")
                            }
                            val points = models.map { model ->
                                CollectionPointBean().apply {
                                    // Match iOS: set all fields
                                    id = model["pointId"] as? String ?: model["id"] as? String ?: ""
                                    mpId = model["mpId"] as? String ?: ""
                                    name = model["name"] as? String ?: ""
                                    pic = model["pic"] as? String ?: ""
                                    pos = model["pos"] as? String ?: ""
                                    encryption = model["encryption"] as? String ?: ""
                                    this.devId = devId
                                }
                            }
                            Log.d("PTZControl", "📍 Calling ptzManager.deleteCollectionPoints with ${points.size} points")
                            ptzManager.deleteCollectionPoints(points, object : IResultCallback {
                                override fun onSuccess() {
                                    Log.d("PTZControl", "✅ Collection points deleted")
                                    result.success(mapOf("success" to true))
                                }
                                override fun onError(code: String, error: String) {
                                    Log.e("PTZControl", "❌ Delete collection points failed: code=$code, error=$error")
                                    result.error("DELETE_POINTS_ERROR", error, code)
                                }
                            })
                        }

                        "renameCollectionPoint" -> {
                            val model = call.argument<Map<String, Any>>("model")
                            val newName = call.argument<String>("newName")
                            if (model == null || newName == null) {
                                result.error("MISSING_PARAM", "model and newName are required", null)
                                return@setMethodCallHandler
                            }
                            Log.d("PTZControl", "📍 Renaming collection point to: $newName")
                            val pointBean = CollectionPointBean().apply {
                                id = model["pointId"] as? String ?: model["id"] as? String ?: ""
                                mpId = model["mpId"] as? String ?: ""
                                name = model["name"] as? String ?: ""
                                this.devId = devId
                            }
                            ptzManager.modifyCollectionPoint(pointBean, newName, object : IResultCallback {
                                override fun onSuccess() {
                                    Log.d("PTZControl", "✅ Collection point renamed to: $newName")
                                    result.success(mapOf("success" to true))
                                }
                                override fun onError(code: String, error: String) {
                                    Log.e("PTZControl", "❌ Rename collection point failed: $error")
                                    result.error("RENAME_POINT_ERROR", error, code)
                                }
                            })
                        }

                        // Có thể thêm: "zoomControl", "motionTracking", "viewPreset", "addPreset", etc.
                        else -> result.notImplemented()
                    }
                }
        }
    }



    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // 🔥 Setup PiP MethodChannel
        setupPipChannel(flutterEngine)

        // Đăng ký Platform View cho hiển thị camera
        flutterEngine
            .platformViewsController
            .registry
            .registerViewFactory(
                "tuya_camera_view",
                TuyaCameraPlatformViewFactory(flutterEngine.dartExecutor.binaryMessenger )
            )


        // 1) Register Cloud render view
        val cloudFactory = CloudRenderViewFactory()
        flutterEngine
            .platformViewsController
            .registry
            .registerViewFactory("tuya_cloud_player_view", cloudFactory)

        // 2) Init plugin + inject factory
        val cloudPlugin = TuyaCloudPlaybackPlugin(this, flutterEngine.dartExecutor.binaryMessenger)
        cloudPlugin.cloudRenderViewFactory = cloudFactory

        Log.d("MainActivity", "✅ Cloud playback wired: view + plugin")

        flutterEngine
            .platformViewsController
            .registry
            .registerViewFactory("timeline_view", TimelinePlatformViewFactory(flutterEngine.dartExecutor.binaryMessenger))

        flutterEngine
            .platformViewsController
            .registry
            .registerViewFactory(
                "tuya_encrypted_image_view",
                EncryptedImageViewFactory(flutterEngine.dartExecutor.binaryMessenger)
            )

        // 🎥 Multi-Camera Platform View
        flutterEngine
            .platformViewsController
            .registry
            .registerViewFactory(
                TuyaMultiCameraPlugin.VIEW_TYPE,
                TuyaMultiCameraViewFactory(flutterEngine.dartExecutor.binaryMessenger)
            )

        // 🎥 Setup Multi-Camera Plugin (MethodChannel + EventChannel)
        setupMultiCameraPlugin(flutterEngine)

        // 🌩 Cloud Playback Platform View
        flutterEngine
            .platformViewsController
            .registry
            .registerViewFactory(
                "tuya_cloud_playback_view",
                com.camera_app.cloud_playback.TuyaCloudPlaybackViewFactory(flutterEngine.dartExecutor.binaryMessenger)
            )

        // 🌩 Setup Cloud Playback Plugin (MethodChannel + EventChannel)
        com.camera_app.cloud_playback.TuyaCloudPlaybackPlugin(this, flutterEngine.dartExecutor.binaryMessenger)

        // EventChannel cho pairing
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "tuya_device_pairing_event")
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    pairingEventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    pairingEventSink = null
                }
            })



        // EventChannel cho live stream trạng thái
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "tuya_camera_event")
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    Log.d("LiveStreamEventBus", "🔥 EventChannel ON LISTEN $events")
                    LiveStreamEventBus.liveEventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    Log.d("LiveStreamEventBus", "🔥 EventChannel ON Cancel")
                    LiveStreamEventBus.liveEventSink = null
                }
            })
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "tuya_playback_event").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    PlaybackEventBus.eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    PlaybackEventBus.eventSink = null
                }
            }
        )
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "tuya_device_pairing_result")
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    pairingResultSink = events
                }

                override fun onCancel(arguments: Any?) {
                    pairingResultSink = null
                }
            })


        if(pairingEventTuya == null ){
            EventChannel(flutterEngine.dartExecutor.binaryMessenger, "tuya_pairing_events")
                .setStreamHandler(object : EventChannel.StreamHandler {
                    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                        Log.d("Event Tuya", "Success Tuya")
                        pairingEventTuya = events
                    }

                    override fun onCancel(arguments: Any?) {
                        Log.d("Event Tuya", "Error Tuya")
                        pairingEventTuya = null
                    }
                })
        }

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "qr_device_pairing_status"
        ).setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                qrPairingStatusSink = events
            }

            override fun onCancel(arguments: Any?) {
                qrPairingStatusSink = null
            }
        })

        // 🔔 Doorbell EventChannel - for real-time doorbell call events
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, "tuya_doorbell_events")
            .setStreamHandler(com.camera_app.doorbell.DoorbellManager.getInstance(this))

        // 🔔 Doorbell MethodChannel - for doorbell call operations
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "tuya_doorbell")
            .setMethodCallHandler { call, result ->
                val doorbellManager = com.camera_app.doorbell.DoorbellManager.getInstance(this)
                when (call.method) {
                    "registerListener" -> {
                        doorbellManager.registerObserver(result)
                    }
                    "unregisterListener" -> {
                        doorbellManager.unregisterObserver(result)
                    }
                    "answerCall" -> {
                        val messageId = call.argument<String>("messageId")
                        if (messageId != null) {
                            doorbellManager.answerCall(messageId, result)
                        } else {
                            result.error("MISSING_PARAM", "messageId is required", null)
                        }
                    }
                    "refuseCall" -> {
                        val messageId = call.argument<String>("messageId")
                        if (messageId != null) {
                            doorbellManager.refuseCall(messageId, result)
                        } else {
                            result.error("MISSING_PARAM", "messageId is required", null)
                        }
                    }
                    "hangupCall" -> {
                        val messageId = call.argument<String>("messageId")
                        if (messageId != null) {
                            doorbellManager.hangupCall(messageId, result)
                        } else {
                            result.error("MISSING_PARAM", "messageId is required", null)
                        }
                    }
                    "generateFromPush" -> {
                        val deviceId = call.argument<String>("deviceId")
                        val messageType = call.argument<String>("messageType")
                        val messageId = call.argument<String>("messageId")
                        val startTime = call.argument<Long>("startTime") ?: 0L
                        val cid = call.argument<String>("cid")

                        if (deviceId != null && messageType != null && messageId != null) {
                            doorbellManager.generateCallFromPush(deviceId, messageType, messageId, startTime, cid, result)
                        } else {
                            result.error("MISSING_PARAM", "deviceId, messageType, messageId are required", null)
                        }
                    }
                    "getCurrentCall" -> {
                        doorbellManager.getCurrentCall(result)
                    }
                    "getCallByMessageId" -> {
                        val messageId = call.argument<String>("messageId")
                        if (messageId != null) {
                            doorbellManager.getCallByMessageId(messageId, result)
                        } else {
                            result.error("MISSING_PARAM", "messageId is required", null)
                        }
                    }
                    "setCallTimeout" -> {
                        val timeout = call.argument<Int>("timeout") ?: 25
                        doorbellManager.setCallTimeout(timeout, result)
                    }
                    "setIgnoreWhenCalling" -> {
                        val ignore = call.argument<Boolean>("ignore") ?: true
                        doorbellManager.setIgnoreWhenCalling(ignore, result)
                    }
                    else -> result.notImplemented()
                }
            }

    }

    // 🎥 Setup Multi-Camera Plugin
    private fun setupMultiCameraPlugin(flutterEngine: FlutterEngine) {
        val methodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            TuyaMultiCameraPlugin.METHOD_CHANNEL_NAME
        )
        val eventChannel = EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            TuyaMultiCameraPlugin.EVENT_CHANNEL_NAME
        )

        multiCameraPlugin = TuyaMultiCameraPlugin().apply {
            setup(this@MainActivity, methodChannel, eventChannel)
        }

        Log.d("MainActivity", "✅ Multi-Camera Plugin setup complete")
    }

    // 🔥 Setup PiP MethodChannel
    private fun setupPipChannel(flutterEngine: FlutterEngine) {
        pipMethodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PIP_CHANNEL)
        pipMethodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "enablePiP" -> {
                    isPiPEnabled = true
                    Log.d("PiP", "✅ PiP enabled for LiveViewScreen")
                    result.success(true)
                }
                "disablePiP" -> {
                    isPiPEnabled = false
                    Log.d("PiP", "❌ PiP disabled")
                    result.success(true)
                }
                "isPiPSupported" -> {
                    val supported = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        packageManager.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE)
                    } else false
                    result.success(supported)
                }
                else -> result.notImplemented()
            }
        }
    }

    // 🔥 Auto enter PiP when user presses Home (only if enabled)
    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        if (isPiPEnabled && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val params = android.app.PictureInPictureParams.Builder()
                .setAspectRatio(android.util.Rational(16, 9))
                .build()
            enterPictureInPictureMode(params)
            Log.d("PiP", "🖼️ Entering PiP mode")
        }
    }

    // 🔥 Notify Flutter when PiP mode changes
    override fun onPictureInPictureModeChanged(
        isInPictureInPictureMode: Boolean,
        newConfig: android.content.res.Configuration
    ) {
        super.onPictureInPictureModeChanged(isInPictureInPictureMode, newConfig)
        pipMethodChannel?.invokeMethod("onPipModeChanged", isInPictureInPictureMode)
        Log.d("PiP", if (isInPictureInPictureMode) "📺 Entered PiP mode" else "📱 Exited PiP mode")
    }

    private fun requestPermissionsIfNeeded() {
        val permissions = when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU -> arrayOf(
                // BLE & Bluetooth
//                Manifest.permission.BLUETOOTH_SCAN,
//                Manifest.permission.BLUETOOTH_CONNECT,
//
//                // Camera & Mic
//                Manifest.permission.CAMERA,
               Manifest.permission.RECORD_AUDIO,

//                Phone
                Manifest.permission.CALL_PHONE,
                // Location
                Manifest.permission.ACCESS_FINE_LOCATION,
                Manifest.permission.CALL_PHONE,
                Manifest.permission.READ_CALL_LOG,
                Manifest.permission.POST_NOTIFICATIONS
                // Media (Android 13+)
//                Manifest.permission.READ_MEDIA_IMAGES,
//                Manifest.permission.READ_MEDIA_VIDEO,
//                Manifest.permission.READ_MEDIA_AUDIO,

                // Notifications
//                Manifest.permission.POST_NOTIFICATIONS,
            )

//            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S -> arrayOf(
//                Manifest.permission.BLUETOOTH_SCAN,
//                Manifest.permission.BLUETOOTH_CONNECT,
//                Manifest.permission.CAMERA,
              //  Manifest.permission.RECORD_AUDIO,
//                Manifest.permission.ACCESS_FINE_LOCATION,
//                Manifest.permission.READ_EXTERNAL_STORAGE,
//            )

            else -> arrayOf(
//                Manifest.permission.BLUETOOTH,
//                Manifest.permission.BLUETOOTH_ADMIN,
//                Manifest.permission.CAMERA,
               Manifest.permission.RECORD_AUDIO,
                Manifest.permission.ACCESS_FINE_LOCATION,
                Manifest.permission.POST_NOTIFICATIONS,
                Manifest.permission.CALL_PHONE,
                Manifest.permission.READ_CALL_LOG,


//                Manifest.permission.READ_EXTERNAL_STORAGE,
//                Manifest.permission.WRITE_EXTERNAL_STORAGE,
            )
        }

        val missingPermissions = permissions.filter {
            ContextCompat.checkSelfPermission(this, it) != PackageManager.PERMISSION_GRANTED
        }

        if (missingPermissions.isNotEmpty()) {
            ActivityCompat.requestPermissions(this, missingPermissions.toTypedArray(), 1001)
        }
    }
    fun getPairingEventSink(): EventChannel.EventSink? = pairingEventSink

    // 🔔 Handle new intent (when app is already running and notification is tapped)
    override fun onNewIntent(intent: android.content.Intent) {
        super.onNewIntent(intent)
        handleDoorbellIntent(intent)
    }

    // 🔔 Handle doorbell push notification intent
    private fun handleDoorbellIntent(intent: android.content.Intent?) {
        if (intent == null) return

        val deviceId = intent.getStringExtra("doorbell_device_id")
        val messageId = intent.getStringExtra("doorbell_message_id")

        if (deviceId != null && messageId != null) {
            Log.d("MainActivity", "🔔 Handling doorbell intent: deviceId=$deviceId, messageId=$messageId")

            // Send event to Flutter via MethodChannel
            flutterEngine?.dartExecutor?.binaryMessenger?.let { messenger ->
                Handler(Looper.getMainLooper()).postDelayed({
                    try {
                        MethodChannel(messenger, "tuya_doorbell").invokeMethod(
                            "onDoorbellPushReceived",
                            mapOf(
                                "deviceId" to deviceId,
                                "messageId" to messageId
                            )
                        )
                    } catch (e: Exception) {
                        Log.e("MainActivity", "❌ Error sending doorbell event to Flutter: ${e.message}")
                    }
                }, 1000) // Delay to ensure Flutter is ready
            }

            // Cancel the notification since we're handling the call
            val notificationManager = getSystemService(NOTIFICATION_SERVICE) as android.app.NotificationManager
            notificationManager.cancel(8888) // DOORBELL_NOTIFICATION_ID
        }
    }
}
