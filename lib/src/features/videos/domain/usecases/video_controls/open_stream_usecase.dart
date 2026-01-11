import '../../entities/video_stream.dart';
import '../../repositories/video_repository.dart';

class OpenStreamUseCase {
  final VideoRepository repository;

  OpenStreamUseCase(this.repository);

  Future<VideoStream> call(String devId) {
    return repository.openStream(devId);
  }
}
