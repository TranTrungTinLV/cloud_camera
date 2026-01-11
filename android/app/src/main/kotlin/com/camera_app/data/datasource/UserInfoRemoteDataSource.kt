package com.camera_app.data.datasource

import android.util.Log
import com.thingclips.smart.home.sdk.ThingHomeSdk
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException
import kotlin.coroutines.suspendCoroutine

class UserInfoRemoteDataSource {
    suspend fun updateNickname(nickname: String): Result<Unit> {
        return try {
            suspendCoroutine { cont ->
                ThingHomeSdk.getUserInstance().updateNickName(nickname, object : com.thingclips.smart.android.user.api.IReNickNameCallback {
                    override fun onSuccess() {
                        Log.d("TuyaUser", "✅ Nickname updated successfully")
                        cont.resume(Result.success(Unit))
                    }
                    override fun onError(code: String?, error: String?) {
                        Log.e("TuyaUser", "❌ Failed to update nickname: $code - $error")
                        cont.resumeWithException(Exception("Update failed: $code - $error"))
                    }
                })
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    suspend fun getUserInfo(): Result<Map<String, Any>> {
        return try {
            suspendCoroutine { cont ->
                val user = ThingHomeSdk.getUserInstance().user
                Log.d("TuyaUser", "uid = ${user?.uid}")
                Log.d("TuyaUser", "userName = ${user?.username}")
                Log.d("TuyaUser", "email = ${user?.email}")
                Log.d("TuyaUser", "mobile = ${user?.mobile}")
                Log.d("TuyaUser", "sid = ${user?.sid}")

                if (user != null) {
                    val info = hashMapOf<String, Any>(
                        "userName" to (user.username ?: ""),
                        "countryCode" to (user.phoneCode ?: ""),
                        "email" to (user.email ?: ""),
                        "ecode" to (user.ecode ?: ""),
                        "phone_number" to (user.mobile ?: ""),
                        "partner_identity" to (user.partnerIdentity ?: ""),
                        "nickname" to (user.nickName ?: ""),
                        "head_icon_url" to (user.headPic ?: ""),
                        "uid" to (user.uid ?: ""),
                        "tempUnit" to (user.tempUnit ?: 0),
                        "is_login" to true
                    )
                    cont.resume(Result.success(info))
                } else {
                    cont.resumeWithException(Exception("User not found"))
                }
            }
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
}