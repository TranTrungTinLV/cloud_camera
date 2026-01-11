import '../entities/video_stream.dart';

abstract class VideoRepository {
  Future<VideoStream> openStream(String devId);
  Future<bool> closeStream();
}
