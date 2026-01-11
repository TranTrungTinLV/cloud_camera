import 'package:equatable/equatable.dart';

/// Represents a single camera lens/split in a multi-lens device
class CameraSplitInfo extends Equatable {
  const CameraSplitInfo({
    required this.index,
    required this.type,
    this.resPos,
  });

  /// Camera ID (1, 2, 3, etc.)
  final int index;

  /// Type of video stream:
  /// -1: Single channel stream
  /// 0: All channels
  /// 1: PTZ camera
  /// 2: Bullet camera
  final int type;

  /// Coordinates [[x, y, width, height], ...]
  final List<List<int>>? resPos;

  factory CameraSplitInfo.fromMap(Map<String, dynamic> map) {
    final resPosRaw = map['resPos'];
    List<List<int>>? resPos;
    if (resPosRaw is List) {
      resPos = resPosRaw.map((item) {
        if (item is List) {
          return item.map((e) => (e as num).toInt()).toList();
        }
        return <int>[];
      }).toList();
    }

    return CameraSplitInfo(
      index: (map['index'] as num?)?.toInt() ?? 0,
      type: (map['type'] as num?)?.toInt() ?? -1,
      resPos: resPos,
    );
  }

  /// Returns true if this is a PTZ camera
  bool get isPTZ => type == 1;

  /// Returns true if this is a bullet camera
  bool get isBullet => type == 2;

  @override
  List<Object?> get props => [index, type, resPos];
}

/// Represents alignment info for multi-lens layout
class AlignInfo extends Equatable {
  const AlignInfo({
    this.alignType,
    this.alignGroup,
    this.localizerGroup,
  });

  /// Video window alignment:
  /// 20: Two windows up and down (dual-lens)
  /// 21: Two windows side by side (dual-lens)
  /// 31: One top, two side by side below (three-lens)
  /// 32: Two side by side top, one below (three-lens)
  final int? alignType;

  /// Order of cameras, e.g. [[1, 3], [2]] means:
  /// - Row 1: cameras 1 and 3 side by side
  /// - Row 2: camera 2
  final List<dynamic>? alignGroup;

  /// Position with specific localizers
  final List<int>? localizerGroup;

  factory AlignInfo.fromMap(Map<String, dynamic> map) {
    return AlignInfo(
      alignType: (map['alignType'] as num?)?.toInt(),
      alignGroup: map['alignGroup'] as List<dynamic>?,
      localizerGroup: (map['localizerGroup'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
    );
  }

  @override
  List<Object?> get props => [alignType, alignGroup, localizerGroup];
}

/// Complete video segmentation model for multi-lens devices
class VideoSegmentationModel extends Equatable {
  const VideoSegmentationModel({
    required this.deviceId,
    required this.supported,
    required this.totalSplitNum,
    required this.splitInfo,
    this.alignInfo,
  });

  final String deviceId;
  final bool supported;
  final int totalSplitNum;
  final List<CameraSplitInfo> splitInfo;
  final AlignInfo? alignInfo;

  factory VideoSegmentationModel.fromMap(Map<String, dynamic> map) {
    final splitInfoRaw = map['splitInfo'] as List<dynamic>? ?? [];
    final splitInfoList = splitInfoRaw.map((item) {
      return CameraSplitInfo.fromMap(item as Map<String, dynamic>);
    }).toList();

    AlignInfo? alignInfo;
    if (map['alignInfo'] != null) {
      alignInfo = AlignInfo.fromMap(map['alignInfo'] as Map<String, dynamic>);
    }

    return VideoSegmentationModel(
      deviceId: map['deviceId'] as String? ?? '',
      supported: map['supported'] == true,
      totalSplitNum: (map['totalSplitNum'] as num?)?.toInt() ?? splitInfoList.length,
      splitInfo: splitInfoList,
      alignInfo: alignInfo,
    );
  }

  factory VideoSegmentationModel.notSupported(String deviceId) {
    return VideoSegmentationModel(
      deviceId: deviceId,
      supported: false,
      totalSplitNum: 0,
      splitInfo: [],
    );
  }

  /// Returns true if this is a dual-lens device
  bool get isDualLens => totalSplitNum == 2;

  /// Returns true if this is a triple-lens device
  bool get isTripleLens => totalSplitNum >= 3;

  @override
  List<Object?> get props => [deviceId, supported, totalSplitNum, splitInfo, alignInfo];
}
