/// Doorbell call entity representing a doorbell call
class DoorbellCall {
  final String messageId;
  final String deviceId;
  final String deviceName;
  final String type;
  final DateTime time;
  final CallStatus status;

  const DoorbellCall({
    required this.messageId,
    required this.deviceId,
    required this.deviceName,
    required this.type,
    required this.time,
    required this.status,
  });

  DoorbellCall copyWith({
    String? messageId,
    String? deviceId,
    String? deviceName,
    String? type,
    DateTime? time,
    CallStatus? status,
  }) {
    return DoorbellCall(
      messageId: messageId ?? this.messageId,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      type: type ?? this.type,
      time: time ?? this.time,
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return 'DoorbellCall(messageId: $messageId, deviceId: $deviceId, deviceName: $deviceName, type: $type, time: $time, status: $status)';
  }
}

/// Enum representing doorbell call status
enum CallStatus {
  ringing,
  answered,
  declined,
  hungUp,
  timeout,
  answeredByOther,
  canceled;

  factory CallStatus.fromString(String value) {
    switch (value.toUpperCase()) {
      case 'RINGING':
        return CallStatus.ringing;
      case 'ANSWERED':
        return CallStatus.answered;
      case 'DECLINED':
        return CallStatus.declined;
      case 'HUNG_UP':
        return CallStatus.hungUp;
      case 'TIMEOUT':
        return CallStatus.timeout;
      case 'ANSWERED_BY_OTHER':
        return CallStatus.answeredByOther;
      case 'CANCELED':
        return CallStatus.canceled;
      default:
        return CallStatus.ringing;
    }
  }
}

/// Enum representing doorbell event types from native
enum DoorbellEventType {
  callReceived,
  callAnswered,
  callRefused,
  callHungUp,
  callCanceled,
  callAnsweredByOther;

  factory DoorbellEventType.fromString(String value) {
    switch (value) {
      case 'callReceived':
        return DoorbellEventType.callReceived;
      case 'callAnswered':
        return DoorbellEventType.callAnswered;
      case 'callRefused':
        return DoorbellEventType.callRefused;
      case 'callHungUp':
        return DoorbellEventType.callHungUp;
      case 'callCanceled':
        return DoorbellEventType.callCanceled;
      case 'callAnsweredByOther':
        return DoorbellEventType.callAnsweredByOther;
      default:
        return DoorbellEventType.callReceived;
    }
  }
}
