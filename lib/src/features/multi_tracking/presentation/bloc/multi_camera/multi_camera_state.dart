part of 'multi_camera_bloc.dart';

/// View mode
enum MultiCameraViewMode { portraitList, landscapeGrid, fullscreen }

/// Multi-camera state
final class MultiCameraState extends Equatable {
  // Data
  final List<TuyaCameraModel> allDevices;
  final List<String> selectedDeviceIds;
  final Map<String, CameraStreamState> cameraStates;
  final Map<String, int> cameraProgress;
  final Map<String, Uint8List> snapshotCache; // 🆕 Cache snapshots khi scroll
  final List<MultiCameraViewItem> activeViewItems; // 🆕 Luợng view thực tế

  // Selection
  final int? selectedCameraIndex;

  // Mode
  final MultiCameraViewMode viewMode;
  final bool isFullscreen;
  final int fullscreenCameraIndex;

  // Controls
  final bool isPtzActive;
  final String resolution;
  final bool showControls; // 🆕 Toggle hiển thị controls

  // Config
  final int maxCamerasSelection;
  final int maxConcurrentPreviews;

  // Error
  final String? errorMessage;
  final String? infoMessage;
  final bool isInitializing;

  const MultiCameraState({
    this.allDevices = const [],
    this.selectedDeviceIds = const [],
    this.cameraStates = const {},
    this.cameraProgress = const {},
    this.snapshotCache = const {},
    this.selectedCameraIndex,
    this.viewMode = MultiCameraViewMode.portraitList,
    this.isFullscreen = false,
    this.fullscreenCameraIndex = 0,
    this.isPtzActive = false,
    this.resolution = '1080P',
    this.showControls = false, // 🆕 Mặc định ẩn controls
    this.maxCamerasSelection = 9,
    this.maxConcurrentPreviews = 4,
    this.errorMessage,
    this.infoMessage,
    this.isInitializing = false,
    this.activeViewItems = const [],
  });

  MultiCameraState copyWith({
    List<TuyaCameraModel>? allDevices,
    List<String>? selectedDeviceIds,
    Map<String, CameraStreamState>? cameraStates,
    Map<String, int>? cameraProgress,
    Map<String, Uint8List>? snapshotCache,
    int? selectedCameraIndex,
    bool clearSelectedCamera = false,
    MultiCameraViewMode? viewMode,
    bool? isFullscreen,
    int? fullscreenCameraIndex,
    bool? isPaused,
    bool? isMuted,
    bool? isRecording,
    bool? isPtzActive,
    String? resolution,
    bool? showControls, // 🆕
    int? maxCamerasSelection,
    int? maxConcurrentPreviews,
    String? errorMessage,
    String? infoMessage,
    bool clearError = false,
    bool clearInfo = false,
    bool? isInitializing,
    List<MultiCameraViewItem>? activeViewItems,
  }) {
    return MultiCameraState(
      allDevices: allDevices ?? this.allDevices,
      selectedDeviceIds: selectedDeviceIds ?? this.selectedDeviceIds,
      cameraStates: cameraStates ?? this.cameraStates,
      cameraProgress: cameraProgress ?? this.cameraProgress,
      snapshotCache: snapshotCache ?? this.snapshotCache,
      selectedCameraIndex: clearSelectedCamera ? null : (selectedCameraIndex ?? this.selectedCameraIndex),
      viewMode: viewMode ?? this.viewMode,
      isFullscreen: isFullscreen ?? this.isFullscreen,
      fullscreenCameraIndex: fullscreenCameraIndex ?? this.fullscreenCameraIndex,
      // isFullscreen: isFullscreen ?? this.isFullscreen,
      // fullscreenCameraIndex: fullscreenCameraIndex ?? this.fullscreenCameraIndex,
      isPtzActive: isPtzActive ?? this.isPtzActive,
      resolution: resolution ?? this.resolution,
      showControls: showControls ?? this.showControls, // 🆕
      maxCamerasSelection: maxCamerasSelection ?? this.maxCamerasSelection,
      maxConcurrentPreviews: maxConcurrentPreviews ?? this.maxConcurrentPreviews,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
      isInitializing: isInitializing ?? this.isInitializing,
      activeViewItems: activeViewItems ?? this.activeViewItems,
    );
  }

  /// Helper getters
  bool get hasDevices => allDevices.isNotEmpty;
  bool get hasSelection => selectedDeviceIds.isNotEmpty;
  int get selectedCount => selectedDeviceIds.length;
  bool get canAddMore => selectedCount < maxCamerasSelection;

  TuyaCameraModel? get selectedCamera {
    if (selectedCameraIndex == null || selectedCameraIndex! >= activeViewItems.length) {
      return null;
    }
    final deviceId = activeViewItems[selectedCameraIndex!].deviceId;
    return allDevices.firstWhere((d) => d.devId == deviceId);
  }

  List<TuyaCameraModel> get selectedCameras {
    return selectedDeviceIds.map((id) => allDevices.firstWhere((d) => d.devId == id)).toList();
  }

  @override
  List<Object?> get props => [
    allDevices,
    selectedDeviceIds,
    cameraStates,
    cameraProgress,
    snapshotCache,
    selectedCameraIndex,
    viewMode,
    isFullscreen,
    fullscreenCameraIndex,
    isPtzActive,
    resolution,
    showControls, // 🆕
    maxCamerasSelection,
    maxConcurrentPreviews,
    errorMessage,
    infoMessage,
    isInitializing,
    activeViewItems,
  ];
}
