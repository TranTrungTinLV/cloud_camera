package com.camera_app.domain.repository

import com.camera_app.data.datasource.AuthRemoteDataSource


interface AuthRepository {
    suspend fun register(email: String, password: String, countryCode: String,code: String): Result<Unit>
    suspend fun login(email: String, password: String, countryCode: String): Result<Map<String, Any>>
    suspend fun cancelAccount(): Result<Unit>
    suspend fun logout(): Result<Unit>
    suspend fun getToken(homeId: Long): Result<String>


    suspend fun addHomeWithName(
        name: String,
        lat: Double,
        lon: Double,
        geoName: String,
        rooms: List<String> = listOf("Living Room")
    ): Result<Long>
    suspend fun queryHomeList(): Result<List<Map<String, Any?>>>
    suspend fun getRoomCurrentHome(): Result<Map<String, Any?>>

}

class AuthRepositoryImpl(
    private val remoteDataSource: AuthRemoteDataSource
) : AuthRepository {
    override suspend fun register(email: String, password: String, countryCode: String,code: String): Result<Unit> {
        // Tạm hardcode code (sau này nhận từ UI)
        return remoteDataSource.register(email, password, countryCode, code)
    }

    override suspend fun login(email: String, password: String, countryCode: String): Result<Map<String, Any>> {
        return remoteDataSource.login(email, password, countryCode)
    }

    override suspend fun cancelAccount(): Result<Unit> {
        return remoteDataSource.cancelAccount()
    }

    override suspend fun logout(): Result<Unit>{
        return remoteDataSource.logout()
    }

    override suspend fun getToken(homeId: Long): Result<String>{
        return remoteDataSource.getToken(homeId)
    }

    override suspend fun addHomeWithName(
        name: String,
        lat: Double,
        lon: Double,
        geoName: String,
        rooms: List<String>
    ): Result<Long> {
        return remoteDataSource.addHomeWithName(name,lat, lon, geoName, rooms)
    }

    override suspend fun queryHomeList(): Result<List<Map<String, Any?>>>{
        return remoteDataSource.queryHomeList()
    }
    override suspend fun getRoomCurrentHome(): Result<Map<String, Any?>>{
        return remoteDataSource.getRoomCurrentHome()
    }
}
