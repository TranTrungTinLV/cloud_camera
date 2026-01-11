import 'package:camera_app/src/features/playback/domain/entities/playback_control.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/playback_entity.dart';

class PlaybackListModel extends PlaybackListEntity {
  PlaybackListModel({
    required super.did,
    required super.channel,
    super.recordType = 'all',
    required super.startTime,
    required super.endTime,
    super.isCloud = false,
    super.thumbnailUrl,
  });

  factory PlaybackListModel.fromJson(Map<String, dynamic> json) {
    return PlaybackListModel(
      did: json['did'],
      channel: json['channel'],
      recordType: json['recordType'],
      startTime: DateTime.parse(json['startTime']),
      endTime: DateTime.parse(json['endTime']),
      isCloud: json['isCloud'] ?? false,
      thumbnailUrl: json['thumbnailUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'did': did,
      'channel': channel,
      'recordType': recordType,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'isCloud': isCloud,
      'thumbnailUrl': thumbnailUrl,
    };
  }
}

class PlaybackModel extends PlaybackControlEntity {
  final IconData? iconPlayBack2;
  PlaybackModel({
    super.iconPlayBack,
    required super.labelPlayBack,
    super.speed,
    super.isActive,
    super.onTap,
    this.iconPlayBack2,
  });
  factory PlaybackModel.fromJson(Map<String, dynamic> json) {
    return PlaybackModel(
      iconPlayBack: (json['iconPlayBack']),
      iconPlayBack2: json['iconPlayBack2'],
      labelPlayBack: json['labelPlayBack'],
      isActive: json['isActive'] ?? false,
      speed: _parsePlaybackSpeed(json['speed']),
    );
  }
  static PlaybackSpeed _parsePlaybackSpeed(dynamic value) {
    if (value is String) {
      switch (value) {
        case 'x1':
          return PlaybackSpeed.x1;
        case 'x2':
          return PlaybackSpeed.x2;
        case 'x4':
          return PlaybackSpeed.x4;
        case 'x8':
          return PlaybackSpeed.x8;
        default:
          return PlaybackSpeed.x1;
      }
    }
    return PlaybackSpeed.x1;
  }
}
