import '../../domain/entities/video_stream.dart';

class VideoStreamModel {
  final String deviceId;
  final int channel;
  final bool? isStreaming;
  int quality;

  VideoStreamModel({required this.deviceId, this.channel = 0, this.isStreaming = false, this.quality = 0});

  factory VideoStreamModel.fromEntity(VideoStream entity) {
    return VideoStreamModel(
      deviceId: entity.deviceId,
      channel: entity.channel,
      isStreaming: entity.isStreaming,
      quality: entity.quality,
    );
  }

  VideoStream toEntity() {
    return VideoStream(deviceId: deviceId, channel: channel, isStreaming: isStreaming!, quality: quality);
  }

  VideoStreamModel copyWith({String? deviceId, int? channel, bool? isStreaming, int? quality}) {
    return VideoStreamModel(
      deviceId: deviceId ?? this.deviceId,
      channel: channel ?? this.channel,
      isStreaming: isStreaming ?? this.isStreaming,
      quality: quality ?? this.quality,
    );
  }
}
