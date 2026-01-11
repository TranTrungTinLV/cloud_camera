class VideoStream {
  final String deviceId;
  final int channel;
  final bool isStreaming;
  final int quality;

  VideoStream({required this.deviceId, required this.channel, required this.isStreaming, required this.quality});

  VideoStream copyWith({String? deviceId, int? channel, bool? isStreaming, int? quality}) {
    return VideoStream(
      deviceId: deviceId ?? this.deviceId,
      channel: channel ?? this.channel,
      isStreaming: isStreaming ?? this.isStreaming,
      quality: quality ?? this.quality,
    );
  }
}
