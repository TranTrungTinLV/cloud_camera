import '../../repositories/video_repository.dart';

class CloseStreamUseCase {
  final VideoRepository repository;

  CloseStreamUseCase(this.repository);

  Future<bool> call() {
    return repository.closeStream();
  }
}
