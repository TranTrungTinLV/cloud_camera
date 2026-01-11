import 'package:camera_app/generated/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Utility functions for message codes and icons
class MessageCodeUtils {
  /// Get Vietnamese label from message code

  static String viLabelFromMsgCode(String? code, String fallback, BuildContext context) {
    final localization = S.of(context)!;
    switch ((code ?? '').toLowerCase()) {
      case 'ipc_motion':
        return localization.motion_detection;
      case 'ipc_human':
        return localization.person_detection;
      case 'ipc_bang':
        return localization.sound_detection;
      case 'ipc_doorbell':
        return localization.ipc_doorbell;
      case 'ipc_dev_link':
        return localization.ipc_dev_link;
      case 'ipc_passby':
        return localization.ipc_passby;
      case 'ipc_linger':
        return localization.ipc_linger;
      case 'ipc_leave_msg':
        return localization.ipc_leave_msg;
      case 'ipc_connected':
        return localization.ipc_connected;
      case 'ipc_unconnected':
        return localization.ipc_unconnected;
      case 'ipc_refuse':
        return localization.ipc_refuse;
      case 'ipc_cat':
        return localization.ipc_cat;
      case 'ipc_car':
        return localization.ipc_car;
      case 'ipc_baby_cry':
        return localization.ipc_baby_cry;
      case 'ipc_antibreak':
        return localization.ipc_antibreak;
      case 'ipc_low_battery':
        return localization.ipc_low_battery;
      case 'login_msg_center':
        return localization.system_notification;
      case 'ACCEPT_DEVICE_SHARE_MSG_FROM':
        return localization.accept_device_share_msg_from;
      case 'SHARER_REMOVE_DEVICE_SHARE_MSG_FROM':
        return localization.sharer_remove_device_msg_from;
      default:
        return fallback; // ví dụ: msgTypeContent / msgTitle
    }
  }

  /// Get icon widget from message code
  static Widget getIcon(String code) {
    if (code.contains("ipc_motion")) return SvgPicture.asset('assets/images/icons/move.svg');
    if (code.contains("ACCEPT_DEVICE_SHARE_MSG_FROM")) return Icon(Icons.share, color: Colors.amber);
    if (code.contains("SHARER_REMOVE_DEVICE_SHARE_MSG_FROM")) return Icon(Icons.stop_screen_share, color: Colors.red);
    if (code.contains("DEVICE_USER_DELETE_MSG_V2")) return Icon(Icons.close, color: Colors.red);
    if (code.contains("ipc_human")) return SvgPicture.asset('assets/images/icons/human_detection.svg');
    if (code.contains("ipc_bang")) return SvgPicture.asset('assets/images/icons/sound_detection.svg', width: 45.sp);
    if (code.contains("ipc_doorbell")) return Icon(Icons.doorbell, color: Colors.blue);
    if (code.contains("ipc_dev_link")) return Icon(Icons.link, color: Colors.green);
    if (code.contains("ipc_passby")) return Icon(Icons.directions_walk, color: Colors.orange);
    if (code.contains("ipc_linger")) return Icon(Icons.person_pin_circle, color: Colors.red);
    if (code.contains("ipc_leave_msg")) return Icon(Icons.voicemail, color: Colors.purple);
    if (code.contains("ipc_connected")) return Icon(Icons.call, color: Colors.green);
    if (code.contains("ipc_unconnected")) return Icon(Icons.call_missed, color: Colors.red);
    if (code.contains("ipc_refuse")) return Icon(Icons.call_end, color: Colors.red);
    if (code.contains("ipc_cat")) return Icon(Icons.pets, color: Colors.brown);
    if (code.contains("ipc_car")) return Icon(Icons.directions_car, color: Colors.blue);
    if (code.contains("ipc_baby_cry")) return Icon(Icons.child_friendly, color: Colors.pink);
    if (code.contains("ipc_antibreak")) return Icon(Icons.security, color: Colors.red);
    if (code.contains("ipc_low_battery")) return Icon(Icons.battery_alert, color: Colors.orange);
    if (code.contains("login_msg_center")) return SvgPicture.asset('assets/images/icons/emoji_bell.svg');
    return Icon(Icons.help);
  }

  /// Determine if a message is a device alert
  static bool isDeviceAlert(String msgCode) {
    const deviceAlerts = {
      'ipc_motion',
      'ipc_doorbell',
      'ipc_dev_link',
      'ipc_passby',
      'ipc_linger',
      'ipc_leave_msg',
      'ipc_connected',
      'ipc_unconnected',
      'ipc_refuse',
      'ipc_human',
      'ipc_cat',
      'ipc_car',
      'ipc_baby_cry',
      'ipc_bang',
      'ipc_antibreak',
      'ipc_low_battery',
    };
    return deviceAlerts.contains(msgCode.toLowerCase());
  }

  /// Determine if a message is a system alert
  static bool isSystemAlert(String msgCode) {
    const systemAlerts = {'login_msg_center', 'system_notification', 'app_update', 'maintenance'};
    return systemAlerts.contains(msgCode.toLowerCase());
  }
}

/// Enum for alert types
enum AlertType { device, system }
