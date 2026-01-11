class AudioVisualAlarmEntity {
  final bool isAudioEnabled;
  final bool isFlashingEnabled;

  const AudioVisualAlarmEntity({required this.isAudioEnabled, required this.isFlashingEnabled});

  AudioVisualAlarmEntity copyWith({bool? isAudioEnabled, bool? isFlashingEnabled}) {
    return AudioVisualAlarmEntity(
      isAudioEnabled: isAudioEnabled ?? this.isAudioEnabled,
      isFlashingEnabled: isFlashingEnabled ?? this.isFlashingEnabled,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AudioVisualAlarmEntity &&
        other.isAudioEnabled == isAudioEnabled &&
        other.isFlashingEnabled == isFlashingEnabled;
  }

  @override
  int get hashCode => isAudioEnabled.hashCode ^ isFlashingEnabled.hashCode;
}
