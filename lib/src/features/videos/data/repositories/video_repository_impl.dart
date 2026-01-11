import 'package:camera_app/src/features/videos/data/datasources/mock_video_datasource.dart';

import '../../domain/entities/video_stream.dart';
import '../../domain/repositories/video_repository.dart';

class VideoRepositoryImpl implements VideoRepository {
  final VideoDataSource dataSource;

  VideoRepositoryImpl(this.dataSource);

  @override
  Future<VideoStream> openStream(String devId) async {
    final model = await dataSource.openStream(devId);
    return model.toEntity();
  }

  @override
  Future<bool> closeStream() {
    return dataSource.closeStream();
  }

  // @override
  // Future<int> getVideoQuality() {
  //   return dataSource.getVideoQuality();
  // }

  // @override
  // Future<bool> setVideoQuality(String deviceId, int quality) {
  //   return dataSource.setVideoQuality(quality);
  // }
}
