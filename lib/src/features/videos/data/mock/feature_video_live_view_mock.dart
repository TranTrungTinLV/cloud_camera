/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/data/mock/feature_video_live_view_mock.dart
///
/// ✅ Mục đích:
/// File này chứa danh sách mô phỏng các chức năng (features) của màn hình
/// xem video trong ứng dụng (Live View, Playback, PTZ).
///
/// ✅ Giải thích các danh sách:
/// - `featureLiveView`: Danh sách đầy đủ các chức năng trong chế độ xem trực tiếp (Live View).
/// - `featuremainLiveView`: Danh sách rút gọn, chỉ hiển thị các chức năng chính trong Live View.
/// - `featuremainPlayBack`: Danh sách các chức năng quan trọng trong chế độ xem lại (Playback).
///
/// ✅ Cấu trúc phần tử:
/// Mỗi phần tử trong danh sách là một `VideoModel` (kế thừa từ `VideoEntity`)
/// chứa thông tin:
///   - `labelTitleKey`: Key để lấy nội dung hiển thị (dùng cho đa ngôn ngữ).
///   - `label`: Tên chức năng nếu không dùng key.
///   - `icons`: Icon chính của chức năng.
///   - `icon2`: Icon phụ (nếu có), ví dụ dùng cho trạng thái đặc biệt như human_tracking.
///   - `isRawGesture`: Có cho phép thao tác gesture đặc biệt hay không.
///
/// 🧩 Những chức năng này được dùng để build UI ở các màn hình:
///   - PTZ screen
///   - View Video screen (Live View / Playback)
///
/// ⚠️ Cảnh báo:
/// - Đây chỉ là mock data — có thể bị ghi đè bởi dữ liệu thật nếu backend cung cấp.
/// - Không tự ý thay đổi nếu không hiểu rõ logic liên quan đến tính năng video.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/tuya_camera/presentation/widgets/dp_code_icon_map.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/features/videos/data/models/video_model.dart';
import 'package:camera_app/src/features/videos/domain/entities/video_entities.dart';
import 'package:flutter/material.dart';
import 'package:iconify_flutter/icons/mdi.dart';

/// 🔹 Danh sách đầy đủ các chức năng được dùng trong chế độ Live View.
/// Mỗi phần tử đại diện cho một tính năng có thể hiển thị trên UI,
/// ví dụ: chụp ảnh, ghi hình, bật mic, theo dõi con người,...
List<VideoEntity> featureLiveView = [
  VideoModel(labelTitleKey: 'capture', icons: Icons.camera_alt_outlined),
  VideoModel(labelTitleKey: 'record', icons: Icons.videocam_rounded),
  VideoModel(labelTitleKey: 'use_microphone', icons: Icons.mic),
  VideoModel(labelTitleKey: 'listen_audio', icons: Icons.volume_up),
  VideoModel(labelTitleKey: 'private', icons: dpCodeToIcon['105']),
  VideoModel(label: "PTZ", icons: Icons.control_camera, isRawGesture: false),
  VideoModel(labelTitleKey: 'customize_ai', icons: Icons.smart_toy),
  VideoModel(icons: dpCodeToIcon['170'], labelTitleKey: 'human_tracking', icon2: Icons.accessibility_new),
  VideoModel(icons: Icons.restore, labelTitleKey: 'playback_view'),
  VideoModel(icons: dpCodeToIcon['159'], labelTitleKey: 'alarm'),
  VideoModel(label: "HD", icons: Icons.hd_outlined),
];

/// 🔹 Danh sách các chức năng chính được ưu tiên hiển thị ở chế độ Live View.
/// Thường là những chức năng người dùng hay dùng nhất để thao tác nhanh.
List<VideoEntity> featuremainLiveView = [
  VideoModel(labelTitleKey: 'capture', icons: Icons.camera_alt_outlined),
  VideoModel(labelTitleKey: 'record', icons: Icons.videocam_rounded),
  VideoModel(labelTitleKey: 'remember_location', icons: Icons.star),
  VideoModel(labelTitleKey: 'use_microphone', icons: Icons.mic),
  VideoModel(labelTitleKey: 'listen_audio', icons: Icons.volume_up),
];

List<VideoEntity> generateFeatureLiveViewFromDps(Map<String, dynamic> dps) {
  final features = <VideoEntity>[];

  // 1. Báo động
  if (dps.containsKey('159')) {
    features.add(
      VideoModel(labelTitleKey: 'alarm', icons: dpCodeToIcon['159'], dpCode: '159', img: "assets/images/live/alarm"),
    );
  }

  // 2. Chuyển động
  if (dps.containsKey('161')) {
    final bool isActive = dps['161'] == true || dps['161'] == 1;
    features.add(
      VideoModel(
        labelTitleKey: "motion_tracking",
        icons: dpCodeToIcon['161'],
        dpCode: '161',
        img: "assets/images/live/motion_tracking",
      ),
    );
  }

  // 3. HD
  features.add(VideoModel(labelTitleKey: "video_resolution", icons: Icons.hd_outlined, img: "assets/images/live/hd"));

  // 5. Riêng tư
  if (dps.containsKey('105')) {
    features.add(
      VideoModel(
        labelTitleKey: 'private',
        icons: dpCodeToIcon['105'],
        dpCode: '105',
        iconify: Mdi.eye_off_outline,
        img: "assets/images/live/private",
      ),
    );
  }

  // 6. Đèn
  if (dps.containsKey('150')) {
    features.add(
      VideoModel(
        labelTitleKey: "floodlight",
        icons: dpCodeToIcon['150'],
        dpCode: DpCodes.turnOnOffLight,
        img: "assets/images/live/light",
      ),
    );
  }

  // 7. curise_mode
  if (dps.containsKey('174')) {
    features.add(
      VideoModel(
        labelTitleKey: "cruise_switch",
        icons: dpCodeToIcon['174'],
        dpCode: DpCodes.cruiseSwitch,
        img: "assets/images/live/cruise_switch",
      ),
    );
  }

  if (dps.containsKey('107')) {
    features.add(
      VideoModel(
        labelTitleKey: 'wdr',
        icons: dpCodeToIcon['107'],
        dpCode: DpCodes.basicWdr,
        img: "assets/images/live/hdr",
      ),
    );
  }

  if (dps.containsKey('149')) {
    features.add(
      VideoModel(
        labelTitleKey: 'wireless_awake',
        icons: dpCodeToIcon['149'],
        dpCode: DpCodes.wirelessAwake,
        img: "assets/images/live/wireless_awake",
      ),
    );
  }

  if (dps.containsKey('103')) {
    features.add(
      VideoModel(
        labelTitleKey: 'basic_flip',
        icons: dpCodeToIcon['103'],
        dpCode: DpCodes.basicFlip,
        img: "assets/images/live/basic_flip",
      ),
    );
  }

  return features;
}
