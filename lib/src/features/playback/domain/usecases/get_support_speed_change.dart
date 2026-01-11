import 'package:camera_app/src/features/playback/domain/repositories/playback_repository.dart';

class GetSupportedSpeedsUseCase {
  final PlaybackRepository repository;
  GetSupportedSpeedsUseCase(this.repository);

  Future<List<int>> call(String devId) {
    return repository.getSupportedSpeeds(devId);
  }
}
