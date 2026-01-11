/// -------------------------------------------------------------------------
/// 📁 File: multi_camera_bloc.dart
///
/// ✅ State Management cho Multi-Camera theo Clean Architecture
/// - Tách biệt business logic khỏi UI
/// - Immutable state
/// - Event-driven architecture
/// - O(1) state updates với proper memoization
/// -------------------------------------------------------------------------
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:camera_app/src/core/utils/shared_preferences.dart' as prefs;
import 'package:camera_app/src/features/multi_tracking/domain/entities/multi_camera_native_event.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/multi_camera_usecases.dart';
import 'package:camera_app/src/features/multi_tracking/presentation/widgets/multi_camera/multi_camera.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/features/videos/domain/entities/camera_stream_state.dart';
import 'package:camera_app/src/features/videos/presentation/services/orientation_service.dart';
import 'package:camera_app/src/features/multi_tracking/domain/entities/multi_camera_view_item.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'multi_camera_event.dart';
part 'multi_camera_state.dart';

class MultiCameraBloc extends Bloc<MultiCameraEvent, MultiCameraState> {
  MultiCameraBloc({required MultiCameraUseCases useCases}) : _useCases = useCases, super(const MultiCameraState()) {
    on<InitializeMultiCameraEvent>(_onInitialize);
    on<SelectCamerasEvent>(_onSelectCameras);
    on<SelectCameraEvent>(_onSelectCamera);
    on<ToggleFullscreenEvent>(_onToggleFullscreen);
    on<CameraControlActionEvent>(_onControlAction);
    on<ChangeResolutionEvent>(_onChangeResolution);
    on<UpdateCameraStateEvent>(_onUpdateCameraState);
    on<HandleNativeEventEvent>(_onHandleNativeEvent);
    on<CacheSnapshotEvent>(_onCacheSnapshot);
    on<CameraVisibilityChangedEvent>(_onCameraVisibilityChanged);
    on<RetryCameraEvent>(_onRetryCamera);

    _setupEventListeners();
  }

  final MultiCameraUseCases _useCases;
  StreamSubscription<MultiCameraNativeEvent>? _nativeSubscription;

  void _setupEventListeners() {
    _nativeSubscription = _useCases.listenNativeEvents().listen(
      (event) {
        // ignore: avoid_print
        print('📥 [MultiCameraBloc] Received event: ${event.type} for ${event.deviceId}');
        add(HandleNativeEventEvent(event));
      },
      onError: (error) {
        // ignore: avoid_print
        print('❌ [MultiCameraBloc] Native stream error: $error');
      },
    );
    // ignore: avoid_print
    print('🎧 [MultiCameraBloc] Event listener setup complete');
  }

  // ==========================================================================
  // Event Handlers
  // ==========================================================================

  Future<void> _onInitialize(InitializeMultiCameraEvent event, Emitter<MultiCameraState> emit) async {
    // 🆕 Load saved camera selection from storage
    final savedIds = await _loadSelectedCameraIds();

    List<String> selectedIds;
    if (savedIds.isNotEmpty) {
      // Validate saved IDs exist in current device list
      selectedIds = savedIds.where((id) => event.devices.any((d) => d.devId == id)).toList();
    } else {
      // Default: select online cameras
      final onlineCameras = event.devices.where((d) => d.isOnline).toList();
      selectedIds =
          (onlineCameras.isNotEmpty ? onlineCameras : event.devices)
              .take(event.maxSelection)
              .map((d) => d.devId)
              .toList();
    }

    final cameraStates = <String, CameraStreamState>{};
    for (final device in event.devices) {
      cameraStates[device.devId] = device.isOnline ? CameraStreamState.idle : CameraStreamState.offline;
    }
    emit(
      state.copyWith(
        allDevices: event.devices,
        selectedDeviceIds: selectedIds,
        cameraStates: cameraStates,
        maxCamerasSelection: event.maxSelection,
        cameraProgress: {},
        isInitializing: true,
        clearError: true,
        clearInfo: true,
      ),
    );

    // 🆕 Expand selected devices into view items (handling multi-lens)
    final activeViewItems = <MultiCameraViewItem>[];
    for (final id in selectedIds) {
      final device = event.devices.firstWhere((d) => d.devId == id);

      // Fetch segmentation info to see if it's multi-lens
      final segmentation = await _useCases.getCameraVideoSegmentation(id);
      if (segmentation != null && segmentation.supported && segmentation.totalSplitNum > 1) {
        // Multi-lens: Create item for each lens
        for (final split in segmentation.splitInfo) {
          activeViewItems.add(MultiCameraViewItem(
            deviceId: id,
            lensIndex: split.index,
            lensType: split.type,
            lensName: '${device.name} (Lens ${split.index})',
          ));
        }
      } else {
        // Single lens
        activeViewItems.add(MultiCameraViewItem(
          deviceId: id,
          lensIndex: 0,
          lensName: device.name,
        ));
      }
    }

    emit(
      state.copyWith(
        activeViewItems: activeViewItems,
        isInitializing: false,
        infoMessage: 'Cameras ready - native handles all',
      ),
    );
  }

  Future<void> _onSelectCameras(SelectCamerasEvent event, Emitter<MultiCameraState> emit) async {
    // Validate selection count
    if (event.deviceIds.length > state.maxCamerasSelection) {
      emit(state.copyWith(errorMessage: 'multi_camera_max_selection'));
      return;
    }

    final newStates = Map<String, CameraStreamState>.from(state.cameraStates);
    final newProgress = Map<String, int>.from(state.cameraProgress);

    // 🆕 Save selected camera IDs to storage
    await _saveSelectedCameraIds(event.deviceIds);

    // 🆕 Expand selected devices into view items (handling multi-lens)
    final activeViewItems = <MultiCameraViewItem>[];
    for (final id in event.deviceIds) {
      final device = state.allDevices.firstWhere((d) => d.devId == id);

      // Fetch segmentation info
      final segmentation = await _useCases.getCameraVideoSegmentation(id);
      if (segmentation != null && segmentation.supported && segmentation.totalSplitNum > 1) {
        for (final split in segmentation.splitInfo) {
          activeViewItems.add(MultiCameraViewItem(
            deviceId: id,
            lensIndex: split.index,
            lensType: split.type,
            lensName: '${device.name} (Lens ${split.index})',
          ));
        }
      } else {
        activeViewItems.add(MultiCameraViewItem(
          deviceId: id,
          lensIndex: 0,
          lensName: device.name,
        ));
      }
    }

    emit(
      state.copyWith(
        selectedDeviceIds: event.deviceIds,
        activeViewItems: activeViewItems,
        cameraStates: newStates,
        cameraProgress: newProgress,
        clearSelectedCamera: true,
        clearError: true,
        clearInfo: true,
      ),
    );
  }

  Future<void> _onSelectCamera(SelectCameraEvent event, Emitter<MultiCameraState> emit) async {
    // 🆕 Toggle controls: Nếu click vào camera đang chọn → toggle controls
    final isSameCamera = state.selectedCameraIndex == event.index;
    final newShowControlsValue = isSameCamera ? !state.showControls : true;

    print(
      '🎯 [SelectCamera] event.index: ${event.index}, currentIndex: ${state.selectedCameraIndex}, isSameCamera: $isSameCamera, showControls: ${state.showControls} → $newShowControlsValue',
    );

    emit(
      state.copyWith(
        selectedCameraIndex: event.index,
        isPtzActive: false, // Reset PTZ khi chọn camera khác
        showControls: newShowControlsValue, // 🆕 Toggle or show
      ),
    );
  }

  Future<void> _onToggleFullscreen(ToggleFullscreenEvent event, Emitter<MultiCameraState> emit) async {
    if (event.enable) {
      // 🔧 Lock to landscape mode when entering fullscreen
      OrientationService.instance.lockLandscape();

      final index = event.cameraIndex ?? state.selectedCameraIndex ?? 0;
      emit(
        state.copyWith(
          isFullscreen: true,
          fullscreenCameraIndex: index,
          selectedCameraIndex: index,
          viewMode: MultiCameraViewMode.fullscreen,
        ),
      );
    } else {
      // 🔧 Reset orientation when exiting fullscreen
      OrientationService.instance.resetOrientation();

      emit(
        state.copyWith(
          isFullscreen: false,
          isPtzActive: false,
          viewMode: MultiCameraViewMode.portraitList, // Will be adjusted by orientation
        ),
      );
    }
  }

  Future<void> _onControlAction(CameraControlActionEvent event, Emitter<MultiCameraState> emit) async {
    if (event.action == MultiCameraAction.ptz) {
      emit(state.copyWith(isPtzActive: !state.isPtzActive));
    }
  }

  Future<void> _onChangeResolution(ChangeResolutionEvent event, Emitter<MultiCameraState> emit) async {
    emit(state.copyWith(resolution: event.resolution));
  }

  Future<void> _onUpdateCameraState(UpdateCameraStateEvent event, Emitter<MultiCameraState> emit) async {
    final newStates = Map<String, CameraStreamState>.from(state.cameraStates);
    final oldState = newStates[event.deviceId];
    newStates[event.deviceId] = event.state;

    final newProgress = Map<String, int>.from(state.cameraProgress);
    if (event.progress != null) {
      newProgress[event.deviceId] = event.progress!;
    }

    // ignore: avoid_print
    print('📊 [MultiCameraBloc] Camera ${event.deviceId} state: $oldState → ${event.state}');

    emit(state.copyWith(cameraStates: newStates, cameraProgress: newProgress));
  }

  Future<void> _onHandleNativeEvent(HandleNativeEventEvent event, Emitter<MultiCameraState> emit) async {
    final deviceId = event.event.deviceId;
    // ignore: avoid_print
    print('🔄 [MultiCameraBloc] Handling event: ${event.event.type} for $deviceId');

    switch (event.event.type) {
      case MultiCameraNativeEventType.connected:
        // ignore: avoid_print
        add(UpdateCameraStateEvent(deviceId: deviceId, state: CameraStreamState.connecting, progress: 10));
        break;
      case MultiCameraNativeEventType.loadingProgress:
        add(
          UpdateCameraStateEvent(
            deviceId: deviceId,
            state: event.event.stateOverride ?? CameraStreamState.loading,
            progress: event.event.progress,
          ),
        );
        break;
      case MultiCameraNativeEventType.previewStarted:
        // ignore: avoid_print
        print('🎬 [MultiCameraBloc] Setting $deviceId to STREAMING state');
        add(UpdateCameraStateEvent(deviceId: deviceId, state: CameraStreamState.streaming, progress: 100));
        emit(state.copyWith(clearError: true, clearInfo: true));
        break;
      case MultiCameraNativeEventType.previewStopped:
      case MultiCameraNativeEventType.disconnected:
        add(UpdateCameraStateEvent(deviceId: deviceId, state: CameraStreamState.idle, progress: 0));
        break;
      case MultiCameraNativeEventType.error:
        emit(state.copyWith(errorMessage: 'multi_camera_error'));
        add(UpdateCameraStateEvent(deviceId: deviceId, state: CameraStreamState.error));
        break;
      case MultiCameraNativeEventType.resolutionChanged:
        emit(state.copyWith(infoMessage: 'Camera $deviceId: ${event.event.width}x${event.event.height}'));
        break;
      case MultiCameraNativeEventType.limitReached:
        emit(state.copyWith(errorMessage: 'multi_camera_limit_reached'));
        break;

      // ✅ Control events - không ảnh hưởng đến CameraStreamState
      case MultiCameraNativeEventType.talkStarted:
      case MultiCameraNativeEventType.talkStopped:
      case MultiCameraNativeEventType.recordingStarted:
      case MultiCameraNativeEventType.recordingStopped:
      case MultiCameraNativeEventType.thumbnailSaved:
      case MultiCameraNativeEventType.ignored:
        // Các event này chỉ để thông báo, không thay đổi stream state
        // ignore: avoid_print
        print('ℹ️ [MultiCameraBloc] Control event: ${event.event.type} for $deviceId');
        break;
    }
  }

  Future<void> _onCacheSnapshot(CacheSnapshotEvent event, Emitter<MultiCameraState> emit) async {
    final newCache = Map<String, Uint8List>.from(state.snapshotCache);
    newCache[event.deviceId] = event.snapshot;

    // Limit cache size to prevent memory issues (keep last 10 snapshots)
    if (newCache.length > 10) {
      final oldestKey = newCache.keys.first;
      newCache.remove(oldestKey);
    }

    emit(state.copyWith(snapshotCache: newCache));
    // ignore: avoid_print
    print('📸 [MultiCameraBloc] Cached snapshot for ${event.deviceId} (${event.snapshot.length} bytes)');
  }

  Future<void> _onCameraVisibilityChanged(CameraVisibilityChangedEvent event, Emitter<MultiCameraState> emit) async {
    final deviceId = event.deviceId;
    final isVisible = event.isVisible;
    final currentState = state.cameraStates[deviceId] ?? CameraStreamState.idle;

    // ignore: avoid_print
    print('👁️ [MultiCameraBloc] Camera $deviceId visibility: $isVisible (state: $currentState)');

    if (currentState == CameraStreamState.offline) return;

    if (isVisible) {
      // Visible > 70% → start preview nếu đang idle (NOT error - use retry for that)
      if (currentState == CameraStreamState.idle) {
        // ignore: avoid_print
        print('▶️ [MultiCameraBloc] Starting preview for $deviceId');
        add(UpdateCameraStateEvent(deviceId: deviceId, state: CameraStreamState.connecting));
        await _useCases.startPreview(deviceId);
      }
    } else {
      // Visible < 70% (invisible > 30%) → stop preview nếu đang streaming
      if (currentState == CameraStreamState.streaming || currentState == CameraStreamState.loading) {
        // ignore: avoid_print
        print('⏸️ [MultiCameraBloc] Stopping preview for $deviceId');
        await _useCases.stopPreview(deviceId);
        add(UpdateCameraStateEvent(deviceId: deviceId, state: CameraStreamState.idle));
      }
    }
  }

  Future<void> _onRetryCamera(RetryCameraEvent event, Emitter<MultiCameraState> emit) async {
    final deviceId = event.deviceId;
    final currentState = state.cameraStates[deviceId] ?? CameraStreamState.idle;

    if (currentState == CameraStreamState.offline) return;

    // ignore: avoid_print
    print('🔄 [MultiCameraBloc] Retry camera $deviceId - reconnecting P2P first');
    add(UpdateCameraStateEvent(deviceId: deviceId, state: CameraStreamState.connecting, progress: 5));

    try {
      // Step 1: Reconnect P2P (this initiates connection, but it's async)
      final requestSent = await _useCases.connect(deviceId);
      if (!requestSent) {
        // ignore: avoid_print
        print('❌ [MultiCameraBloc] P2P connect request failed for $deviceId');
        add(UpdateCameraStateEvent(deviceId: deviceId, state: CameraStreamState.error));
        emit(state.copyWith(errorMessage: 'Camera $deviceId: P2P connection failed'));
        return;
      }

      // ignore: avoid_print
      print('⏳ [MultiCameraBloc] P2P connect request sent for $deviceId, waiting for connected event...');
      // Note: Don't call startPreview here - it will be called automatically when
      // native broadcasts "connected" event → _onHandleNativeEvent → cameraDidConnected
      // Native side will auto-start preview when videoView is attached and connection established

      // Set timeout - if no connected event received in 15s, mark as error
      Future.delayed(const Duration(seconds: 15), () {
        final currentCameraState = state.cameraStates[deviceId];
        if (currentCameraState == CameraStreamState.connecting) {
          // ignore: avoid_print
          print('⏰ [MultiCameraBloc] Retry timeout for $deviceId');
          add(UpdateCameraStateEvent(deviceId: deviceId, state: CameraStreamState.error));
        }
      });
    } catch (e) {
      // ignore: avoid_print
      print('❌ [MultiCameraBloc] Retry failed for $deviceId: $e');
      add(UpdateCameraStateEvent(deviceId: deviceId, state: CameraStreamState.error));
    }
  }

  @override
  Future<void> close() async {
    _nativeSubscription?.cancel();

    await _useCases.disconnectAll();

    return super.close();
  }

  // ==========================================================================
  // 🆕 Storage Helpers
  // ==========================================================================

  static const _kSelectedCamerasKey = 'multi_camera_selected_devices';

  Future<void> _saveSelectedCameraIds(List<String> deviceIds) async {
    try {
      final json = jsonEncode(deviceIds);
      await prefs.setItem(_kSelectedCamerasKey, json);
      // ignore: avoid_print
      print('💾 [MultiCameraBloc] Saved ${deviceIds.length} camera IDs to storage');
    } catch (e) {
      // ignore: avoid_print
      print('❌ [MultiCameraBloc] Failed to save camera selection: $e');
    }
  }

  Future<List<String>> _loadSelectedCameraIds() async {
    try {
      final json = await prefs.getItem(_kSelectedCamerasKey);
      if (json == null || json.isEmpty) return [];

      final list = jsonDecode(json) as List;
      final ids = list.cast<String>();
      // ignore: avoid_print
      print('📂 [MultiCameraBloc] Loaded ${ids.length} camera IDs from storage');
      return ids;
    } catch (e) {
      // ignore: avoid_print
      print('❌ [MultiCameraBloc] Failed to load camera selection: $e');
      return [];
    }
  }
}
