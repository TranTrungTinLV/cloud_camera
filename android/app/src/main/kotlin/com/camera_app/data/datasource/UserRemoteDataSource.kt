package com.camera_app.data.datasource

import android.content.Context
import android.util.Log
import android.widget.Toast
import com.google.firebase.messaging.FirebaseMessaging
import com.thingclips.smart.android.user.api.ILoginCallback
import com.thingclips.smart.android.user.api.ILogoutCallback
import com.thingclips.smart.android.user.api.IRegisterCallback
import com.thingclips.smart.android.user.api.IResetPasswordCallback
import com.thingclips.smart.android.user.bean.User
import com.thingclips.smart.home.sdk.ThingHomeSdk
import com.thingclips.smart.sdk.ThingSdk
import com.thingclips.smart.sdk.api.IResultCallback
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException
import kotlin.coroutines.suspendCoroutine

class UserRemoteDataSource(private val context: Context) {
    suspend fun login(email: String, password: String, countryCode: String): Result<Map<String,Any>> {
        return try {
            suspendCoroutine { cont ->
                ThingHomeSdk.getUserInstance().loginWithEmail(
                    countryCode, email, password,
                    object : ILoginCallback {
                        override fun onSuccess(user: User) {
                            registerDeviceForPush()
                            val response = hashMapOf(
                                "success" to true,
                                "uid" to (user.uid ?: ""),
                                "username" to (user.username ?: ""),
                                "nickname" to (user.nickName ?: ""),
                                "phone" to (user.mobile ?: ""),

                                "sid" to (user.sid ?: ""),
                            )
                            cont.resume(Result.success(response))
                        }
                        override fun onError(code: String, error: String) {
                            cont.resumeWithException(Exception("code: $code. error: $error"))
                        }
                    }
                )
            }
//            Reset the password
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    /**
     * Register this device with Tuya push using FCM token after login.
     * Best-effort; login result is still returned even if registration fails.
     */
    private fun registerDeviceForPush() {
        FirebaseMessaging.getInstance().token.addOnCompleteListener { task ->
            if (!task.isSuccessful) {
                Log.e("TuyaFCM", "Failed to get FCM token: ${task.exception?.message}")
                return@addOnCompleteListener
            }

            val token = task.result
            if (token.isNullOrBlank()) {
                Log.e("TuyaFCM", "FCM token is null or blank, skip registerDevice")
                return@addOnCompleteListener
            }

            Log.d("TuyaFCM", "Registering device with FCM token $token")
            ThingHomeSdk.getPushInstance().registerDevice(token, "fcm", object : IResultCallback {
                override fun onError(code: String, error: String) {
                    Log.e("TuyaFCM", "registerDevice failed: $code - $error")
                }

                override fun onSuccess() {
                    Log.d("TuyaFCM", "registerDevice success")
                }
            })
        }
    }
    suspend fun register(email: String, password: String, countryCode: String, code: String): Result<Unit> {
        return try {
            suspendCoroutine { cont ->
                ThingHomeSdk.getUserInstance().registerAccountWithEmail(
                    countryCode, email, password, code,
                    object : IRegisterCallback {
                        override fun onSuccess(user: User) {
                            cont.resume(Result.success(Unit))
                        }

                        override fun onError(code: String, error: String) {
                            Toast.makeText(context, "code: $code error: $error", Toast.LENGTH_SHORT).show()
                            cont.resumeWithException(Exception("code: $code error: $error"))
                        }
                    }
                )
            }
        } catch (e: Exception) {
            Result.failure(e)
        }}

    suspend fun loginWithGoogle(
        countryCode: String,
        idToken: String
    ): Result<Map<String, Any>> {
        return try {
            suspendCoroutine { cont ->
                val type = "gg"   // Google login
                val extraInfo = "{\"pubVersion\":1}"
                ThingHomeSdk.getUserInstance().thirdLogin(
                    countryCode,
                    idToken,
                    type,
                    extraInfo,
                    object : ILoginCallback {
                        override fun onSuccess(user: User) {
                            registerDeviceForPush()
                            val response = hashMapOf(
                                "success" to true,
                                "uid" to (user.uid ?: ""),
                                "username" to (user.username ?: ""),
                                "nickname" to (user.nickName ?: ""),
                                "headIconUrl" to (user.headPic ?: ""),
                                "email" to (user.email ?: ""),
                                "phone" to (user.mobile ?: ""),
                                "sid" to (user.sid ?: ""),
                                "timezoneId" to (user.timezoneId ?: ""),
                                "tempUnit" to (user.tempUnit),
                            )
                            cont.resume(Result.success(response))
                        }

                        override fun onError(code: String, error: String) {
                            cont.resumeWithException(Exception("code: $code. error: $error"))
                        }
                    }
                )
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }



    suspend fun loginFacebook(
        countryCode: String,
        idToken: String
    ): Result<Map<String, Any>> {
        return try {
            suspendCoroutine { cont ->
                val type = "fb"   // Google login
                ThingHomeSdk.getUserInstance().thirdLogin(
                    countryCode,
                    idToken,
                    type,
                    object : ILoginCallback {
                        override fun onSuccess(user: User) {
                            registerDeviceForPush()
                            val response = hashMapOf(
                                "success" to true,
                                "uid" to (user.uid ?: ""),
                                "username" to (user.username ?: ""),
                                "nickname" to (user.nickName ?: ""),
                                "headIconUrl" to (user.headPic ?: ""),
                                "email" to (user.email ?: ""),
                                "phone" to (user.mobile ?: ""),
                                "sid" to (user.sid ?: ""),
                                "timezoneId" to (user.timezoneId ?: ""),
                                "tempUnit" to (user.tempUnit),
                            )
                            cont.resume(Result.success(response))
                        }

                        override fun onError(code: String, error: String) {
                            cont.resumeWithException(Exception("code: $code. error: $error"))
                        }
                    }
                )
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    suspend fun sendVerifyCode(email: String, countryCode: String, type: Int): Result<Unit> {
        return try {
            suspendCoroutine { cont ->
                ThingHomeSdk.getUserInstance().sendVerifyCodeWithUserName(
                    email, "", countryCode, type,
                    object : IResultCallback {
                        override fun onError(code: String, error: String) {
//                            Toast.makeText(context, "code: $code error: $error", Toast.LENGTH_SHORT).show()
                            Log.d("VerifyCode", "code: $code error: $error")
                            cont.resumeWithException(Exception("code: $code error: $error"))
                        }

                        override fun onSuccess() {
//                            Toast.makeText(context, "Verification code returned successfully.", Toast.LENGTH_SHORT).show()
                            Log.d("VerifyCode", "Verification code returned successfully.")
                            cont.resume(Result.success(Unit))
                        }
                    }
                )
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
    suspend fun verifyCode(email: String, countryCode: String, code: String, type: Int): Result<Unit> {
        return try {
            suspendCoroutine { cont ->
                ThingHomeSdk.getUserInstance().checkCodeWithUserName(
                    email, "", countryCode, code, type,
                    object : IResultCallback {
                        override fun onSuccess() {
                            // Đúng cách: resume với Result.success(Unit)
                            cont.resume(Result.success(Unit))
                        }

                        override fun onError(errorCode: String?, errorMessage: String?) {
                            // Đúng cách: resume với Exception
                            cont.resumeWithException(Exception("code: ${errorCode ?: "INVALID_OTP"} error: ${errorMessage ?: "Wrong OTP code"}"))
                        }
                    }
                )
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    suspend fun resetpasswordWithEmail(countryCode: String,email: String, emailCode: String, newPassword: String): Result<Unit> {
        return try {
            suspendCoroutine { cont ->
                ThingHomeSdk.getUserInstance().resetEmailPassword(
                    countryCode,
                    email,
                    emailCode,
                    newPassword,
                    object : IResetPasswordCallback {
                        override fun onSuccess() {
                            Toast.makeText(
                                context,
                                "Password reset successfully.",
                                Toast.LENGTH_SHORT
                            ).show()
                            cont.resume(Result.success(Unit))
                        }

                        override fun onError(code: String, error: String) {
                            cont.resumeWithException(Exception("code: $code. error: $error"))
                        }
                    }
                )
            }
        }catch (e: Exception) {
            Result.failure(e)
        }}

    suspend fun updateUserLocation(lat: Double, lon: Double): Result<Unit> {
        return try {
            // Convert lat/lon sang String nếu ThingBaseSdk yêu cầu String
            val latStr = lat.toString()
            val lonStr = lon.toString()
            ThingSdk.setLatAndLong(latStr, lonStr)
            // 👇 Get lại để confirm
            val confirmedLat = ThingSdk.getLatitude()
            val confirmedLon = ThingSdk.getLongitude()
            Log.d("UserLocation", "Set OK: lat=$latStr, lon=$lonStr")
            Log.d("UserLocation", "Confirmed from SDK: lat=$confirmedLat, lon=$confirmedLon")
            Result.success(Unit)
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    suspend fun cancelAccount(): Result<Unit> {
        return try {
            suspendCoroutine { cont ->
                ThingHomeSdk.getUserInstance().cancelAccount(object : IResultCallback {
                    override fun onSuccess() {
                        Log.d("TuyaUser", "✅ Cancel account request sent")
                        cont.resume(Result.success(Unit))
                    }

                    override fun onError(code: String, error: String) {
                        Log.e("TuyaUser", "❌ Cancel account failed: $code - $error")
                        cont.resumeWithException(Exception("Cancel failed: $code - $error"))
                    }
                })
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    suspend fun logout(): Result<Unit> {
        return try {
            suspendCoroutine { cont ->
                ThingHomeSdk.getUserInstance().logout(object : ILogoutCallback {
                    override fun onSuccess() {
                        Log.d("TuyaUser", "✅ Logout account request sent")
                        cont.resume(Result.success(Unit))
                    }

                    override fun onError(code: String, error: String) {
                        Log.e("TuyaUser", "❌ Logout account failed: $code - $error")
                        cont.resumeWithException(Exception("Cancel failed: $code - $error"))
                    }
                })
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
}
