import 'package:camera_app/src/features/playback/data/models/playback_model.dart';
import 'package:camera_app/src/features/playback/domain/entities/playback_control.dart';
import 'package:flutter/material.dart';
import 'package:iconify_flutter/icons/material_symbols.dart'; // for Non Colorful Icons

List<PlaybackControlEntity> featurePlayBack = [
  // PlaybackModel(labelPlayBack: 'capture', iconPlayBack: Zondicons.camera),
  // PlaybackModel(labelPlayBack: 'record', iconPlayBack: (Zondicons.video_camera)),
  PlaybackModel(labelPlayBack: 'download', iconPlayBack: Icons.download),
  PlaybackModel(
    labelPlayBack: 'cloud',
    iconPlayBack: MaterialSymbols.cloud,
    onTap:
        null, // Will be set dynamically: onServiceCloudTap: () => _openCloudStoragePurchaseFlow('cloud', localizations)
  ),
  PlaybackModel(labelPlayBack: 'listen_audio', iconPlayBack: Icons.volume_up, iconPlayBack2: Icons.volume_off),
  PlaybackModel(labelPlayBack: 'speed', speed: PlaybackSpeed.x1),
  PlaybackModel(labelPlayBack: 'fast_reward', iconPlayBack: Icons.fast_rewind),
  PlaybackModel(labelPlayBack: 'fast_forward', iconPlayBack: Icons.fast_forward),
  PlaybackModel(labelPlayBack: 'zoom_in', iconPlayBack: Icons.zoom_in),
  PlaybackModel(labelPlayBack: 'zoom_out', iconPlayBack: Icons.zoom_out),
];
