package com.camera_app.domain.usecase

import com.camera_app.domain.repository.AuthRepository

class RegisterUserUseCase(private val repository: AuthRepository) {
    suspend operator fun invoke(email: String, password: String, countryCode: String,code: String) =
        repository.register(email, password, countryCode,code)
}