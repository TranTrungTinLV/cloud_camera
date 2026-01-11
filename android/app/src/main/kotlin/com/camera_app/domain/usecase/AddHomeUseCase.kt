package com.camera_app.domain.usecase

import com.camera_app.domain.repository.AuthRepository

class AddHomeWithNameUseCase(private val repository: AuthRepository) {
    suspend operator fun invoke(
        name: String,
        lat: Double,
        lon: Double,
        geoName: String,
        rooms: List<String> = listOf("Living Room")
    ): Result<Long> {
        return repository.addHomeWithName(name, lat, lon, geoName, rooms)
    }
}