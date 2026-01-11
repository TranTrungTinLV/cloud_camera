import 'package:camera_app/src/features/alert_message/domain/entities/message_entity.dart';
import 'package:flutter/material.dart';

enum DitectionEnum {
  motion, // ipc_motion
  doorbell, // ipc_doorbell
  deviceLink, // ipc_dev_link
  passby, // ipc_passby
  linger, // ipc_linger
  leaveMsg, // ipc_leave_msg
  connected, // ipc_connected
  unconnected, // ipc_unconnected
  refuse, // ipc_refuse
  human, // ipc_human
  pet, // ipc_cat
  car, // ipc_car
  babyCry, // ipc_baby_cry
  abnormalSound, // ipc_bang
  tamper, // ipc_antibreak
  lowBattery, // ipc_low_battery
  unknown,
}

DitectionEnum parseDetection(TuyaMessage m) {
  switch (m.msgCode) {
    case 'ipc_motion':
      return DitectionEnum.motion;
    case 'ipc_doorbell':
      return DitectionEnum.doorbell;
    case 'ipc_dev_link':
      return DitectionEnum.deviceLink;
    case 'ipc_passby':
      return DitectionEnum.passby;
    case 'ipc_linger':
      return DitectionEnum.linger;
    case 'ipc_leave_msg':
      return DitectionEnum.leaveMsg;
    case 'ipc_connected':
      return DitectionEnum.connected;
    case 'ipc_unconnected':
      return DitectionEnum.unconnected;
    case 'ipc_refuse':
      return DitectionEnum.refuse;
    case 'ipc_human':
      return DitectionEnum.human;
    case 'ipc_cat':
      return DitectionEnum.pet;
    case 'ipc_car':
      return DitectionEnum.car;
    case 'ipc_baby_cry':
      return DitectionEnum.babyCry;
    case 'ipc_bang':
      return DitectionEnum.abnormalSound;
    case 'ipc_antibreak':
      return DitectionEnum.tamper;
    case 'ipc_low_battery':
      return DitectionEnum.lowBattery;
    default:
      return DitectionEnum.unknown;
  }
}

/// Icon theo loại detection
IconData iconForDetection(DitectionEnum e) {
  switch (e) {
    case DitectionEnum.motion:
      return Icons.directions_run;
    case DitectionEnum.abnormalSound:
      return Icons.volume_up;
    case DitectionEnum.babyCry:
      return Icons.baby_changing_station;
    case DitectionEnum.human:
      return Icons.person_search;
    case DitectionEnum.pet:
      return Icons.pets;
    case DitectionEnum.car:
      return Icons.directions_car_filled;
    case DitectionEnum.tamper:
      return Icons.security;
    case DitectionEnum.lowBattery:
      return Icons.battery_alert;
    case DitectionEnum.doorbell:
      return Icons.doorbell;
    case DitectionEnum.connected:
      return Icons.call;
    case DitectionEnum.unconnected:
      return Icons.call_missed;
    case DitectionEnum.refuse:
      return Icons.call_end;
    case DitectionEnum.deviceLink:
      return Icons.link;
    case DitectionEnum.passby:
      return Icons.transfer_within_a_station;
    case DitectionEnum.linger:
      return Icons.timer;
    case DitectionEnum.leaveMsg:
      return Icons.message;
    case DitectionEnum.unknown:
      return Icons.notifications;
  }
}

Color colorForDetection(DitectionEnum e, BuildContext context) {
  switch (e) {
    case DitectionEnum.motion:
      return Theme.of(context).colorScheme.secondary; // AppTheme.lightSecondaryColor
    case DitectionEnum.abnormalSound:
      return const Color(0xFF6C7A89); // AppTheme.lightSecondButtonColor (đổi đúng code của bạn nếu có)
    case DitectionEnum.babyCry:
      return Colors.pinkAccent;
    case DitectionEnum.human:
      return Colors.orange;
    case DitectionEnum.pet:
      return Colors.teal;
    case DitectionEnum.car:
      return Colors.indigo;
    case DitectionEnum.tamper:
      return Colors.redAccent;
    case DitectionEnum.lowBattery:
      return Colors.amber;
    case DitectionEnum.doorbell:
    case DitectionEnum.connected:
    case DitectionEnum.unconnected:
    case DitectionEnum.refuse:
    case DitectionEnum.deviceLink:
    case DitectionEnum.passby:
    case DitectionEnum.linger:
    case DitectionEnum.leaveMsg:
      return Colors.blueGrey;
    case DitectionEnum.unknown:
      return Colors.green; // fallback như code cũ
  }
}

class VideoEntity {
  String? id;
  IconData? icon2;
  String? dpCode;
  String? iconify;
  String? labelTitleKey;
  String? startTime;
  
  String? endTime;
  Widget? widget;
  String? fileName;
  String? img;
  String? type;
  bool? isRawGesture;
  String? title;
  DitectionEnum? ditection;
  String? time;
  String? capacity;
  String? label;
  IconData? icons;
  VideoEntity({
    this.dpCode,
    this.labelTitleKey,
    this.label,
    this.icons,
    this.icon2,
    this.title,
    this.ditection,
    this.time,
    this.capacity,
    this.type,
    this.endTime,
    this.fileName,
    this.startTime,
    this.widget,
    this.isRawGesture,
    this.iconify,
    this.img,
    this.id,
  });
}
