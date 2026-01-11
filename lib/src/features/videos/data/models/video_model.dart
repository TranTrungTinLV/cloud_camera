import 'package:camera_app/src/features/videos/domain/entities/video_entities.dart';

class VideoModel extends VideoEntity {
  final bool isActive;

  VideoModel({
    super.labelTitleKey,
    super.dpCode,
    super.icons,
    super.widget,
    super.label,
    super.isRawGesture,
    super.icon2,
    super.iconify,
    super.img,
    this.isActive = false,
  });

  VideoModel copyWith({bool? isActive}) {
    return VideoModel(
      labelTitleKey: labelTitleKey,
      label: label,
      icons: icons,
      iconify: iconify,
      icon2: icon2,
      dpCode: dpCode,
      isRawGesture: isRawGesture,
      img: img,
      widget: widget,
      isActive: isActive ?? this.isActive,
    );
  }
}
