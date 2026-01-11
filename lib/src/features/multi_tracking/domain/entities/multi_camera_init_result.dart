import 'package:equatable/equatable.dart';

class MultiCameraInitResult extends Equatable {
  const MultiCameraInitResult({
    required this.deviceId,
    required this.supportsVideoSplitting,
    required this.maxViews,
    required this.currentPreviews,
  });

  final String deviceId;
  final bool supportsVideoSplitting;
  final int maxViews;
  final int currentPreviews;

  factory MultiCameraInitResult.fromMap(Map<String, dynamic> map) {
    return MultiCameraInitResult(
      deviceId: map['deviceId'] as String? ?? '',
      supportsVideoSplitting: map['supportsVideoSplitting'] == true,
      maxViews: map['maxViews'] as int? ?? 4,
      currentPreviews: map['currentPreviews'] as int? ?? 0,
    );
  }

  MultiCameraInitResult copyWith({bool? supportsVideoSplitting, int? maxViews, int? currentPreviews}) {
    return MultiCameraInitResult(
      deviceId: deviceId,
      supportsVideoSplitting: supportsVideoSplitting ?? this.supportsVideoSplitting,
      maxViews: maxViews ?? this.maxViews,
      currentPreviews: currentPreviews ?? this.currentPreviews,
    );
  }

  @override
  List<Object?> get props => [deviceId, supportsVideoSplitting, maxViews, currentPreviews];
}
