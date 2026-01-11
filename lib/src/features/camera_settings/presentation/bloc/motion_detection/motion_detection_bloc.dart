import 'package:camera_app/src/features/camera_settings/domain/usecases/motion_detection/get_motion_detection_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/motion_detection/update_motion_detection_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/motion_detection/motion_detection_event.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/motion_detection/motion_detection_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// BLoC quản lý trạng thái cho tính năng phát hiện chuyển động
// Xử lý các sự kiện và cập nhật trạng thái tương ứng
class MotionDetectionBloc extends Bloc<MotionDetectionEvent, MotionDetectionState> {
  // Use case để lấy cài đặt phát hiện chuyển động
  final GetMotionDetectionSettingsUseCase getMotionDetectionSettingsUseCase;

  // Use case để cập nhật cài đặt phát hiện chuyển động
  final UpdateMotionDetectionSettingsUseCase updateMotionDetectionSettingsUseCase;

  MotionDetectionBloc({
    required this.getMotionDetectionSettingsUseCase,
    required this.updateMotionDetectionSettingsUseCase,
  }) : super(MotionDetectionInitial()) {
    // Đăng ký xử lý các sự kiện
    on<FetchMotionDetectionSettingsEvent>(_onFetchSettings);
    on<UpdateMotionDetectionSettingsEvent>(_onUpdateSettings);
  }

  // Xử lý sự kiện lấy cài đặt
  Future<void> _onFetchSettings(FetchMotionDetectionSettingsEvent event, Emitter<MotionDetectionState> emit) async {
    try {
      // Đầu tiên, phát ra trạng thái đang tải
      emit(MotionDetectionLoading());

      // Lấy cài đặt từ thiết bị
      final settings = await getMotionDetectionSettingsUseCase(event.deviceId, event.channelId);

      if (settings.isEmpty) {
        emit(MotionDetectionError(message: 'motion_detection_load_error'));
        return;
      }

      final bool isEnabled = settings['Enable'] ?? false;
      final String sensitivity = settings['Senstive'] ?? 'middle';
      final bool isSupported = settings.containsKey('Enable') && settings.containsKey('Senstive');

      emit(MotionDetectionLoaded(isEnabled: isEnabled, sensitivity: sensitivity, isSupported: isSupported));
    } catch (e) {
      debugPrint('Error fetching motion detection settings: $e');
      emit(MotionDetectionError(message: 'motion_detection_fetch_error'));
    }
  }

  Future<void> _onUpdateSettings(UpdateMotionDetectionSettingsEvent event, Emitter<MotionDetectionState> emit) async {
    try {
      emit(MotionDetectionLoading());

      final success = await updateMotionDetectionSettingsUseCase(
        event.deviceId,
        event.channelId,
        enabled: event.enabled,
        sensitivity: event.sensitivity,
      );

      if (success) {
        emit(MotionDetectionUpdateSuccess(isEnabled: event.enabled, sensitivity: event.sensitivity));
      } else {
        emit(MotionDetectionError(message: 'motion_detection_update_failed'));
      }
    } catch (e) {
      debugPrint('Error updating motion detection settings: $e');
      emit(MotionDetectionError(message: 'motion_detection_update_error'));
    }
  }
}
