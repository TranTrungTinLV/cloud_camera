import 'package:camera_app/src/features/camera_settings/domain/usecases/detection_time/get_detection_time_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/detection_time/update_detection_time_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/detection_time/detection_time_event.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/detection_time/detection_time_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// BLoC quản lý trạng thái và logic cho màn hình cấu hình thời gian phát hiện
class DetectionTimeBloc extends Bloc<DetectionTimeEvent, DetectionTimeState> {
  final GetDetectionTimeSettingsUseCase _getSettingsUseCase;
  final UpdateDetectionTimeSettingsUseCase _updateSettingsUseCase;

  // Lưu trữ tạm thời các cài đặt trước khi lưu
  Map<String, dynamic> _currentSettings = {};
  String? _deviceId;

  DetectionTimeBloc({
    required GetDetectionTimeSettingsUseCase getSettingsUseCase,
    required UpdateDetectionTimeSettingsUseCase updateSettingsUseCase,
  }) : _getSettingsUseCase = getSettingsUseCase,
       _updateSettingsUseCase = updateSettingsUseCase,
       super(const DetectionTimeState()) {
    on<DetectionTimeLoaded>(_onDetectionTimeLoaded);
    on<EveningModeToggled>(_onEveningModeToggled);
    on<DayTimeModeToggled>(_onDayTimeModeToggled);
    on<CustomTimeUpdated>(_onCustomTimeUpdated);
    on<DetectionTimeSettingsSaved>(_onDetectionTimeSettingsSaved);
  }

  // Xử lý sự kiện tải cài đặt thời gian phát hiện
  void _onDetectionTimeLoaded(DetectionTimeLoaded event, Emitter<DetectionTimeState> emit) async {
    emit(state.copyWith(status: DetectionTimeStatus.loading));

    try {
      _deviceId = event.deviceId;
      final settings = await _getSettingsUseCase(event.deviceId);
      _currentSettings = Map<String, dynamic>.from(settings);

      emit(state.copyWith(status: DetectionTimeStatus.success, settings: settings));
    } catch (e) {
      emit(
        state.copyWith(status: DetectionTimeStatus.failure, errorMessage: 'detection_time_load_error'),
      );
    }
  }

  // Xử lý sự kiện bật/tắt chế độ ban đêm
  void _onEveningModeToggled(EveningModeToggled event, Emitter<DetectionTimeState> emit) {
    final updatedSettings = Map<String, dynamic>.from(_currentSettings);

    if (updatedSettings.containsKey('eveningMode')) {
      updatedSettings['eveningMode'] = {...updatedSettings['eveningMode'], 'enabled': event.enabled};
    } else {
      updatedSettings['eveningMode'] = {
        'enabled': event.enabled,
        'startTime': '20:00',
        'endTime': '08:00',
        'days': ['everyday'],
      };
    }

    // Nếu bật chế độ ban đêm, tắt các chế độ khác
    if (event.enabled) {
      if (updatedSettings.containsKey('dayTimeMode')) {
        updatedSettings['dayTimeMode'] = {...updatedSettings['dayTimeMode'], 'enabled': false};
      }

      if (updatedSettings.containsKey('customMode')) {
        updatedSettings['customMode'] = {...updatedSettings['customMode'], 'enabled': false};
      }
    }

    _currentSettings = updatedSettings;
    emit(state.copyWith(settings: updatedSettings));
  }

  // Xử lý sự kiện bật/tắt chế độ ban ngày
  void _onDayTimeModeToggled(DayTimeModeToggled event, Emitter<DetectionTimeState> emit) {
    final updatedSettings = Map<String, dynamic>.from(_currentSettings);

    if (updatedSettings.containsKey('dayTimeMode')) {
      updatedSettings['dayTimeMode'] = {...updatedSettings['dayTimeMode'], 'enabled': event.enabled};
    } else {
      updatedSettings['dayTimeMode'] = {
        'enabled': event.enabled,
        'startTime': '08:00',
        'endTime': '20:00',
        'days': ['everyday'],
      };
    }

    // Nếu bật chế độ ban ngày, tắt các chế độ khác
    if (event.enabled) {
      if (updatedSettings.containsKey('eveningMode')) {
        updatedSettings['eveningMode'] = {...updatedSettings['eveningMode'], 'enabled': false};
      }

      if (updatedSettings.containsKey('customMode')) {
        updatedSettings['customMode'] = {...updatedSettings['customMode'], 'enabled': false};
      }
    }

    _currentSettings = updatedSettings;
    emit(state.copyWith(settings: updatedSettings));
  }

  // Xử lý sự kiện cập nhật cài đặt thời gian tùy chỉnh
  void _onCustomTimeUpdated(CustomTimeUpdated event, Emitter<DetectionTimeState> emit) {
    final updatedSettings = Map<String, dynamic>.from(_currentSettings);

    // Luôn bật chế độ tùy chỉnh khi người dùng chọn tùy chỉnh,
    // ngay cả khi danh sách ngày rỗng (sẽ mặc định là "everyday")
    final bool enabled = true;

    // Sử dụng mặc định "everyday" nếu không có ngày nào được chọn
    final selectedDays = event.selectedDays.isEmpty ? ['everyday'] : event.selectedDays;

    // Định dạng thời gian
    final startTimeStr =
        '${event.startTime.hour.toString().padLeft(2, '0')}:${event.startTime.minute.toString().padLeft(2, '0')}';
    final endTimeStr =
        '${event.endTime.hour.toString().padLeft(2, '0')}:${event.endTime.minute.toString().padLeft(2, '0')}';

    updatedSettings['customMode'] = {
      'enabled': enabled,
      'startTime': startTimeStr,
      'endTime': endTimeStr,
      'days': selectedDays,
    };

    // Tắt các chế độ khác khi bật chế độ tùy chỉnh
    if (enabled) {
      if (updatedSettings.containsKey('eveningMode')) {
        updatedSettings['eveningMode'] = {...updatedSettings['eveningMode'], 'enabled': false};
      }

      if (updatedSettings.containsKey('dayTimeMode')) {
        updatedSettings['dayTimeMode'] = {...updatedSettings['dayTimeMode'], 'enabled': false};
      }
    }

    _currentSettings = updatedSettings;
    emit(state.copyWith(settings: updatedSettings));
  }

  void _onDetectionTimeSettingsSaved(DetectionTimeSettingsSaved event, Emitter<DetectionTimeState> emit) async {
    if (_deviceId == null) {
      emit(state.copyWith(status: DetectionTimeStatus.failure, errorMessage: 'detection_time_no_device'));
      return;
    }

    emit(state.copyWith(isSaving: true));

    try {
      final deviceId = event.deviceId.isNotEmpty ? event.deviceId : _deviceId!;

      final result = await _updateSettingsUseCase(
        deviceId,
        eveningModeEnabled: state.isEveningModeEnabled,
        dayTimeModeEnabled: state.isDayTimeModeEnabled,
        customTimeSettings: state.customTimeSettings,
      );

      if (result) {
        emit(state.copyWith(status: DetectionTimeStatus.success, isSaving: false));
      } else {
        emit(
          state.copyWith(
            status: DetectionTimeStatus.failure,
            errorMessage: 'detection_time_save_error',
            isSaving: false,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: DetectionTimeStatus.failure,
          errorMessage: 'detection_time_error',
          isSaving: false,
        ),
      );
    }
  }
}
