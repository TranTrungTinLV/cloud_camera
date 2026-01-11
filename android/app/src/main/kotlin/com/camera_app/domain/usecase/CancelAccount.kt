package com.camera_app.domain.usecase
import com.camera_app.domain.repository.AuthRepository

class CancelAccountUseCase(private val repository: AuthRepository) {
suspend operator fun invoke(): Result<Unit> {
return repository.cancelAccount()
}
}