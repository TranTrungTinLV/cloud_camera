import 'package:camera_app/src/features/audio_visual_alarm/domain/usecases/get_audio_visual_alarm_settings_usecase.dart';
import 'package:camera_app/src/features/audio_visual_alarm/domain/usecases/update_audio_visual_alarm_settings_usecase.dart';
import 'package:camera_app/src/features/audio_visual_alarm/presentation/bloc/audio_visual_alarm_event.dart';
import 'package:camera_app/src/features/audio_visual_alarm/presentation/bloc/audio_visual_alarm_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Bloc xử lý logic nghiệp vụ cho tính năng báo động âm quang
class AudioVisualAlarmBloc extends Bloc<AudioVisualAlarmEvent, AudioVisualAlarmState> {
  final GetAudioVisualAlarmSettingsUseCase getAudioVisualAlarmSettingsUseCase;
  final UpdateAudioVisualAlarmSettingsUseCase updateAudioVisualAlarmSettingsUseCase;

  AudioVisualAlarmBloc({
    required this.getAudioVisualAlarmSettingsUseCase,
    required this.updateAudioVisualAlarmSettingsUseCase,
  }) : super(AudioVisualAlarmInitial()) {
    // Đăng ký xử lý sự kiện lấy cài đặt
    on<FetchAudioVisualAlarmSettingsEvent>(_onFetchSettings);
    // Đăng ký xử lý sự kiện cập nhật cài đặt
    on<UpdateAudioVisualAlarmSettingsEvent>(_onUpdateSettings);
  }

  // Xử lý sự kiện lấy cài đặt báo động âm quang
  Future<void> _onFetchSettings(FetchAudioVisualAlarmSettingsEvent event, Emitter<AudioVisualAlarmState> emit) async {
    try {
      // Báo hiệu đang tải dữ liệu
      emit(AudioVisualAlarmLoading());

      // Gọi use case để lấy cài đặt từ thiết bị
      final settings = await getAudioVisualAlarmSettingsUseCase(event.deviceId);

      // Báo hiệu đã tải xong dữ liệu thành công
      emit(
        AudioVisualAlarmLoaded(
          isAudioEnabled: settings['isAudioEnabled'] as bool,
          isFlashingEnabled: settings['isFlashingEnabled'] as bool,
          soundType: settings['soundType'] as String?,
        ),
      );
    } catch (e) {
      debugPrint('Error fetching audio visual alarm settings: $e');
      emit(AudioVisualAlarmError(message: 'audio_visual_alarm_fetch_error'));
    }
  }

  Future<void> _onUpdateSettings(UpdateAudioVisualAlarmSettingsEvent event, Emitter<AudioVisualAlarmState> emit) async {
    try {
      emit(AudioVisualAlarmLoading());

      final success = await updateAudioVisualAlarmSettingsUseCase(
        event.deviceId,
        isAudioEnabled: event.isAudioEnabled,
        isFlashingEnabled: event.isFlashingEnabled,
        soundType: event.soundType,
      );

      if (success) {
        emit(
          AudioVisualAlarmLoaded(
            isAudioEnabled: event.isAudioEnabled,
            isFlashingEnabled: event.isFlashingEnabled,
            soundType: event.soundType,
          ),
        );
      } else {
        emit(AudioVisualAlarmError(message: 'audio_visual_alarm_update_failed'));
      }
    } catch (e) {
      debugPrint('Error updating audio visual alarm settings: $e');
      emit(AudioVisualAlarmError(message: 'audio_visual_alarm_update_error'));
    }
  }
}
