import 'package:camera_app/src/features/videos/domain/entities/video_entities.dart';

class TuyaMessage {
  final String id;
  final int msgType;
  final String msgTypeContent;
  final String msgCode;
  final String msgContent;
  final String msgSrcId;
  final String actionURL;
  final String icon;
  DitectionEnum? ditection;
  final String attachPics;
  final List<String> attachVideos;
  final List<String> attachAudios;
  final int alarmType;
  final String? homeId;
  final String? homeName;
  final bool hasNotRead;
  final bool isExpirePics;
  final bool isExpireVideos;
  final String encryptKey;
  final String extendParams;
  final int imageRotate;
  final int time; // epoch ms
  final String dateTime;
  final String devId;
  final String devName;
  final String deviceName;
  final String devIcon;
  final int roomId;
  final String roomName;
  final String title; // Kotlin đã build sẵn: "$devName ${msgContent}"
  final bool? isEncryption; // Có cần giải mã ảnh đính kèm không
  TuyaMessage({
    required this.id,
    required this.msgType,
    required this.msgTypeContent,
    required this.msgCode,
    required this.msgContent,
    required this.deviceName,
    required this.msgSrcId,
    required this.actionURL,
    required this.icon,
    required this.attachPics,
    required this.attachVideos,
    required this.attachAudios,
    required this.alarmType,
    this.homeId,
    this.homeName,
    required this.hasNotRead,
    required this.isExpirePics,
    required this.isExpireVideos,
    required this.encryptKey,
    required this.extendParams,
    required this.imageRotate,
    required this.time,
    required this.dateTime,
    this.devId = '',
    this.devName = '',
    this.devIcon = '',
    this.roomId = 0,
    this.roomName = '',
    this.title = '',
    this.ditection,
    this.isEncryption = false,
  });

  factory TuyaMessage.fromMap(Map<String, dynamic> m) {
    int toInt(dynamic v) {
      if (v is int) return v;
      if (v is double) return v.toInt();
      return int.tryParse(v?.toString() ?? '0') ?? 0;
    }

    return TuyaMessage(
      // core
      id: (m['id'] ?? '').toString(),

      msgType: toInt(m['msgType']),
      msgTypeContent: (m['msgTypeContent'] ?? '').toString(),
      msgCode: (m['msgCode'] ?? '').toString(),
      msgContent: (m['msgContent'] ?? '').toString(),
      msgSrcId: (m['msgSrcId'] ?? '').toString(),
      actionURL: (m['actionURL'] ?? '').toString(),
      icon: (m['icon'] ?? '').toString(),
      attachPics: (m['attachPics'] ?? '').toString(),
      attachVideos: (m['attachVideos'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      attachAudios: (m['attachAudios'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      alarmType: toInt(m['alarmType']),
      homeId: (m['homeId'] ?? '').toString(), // luôn String
      homeName: (m['homeName'] ?? '').toString(),
      hasNotRead: m['hasNotRead'] == true,
      isExpirePics: m['isExpirePics'] == true,
      isExpireVideos: m['isExpireVideos'] == true,
      encryptKey: (m['encryptKey'] ?? '').toString(),
      extendParams: (m['extendParams'] ?? '').toString(),
      imageRotate: toInt(m['imageRotate']),
      time: toInt(m['time']),
      dateTime: (m['dateTime'] ?? '').toString(),
      ditection: m['ditection'],
      // new
      devId: (m['devId'] ?? '').toString(),
      devName: (m['devName'] ?? '').toString(),
      deviceName: (m['deviceName'] ?? '').toString(),
      devIcon: (m['devIcon'] ?? '').toString(),
      roomId: toInt(m['roomId']),
      roomName: (m['roomName'] ?? '').toString(),
      title: (m['title'] ?? '').toString(),
      isEncryption: m['isEncryption'] == true,
    );
  }

  String get displayTitle {
    if (title.isNotEmpty) return title;
    if (devName.isNotEmpty && msgContent.isNotEmpty) return "$devName $msgContent";
    return msgContent.isNotEmpty ? msgContent : msgTypeContent;
  }

  /// Copy object
  TuyaMessage copyWith({
    String? id,
    int? msgType,
    String? msgTypeContent,
    String? msgCode,
    String? msgContent,
    String? msgSrcId,
    String? actionURL,
    String? icon,
    String? attachPics,
    List<String>? attachVideos,
    List<String>? attachAudios,
    int? alarmType,
    String? homeId,
    String? homeName,
    bool? hasNotRead,
    bool? isExpirePics,
    bool? isExpireVideos,
    String? encryptKey,
    String? extendParams,
    int? imageRotate,
    int? time,
    String? deviceName,
    String? dateTime,
    String? devId,
    String? devName,
    String? devIcon,
    int? roomId,
    String? roomName,
    String? title,
    DitectionEnum? ditection,
    bool? isEncryption,
  }) {
    return TuyaMessage(
      id: id ?? this.id,
      deviceName: deviceName ?? this.deviceName,
      msgType: msgType ?? this.msgType,
      msgTypeContent: msgTypeContent ?? this.msgTypeContent,
      msgCode: msgCode ?? this.msgCode,
      msgContent: msgContent ?? this.msgContent,
      msgSrcId: msgSrcId ?? this.msgSrcId,
      actionURL: actionURL ?? this.actionURL,
      icon: icon ?? this.icon,
      attachPics: attachPics ?? this.attachPics,
      attachVideos: attachVideos ?? this.attachVideos,
      attachAudios: attachAudios ?? this.attachAudios,
      alarmType: alarmType ?? this.alarmType,
      homeId: homeId ?? this.homeId,
      homeName: homeName ?? this.homeName,
      hasNotRead: hasNotRead ?? this.hasNotRead,
      isExpirePics: isExpirePics ?? this.isExpirePics,
      isExpireVideos: isExpireVideos ?? this.isExpireVideos,
      encryptKey: encryptKey ?? this.encryptKey,
      extendParams: extendParams ?? this.extendParams,
      imageRotate: imageRotate ?? this.imageRotate,
      time: time ?? this.time,
      dateTime: dateTime ?? this.dateTime,
      devId: devId ?? this.devId,
      devName: devName ?? this.devName,
      devIcon: devIcon ?? this.devIcon,
      roomId: roomId ?? this.roomId,
      roomName: roomName ?? this.roomName,
      title: title ?? this.title,
      ditection: ditection ?? this.ditection,
      isEncryption: isEncryption ?? this.isEncryption,
    );
  }

  // Helpers for UI/Clean use
  String? get firstAttachPicUrl {
    final value = attachPics;
    if (value.isEmpty) return null;
    if (value.startsWith('[') && value.endsWith(']')) {
      final trimmed = value.substring(1, value.length - 1);
      final parts = trimmed.split(',');
      if (parts.isEmpty) return null;
      return parts.first.trim();
    }
    return value.trim();
  }

  bool get requiresDecryption => isEncryption == true;
}
