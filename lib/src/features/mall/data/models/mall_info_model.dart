import 'package:camera_app/src/features/mall/domain/entities/mall_info_entity.dart';

/// Model for mall information from platform channel
class MallInfoModel extends MallInfoEntity {
  const MallInfoModel({required super.enableMall, super.mallURL});

  factory MallInfoModel.fromMap(Map<String, dynamic> map) {
    return MallInfoModel(enableMall: map['enableMall'] as bool? ?? false, mallURL: map['mallURL'] as String?);
  }

  Map<String, dynamic> toMap() {
    return {'enableMall': enableMall, if (mallURL != null) 'mallURL': mallURL};
  }
}
