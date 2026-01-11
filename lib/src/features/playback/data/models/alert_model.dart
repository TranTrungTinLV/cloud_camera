// import 'package:camera_app/src/features/playback/domain/entities/alert_events_entity.dart';

// class AlertEventModel extends AlertEventEntity {
//   AlertEventModel({
//     required super.id,
//     required super.timestamp,
//     super.image,
//     super.video,
//     super.audios,
//     required super.msgSrcId,
//     required super.msgType,
//     required super.msgTypeContent,
//     required super.msgCode,
//     required super.msgContent,
//     required super.actionURL,
//     required super.icon,
//     super.dateTime,
//   });

//   factory AlertEventModel.fromMap(Map<String, dynamic> map) {
//     final id = map['id'] ?? map['msgId'] ?? '';
//     final timestamp = (map['time'] as int?) ?? 0;
//     final msgSrcId = map['msgSrcId'] ?? '';

//     final imageRaw = map['attachPics'];
//     String? image;
//     if (imageRaw is List && imageRaw.isNotEmpty && imageRaw.first is String) {
//       image = imageRaw.first;
//     } else if (imageRaw is String) {
//       image = imageRaw;
//     }

//     final videoRaw = map['attachVideos'];
//     String? video;
//     if (videoRaw is List && videoRaw.isNotEmpty && videoRaw.first is String) {
//       video = videoRaw.first;
//     } else if (videoRaw is String) {
//       video = videoRaw;
//     }

//     final audioRaw = map['attachAudios'];
//     List<String> audios = [];
//     if (audioRaw is List) {
//       audios = audioRaw.cast<String>();
//     }

//     return AlertEventModel(
//       id: id,
//       timestamp: timestamp,
//       image: image,
//       video: video,
//       audios: audios,
//       msgSrcId: msgSrcId,
//       msgType: map['msgType'] ?? 0,
//       msgTypeContent: map['msgTypeContent'] ?? '',
//       msgCode: map['msgCode'] ?? '',
//       msgContent: map['msgContent'] ?? '',
//       actionURL: map['actionURL'] ?? '',
//       icon: map['icon'] ?? '',
//       dateTime: map['dateTime'],
//     );
//   }
// }
