package com.camera_app.domain.usecase

import com.camera_app.domain.repository.AuthRepository

class LoginUserUseCase(private val repository: AuthRepository) {
    suspend operator fun invoke(email: String, password: String, countryCode: String) =
        repository.login(email, password, countryCode)
}