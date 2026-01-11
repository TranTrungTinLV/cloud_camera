enum CloudServiceStatus {
  active, // state == 'valid_data'
  expired, // state == 'expired_data' || 'expired_no_data'
  inactive, // state == 'no_service' || others
}

class CloudState {
  final String state;
  final int stateCode;
  final String deviceId;
  final List<CloudDayEntity> cloudDays;

  CloudState({required this.state, required this.stateCode, required this.deviceId, this.cloudDays = const []});

  bool get hasService => state != 'no_service';
  bool get hasData => state == 'valid_data' || state == 'expired_data';
  bool get isExpired => state == 'expired_data' || state == 'expired_no_data';

  CloudServiceStatus get cloudStatus {
    if (state == 'valid_data') {
      return CloudServiceStatus.active;
    } else if (state == 'expired_data' || state == 'expired_no_data') {
      return CloudServiceStatus.expired;
    } else {
      return CloudServiceStatus.inactive;
    }
  }

  factory CloudState.fromMap(Map<String, dynamic> map) {
    final cloudDaysList =
        (map['cloudDays'] as List?)?.map((e) => CloudDayEntity.fromMap(Map<String, dynamic>.from(e))).toList() ?? [];

    return CloudState(
      state: map['state'] as String? ?? 'unknown',
      stateCode: map['stateCode'] as int? ?? -1,
      deviceId: map['deviceId'] as String? ?? '',
      cloudDays: cloudDaysList,
    );
  }
}

class CloudDayEntity {
  final int sumDuration;
  final String uploadDay;
  final int timestamp;
  final int currentDayStart;
  final int currentDayEnd;

  CloudDayEntity({
    required this.sumDuration,
    required this.uploadDay,
    required this.timestamp,
    required this.currentDayStart,
    required this.currentDayEnd,
  });

  DateTime get date => DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);

  factory CloudDayEntity.fromMap(Map<String, dynamic> map) {
    return CloudDayEntity(
      sumDuration: (map['sumDuration'] as num?)?.toInt() ?? 0,
      uploadDay: map['uploadDay'] as String? ?? '',
      timestamp: (map['timestamp'] as num?)?.toInt() ?? 0,
      currentDayStart: (map['currentDayStart'] as num?)?.toInt() ?? 0,
      currentDayEnd: (map['currentDayEnd'] as num?)?.toInt() ?? 0,
    );
  }
}

class CloudTimePieceEntity {
  final int startTime;
  final int endTime;
  final int playTime;

  CloudTimePieceEntity({required this.startTime, required this.endTime, required this.playTime});

  int get duration => endTime - startTime;

  DateTime get startDateTime => DateTime.fromMillisecondsSinceEpoch(startTime * 1000);
  DateTime get endDateTime => DateTime.fromMillisecondsSinceEpoch(endTime * 1000);

  factory CloudTimePieceEntity.fromMap(Map<String, dynamic> map) {
    return CloudTimePieceEntity(
      startTime: (map['startTime'] as num?)?.toInt() ?? 0,
      endTime: (map['endTime'] as num?)?.toInt() ?? 0,
      playTime: (map['playTime'] as num?)?.toInt() ?? 0,
    );
  }
}

class CloudTimeEventEntity {
  final int startTime;
  final int endTime;
  final String snapshotUrl;
  final String describe;
  final bool isEncrypted;

  CloudTimeEventEntity({
    required this.startTime,
    required this.endTime,
    required this.snapshotUrl,
    required this.describe,
    this.isEncrypted = false,
  });

  int get duration => endTime - startTime;

  factory CloudTimeEventEntity.fromMap(Map<String, dynamic> map) {
    return CloudTimeEventEntity(
      startTime: (map['startTime'] as num?)?.toInt() ?? 0,
      endTime: (map['endTime'] as num?)?.toInt() ?? 0,
      snapshotUrl: _formatSnapshotUrl(map['snapshotUrl'] as String? ?? '', map['encryptionKey'] as String?),
      describe: map['describe'] as String? ?? '',
      isEncrypted: map['isEncrypted'] as bool? ?? false,
    );
  }

  static String _formatSnapshotUrl(String url, String? key) {
    if (url.isEmpty) return '';
    if (key != null && key.isNotEmpty) {
      return '$url@$key';
    }
    return url;
  }
}
