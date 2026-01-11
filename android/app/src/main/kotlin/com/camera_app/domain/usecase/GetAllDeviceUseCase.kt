import com.camera_app.domain.repository.AuthRepository

class GetAllDevicesUseCase(private val repository: AuthRepository) {
    suspend operator fun invoke(): Result<List<Map<String, Any?>>> {
        return repository.queryHomeList()
    }
}