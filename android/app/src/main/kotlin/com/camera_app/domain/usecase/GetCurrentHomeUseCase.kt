import com.camera_app.domain.repository.AuthRepository

class GetCurrentHomeUseCase(private val repository: AuthRepository) {
    suspend operator fun invoke(): Result<Map<String, Any?>> {
        return repository.getRoomCurrentHome()
    }
}