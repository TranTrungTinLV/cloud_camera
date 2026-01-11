// !OPTION SHARING
import 'package:camera_app/src/features/camera_settings/data/models/sharing_model.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/setting_entity.dart';
import 'package:flutter/material.dart';

List<SettingEntity> optionSharing = [
  SharingModel(title: "Xem trực tiếp", icon: Icons.videocam_sharp, titleKey: 'live_view'),
  SharingModel(title: "Xem Playback", icon: Icons.play_arrow, titleKey: 'playback_view'),
  SharingModel(title: "Dùng micro", icon: Icons.mic, titleKey: 'use_microphone'),
  SharingModel(title: "Điều khiển PTZ", icon: Icons.control_camera, titleKey: 'control_ptz'),
  SharingModel(title: "Chụp hình hoặc quay video", icon: Icons.camera_alt, titleKey: 'take_photo_or_video'),
  SharingModel(title: "Tuỳ chỉnh AI", icon: Icons.smart_toy, titleKey: 'customize_ai'),
  SharingModel(title: "Nghe", icon: Icons.spatial_audio_rounded, titleKey: 'listen_audio'),
];

// ! other sharing

List<SettingEntity> otherShare = [
  OtherSharingModel(title: 'qr_code', icon: Icons.qr_code, routes: '/qr_code_device'),
  OtherSharingModel(title: 'copy_link', icon: Icons.share, routes: '/share_link'),
  OtherSharingModel(title: 'share_wechat', icon: Icons.chat_outlined),
];
