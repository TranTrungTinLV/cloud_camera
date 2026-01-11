/// message_helpers.dart
/// Helper functions và utilities cho message/alert system
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Format timestamp thành HH:MM:SS
String formatWhen(int timestamp, String fallbackDateTime) {
  DateTime? dt;
  if (timestamp != 0) {
    final millis = (timestamp < 1000000000000) ? timestamp * 1000 : timestamp;
    dt = DateTime.fromMillisecondsSinceEpoch(millis);
  }
  if (dt == null || dt.millisecondsSinceEpoch == 0) {
    return fallbackDateTime.isNotEmpty ? fallbackDateTime : '';
  }
  return "${_two(dt.hour)}:${_two(dt.minute)}:${_two(dt.second)}";
}

/// Lấy URL ảnh đầu tiên từ chuỗi CSV hoặc URL đơn
String? firstPic(String? csvOrUrl) {
  final s = (csvOrUrl ?? '').trim();
  if (s.isEmpty) return null;
  final parts = s.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  return parts.isEmpty ? null : parts.first;
}

String _two(int n) => n.toString().padLeft(2, '0');

/// Convert message code sang label tiếng Việt
String viLabelFromMsgCode(String? code, String fallback, BuildContext context) {
  final localization = S.of(context)!;
  switch ((code ?? '').toLowerCase()) {
    case 'ipc_motion':
      return localization.motion_detection;
    case 'ipc_human':
      return localization.person_detection;
    case 'ipc_bang':
      return localization.sound_detection;
    case 'login_msg_center':
      return localization.system_notification;
    case 'accept_device_share_msg_from':
      return localization.accept_device_share_msg_from;
    case 'sharer_remove_device_msg_from':
      return localization.sharer_remove_device_msg_from;
    default:
      return fallback;
  }
}

/// Get icon widget từ message code
Widget getIcon(String code) {
  if (code.contains("ipc_motion")) {
    return SvgPicture.asset('assets/images/icons/move.svg');
  }
  if (code.contains("ipc_human")) {
    return SvgPicture.asset('assets/images/icons/human_detection.svg');
  }
  if (code.contains("ipc_bang")) {
    return SvgPicture.asset('assets/images/icons/sound_detection.svg', width: 45.sp);
  }
  if (code.contains("login_msg_center")) {
    return SvgPicture.asset('assets/images/icons/emoji_bell.svg');
  }
  return const Icon(Icons.help);
}

/// Extension để kiểm tra string rỗng
extension StringExtension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
