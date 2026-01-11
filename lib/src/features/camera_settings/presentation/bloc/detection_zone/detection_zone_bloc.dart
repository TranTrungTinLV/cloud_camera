import 'package:camera_app/src/features/camera_settings/domain/usecases/detection_zone/get_detection_zone_config_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/detection_zone/update_detection_zone_config_usecase.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/detection_zone/detection_zone_event.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/detection_zone/detection_zone_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// BLoC quản lý trạng thái cho tính năng phát hiện khu vực
class DetectionZoneBloc extends Bloc<DetectionZoneEvent, DetectionZoneState> {
  // Use case để lấy cấu hình khu vực phát hiện
  final GetDetectionZoneConfigUseCase getDetectionZoneConfigUseCase;

  // Use case để cập nhật cấu hình khu vực phát hiện
  final UpdateDetectionZoneConfigUseCase updateDetectionZoneConfigUseCase;

  DetectionZoneBloc({required this.getDetectionZoneConfigUseCase, required this.updateDetectionZoneConfigUseCase})
    : super(DetectionZoneInitial()) {
    // Đăng ký xử lý các sự kiện
    on<FetchDetectionZoneEvent>(_onFetchDetectionZone);
    on<UpdateDetectionZoneEvent>(_onUpdateDetectionZone);
    on<ClearDetectionZoneEvent>(_onClearDetectionZone);
  }

  // Xử lý sự kiện lấy cấu hình khu vực phát hiện
  Future<void> _onFetchDetectionZone(FetchDetectionZoneEvent event, Emitter<DetectionZoneState> emit) async {
    try {
      // Đầu tiên, phát ra trạng thái đang tải
      emit(DetectionZoneLoading());

      // Lấy cấu hình từ thiết bị
      final points = await getDetectionZoneConfigUseCase.getPoints(event.deviceId, event.channelId);

      final config = await getDetectionZoneConfigUseCase(event.deviceId, event.channelId);

      if (points.isEmpty && config.zones.isEmpty) {
        emit(DetectionZoneError(message: 'detection_zone_load_error'));
        return;
      }

      emit(
        DetectionZoneLoaded(
          points: points,
          enabled: config.enabled,
          sensitivity: config.sensitivity,
          isSupported: true,
        ),
      );
    } catch (e) {
      debugPrint('Error fetching detection zone config: $e');
      emit(DetectionZoneError(message: 'detection_zone_fetch_error'));
    }
  }

  Future<void> _onUpdateDetectionZone(UpdateDetectionZoneEvent event, Emitter<DetectionZoneState> emit) async {
    try {
      emit(DetectionZoneLoading());

      final success = await updateDetectionZoneConfigUseCase.updatePoints(
        event.deviceId,
        event.channelId,
        event.points,
        enabled: event.enabled,
        sensitivity: event.sensitivity,
      );

      if (success) {
        emit(DetectionZoneUpdateSuccess(points: event.points, enabled: event.enabled, sensitivity: event.sensitivity));
      } else {
        emit(DetectionZoneError(message: 'detection_zone_update_failed'));
      }
    } catch (e) {
      debugPrint('Error updating detection zone: $e');
      emit(DetectionZoneError(message: 'detection_zone_update_error'));
    }
  }

  Future<void> _onClearDetectionZone(ClearDetectionZoneEvent event, Emitter<DetectionZoneState> emit) async {
    try {
      emit(DetectionZoneLoading());

      final success = await updateDetectionZoneConfigUseCase.updatePoints(
        event.deviceId,
        event.channelId,
        event.defaultPoints,
        enabled: event.enabled,
        sensitivity: event.sensitivity,
      );

      if (success) {
        emit(
          DetectionZoneUpdateSuccess(
            points: event.defaultPoints,
            enabled: event.enabled,
            sensitivity: event.sensitivity,
          ),
        );
      } else {
        emit(DetectionZoneError(message: 'detection_zone_clear_failed'));
      }
    } catch (e) {
      debugPrint('Error clearing detection zone: $e');
      emit(DetectionZoneError(message: 'detection_zone_clear_error'));
    }
  }
}
