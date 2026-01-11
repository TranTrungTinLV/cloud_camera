package com.camera_app.domain.usecase

import com.camera_app.domain.repository.AuthRepository

class LogOutUserUseCase(private val repository: AuthRepository) {
    suspend operator fun invoke() =
        repository.logout()
}