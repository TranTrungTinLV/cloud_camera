import 'package:camera_app/src/features/camera_settings/domain/usecases/human_detection/get_human_detection_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/human_detection/update_human_detection_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/human_detection/human_detection_event.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/human_detection/human_detection_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// BLoC quản lý trạng thái cho tính năng phát hiện hình người
// Xử lý các sự kiện và cập nhật trạng thái tương ứng
class HumanDetectionBloc extends Bloc<HumanDetectionEvent, HumanDetectionState> {
  // Use case để lấy cài đặt phát hiện hình người
  final GetHumanDetectionSettingsUseCase getHumanDetectionSettingsUseCase;

  // Use case để cập nhật cài đặt phát hiện hình người
  final UpdateHumanDetectionSettingsUseCase updateHumanDetectionSettingsUseCase;

  HumanDetectionBloc({
    required this.getHumanDetectionSettingsUseCase,
    required this.updateHumanDetectionSettingsUseCase,
  }) : super(HumanDetectionInitial()) {
    // Đăng ký xử lý các sự kiện
    on<FetchHumanDetectionSettingsEvent>(_onFetchSettings);
    on<UpdateHumanDetectionSettingsEvent>(_onUpdateSettings);
  }

  // Xử lý sự kiện lấy cài đặt
  Future<void> _onFetchSettings(FetchHumanDetectionSettingsEvent event, Emitter<HumanDetectionState> emit) async {
    try {
      // Đầu tiên, phát ra trạng thái đang tải
      emit(HumanDetectionLoading());

      // Lấy cài đặt từ thiết bị
      final settings = await getHumanDetectionSettingsUseCase(event.deviceId);

      // Kiểm tra nếu không có dữ liệu
      if (settings.isEmpty) {
        emit(HumanDetectionError(message: 'human_detection_load_error'));
        return;
      }

      // Phân tích dữ liệu từ response
      final bool isEnabled = settings['Enable'] ?? false;
      final String sensitivity = settings['Senstive'] ?? 'middle';
      final bool isSupported = settings.containsKey('Enable') && settings.containsKey('Senstive');

      // Cập nhật trạng thái với dữ liệu mới
      emit(HumanDetectionLoaded(isEnabled: isEnabled, sensitivity: sensitivity, isSupported: isSupported));
    } catch (e) {
      debugPrint('Error fetching human detection settings: $e');
      emit(HumanDetectionError(message: 'human_detection_fetch_error'));
    }
  }

  // Xử lý sự kiện cập nhật cài đặt
  Future<void> _onUpdateSettings(UpdateHumanDetectionSettingsEvent event, Emitter<HumanDetectionState> emit) async {
    try {
      emit(HumanDetectionLoading());

      final success = await updateHumanDetectionSettingsUseCase(
        event.deviceId,
        enabled: event.enabled,
        sensitivity: event.sensitivity,
      );

      if (success) {
        emit(HumanDetectionUpdateSuccess(isEnabled: event.enabled, sensitivity: event.sensitivity));
      } else {
        emit(HumanDetectionError(message: 'human_detection_update_failed'));
      }
    } catch (e) {
      debugPrint('Error updating human detection settings: $e');
      emit(HumanDetectionError(message: 'human_detection_update_error'));
    }
  }
}
