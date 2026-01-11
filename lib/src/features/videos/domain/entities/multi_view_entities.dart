/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/videos/domain/entities/multi_view_entities.dart
///
/// ✅ Mục đích:
/// Định nghĩa các entities cho multi-view video streaming
///
/// ✅ Entities:
/// - MultiViewLayoutMode: Layout mode (PIP, Vertical Split)
/// - VideoStreamPosition: Position info cho PIP mode
/// - MultiViewState: State cho multi-view
/// -------------------------------------------------------------------------
library;

import 'package:equatable/equatable.dart';

/// Layout mode cho multi-view
enum MultiViewLayoutMode {
  /// Picture-in-Picture: Video phụ nằm trong video chính, có thể kéo
  pip,

  /// Vertical Split: 2 videos hiển thị đều nhau theo chiều dọc
  verticalSplit,
}

/// Position cho PIP widget
enum PipPosition {
  topLeft,
  topRight,
  bottomLeft,
  bottomRight,
}

extension PipPositionExtension on PipPosition {
  /// Convert position to offset (0.0 - 1.0)
  Offset toOffset() {
    switch (this) {
      case PipPosition.topLeft:
        return const Offset(0.05, 0.05);
      case PipPosition.topRight:
        return const Offset(0.95, 0.05);
      case PipPosition.bottomLeft:
        return const Offset(0.05, 0.95);
      case PipPosition.bottomRight:
        return const Offset(0.95, 0.95);
    }
  }

  /// Get closest position from offset
  static PipPosition fromOffset(Offset offset) {
    final isLeft = offset.dx < 0.5;
    final isTop = offset.dy < 0.5;

    if (isTop) {
      return isLeft ? PipPosition.topLeft : PipPosition.topRight;
    } else {
      return isLeft ? PipPosition.bottomLeft : PipPosition.bottomRight;
    }
  }
}

/// State cho multi-view video streaming
class MultiViewState extends Equatable {
  /// Có đang ở multi-view mode không
  final bool isEnabled;

  /// Layout mode hiện tại
  final MultiViewLayoutMode layoutMode;

  /// Index của camera chính (0 hoặc 1)
  final int primaryCameraIndex;

  /// Index của camera phụ (0 hoặc 1)
  final int secondaryCameraIndex;

  /// Position của PIP widget (chỉ dùng khi layoutMode = pip)
  final PipPosition pipPosition;

  /// Camera có support multi-view không
  final bool isSupported;

  const MultiViewState({
    this.isEnabled = false,
    this.layoutMode = MultiViewLayoutMode.pip,
    this.primaryCameraIndex = 0,
    this.secondaryCameraIndex = 1,
    this.pipPosition = PipPosition.bottomRight,
    this.isSupported = false,
  });

  MultiViewState copyWith({
    bool? isEnabled,
    MultiViewLayoutMode? layoutMode,
    int? primaryCameraIndex,
    int? secondaryCameraIndex,
    PipPosition? pipPosition,
    bool? isSupported,
  }) {
    return MultiViewState(
      isEnabled: isEnabled ?? this.isEnabled,
      layoutMode: layoutMode ?? this.layoutMode,
      primaryCameraIndex: primaryCameraIndex ?? this.primaryCameraIndex,
      secondaryCameraIndex: secondaryCameraIndex ?? this.secondaryCameraIndex,
      pipPosition: pipPosition ?? this.pipPosition,
      isSupported: isSupported ?? this.isSupported,
    );
  }

  @override
  List<Object?> get props => [
    isEnabled,
    layoutMode,
    primaryCameraIndex,
    secondaryCameraIndex,
    pipPosition,
    isSupported,
  ];
}

class Offset {
  final double dx;
  final double dy;

  const Offset(this.dx, this.dy);
}
