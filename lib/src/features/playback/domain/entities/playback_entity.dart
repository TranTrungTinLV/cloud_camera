class PlaybackListEntity {
  final String did;
  final int channel;
  final String recordType;
  final DateTime startTime;
  final DateTime endTime;
  final bool isCloud;
  final String? thumbnailUrl;
  final bool? isSuccess;
  final String? result; // "ok", "auth_failure", etc.
  PlaybackListEntity({
    required this.did,
    required this.channel,
    required this.recordType,
    required this.startTime,
    required this.endTime,
    this.isCloud = false,
    this.isSuccess,
    this.result,
    this.thumbnailUrl,
  });

  @override
  String toString() {
    return 'PlaybackListEntity{'
        'did: $did, '
        'channel: $channel, '
        'recordType: $recordType, '
        'startTime: $startTime, '
        'endTime: $endTime, '
        'isCloud: $isCloud, '
        'thumbnailUrl: $thumbnailUrl, '
        'isSuccess: $isSuccess, '
        'result: $result'
        '}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PlaybackListEntity &&
        other.did == did &&
        other.channel == channel &&
        other.recordType == recordType &&
        other.startTime == startTime &&
        other.endTime == endTime &&
        other.isCloud == isCloud &&
        other.thumbnailUrl == thumbnailUrl &&
        other.isSuccess == isSuccess &&
        other.result == result;
  }

  @override
  int get hashCode {
    return did.hashCode ^
        channel.hashCode ^
        recordType.hashCode ^
        startTime.hashCode ^
        endTime.hashCode ^
        isCloud.hashCode ^
        thumbnailUrl.hashCode ^
        isSuccess.hashCode ^
        result.hashCode;
  }
}
