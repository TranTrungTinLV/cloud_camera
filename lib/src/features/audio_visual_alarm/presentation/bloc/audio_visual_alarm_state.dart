// Lớp trừu tượng cho tất cả các trạng thái liên quan đến báo động âm quang
import 'package:equatable/equatable.dart';

abstract class AudioVisualAlarmState extends Equatable {}

// Trạng thái ban đầu khi chưa tương tác với tính năng
class AudioVisualAlarmInitial extends AudioVisualAlarmState {
  @override
  List<Object?> get props => [];
}

class AudioVisualAlarmLoading extends AudioVisualAlarmState {
  @override
  List<Object?> get props => [];
}

class AudioVisualAlarmLoaded extends AudioVisualAlarmState {
  // Trạng thái bật/tắt tính năng báo động âm thanh
  final bool isAudioEnabled;

  // Trạng thái bật/tắt tính năng báo động đèn nhấp nháy
  final bool isFlashingEnabled;

  // Loại âm thanh báo động (nếu có)
  final String? soundType;

  AudioVisualAlarmLoaded({required this.isAudioEnabled, required this.isFlashingEnabled, this.soundType});

  @override
  List<Object?> get props => [isAudioEnabled, isFlashingEnabled, soundType];
}

class AudioVisualAlarmUpdateSuccess extends AudioVisualAlarmState {
  // Trạng thái bật/tắt tính năng báo động âm thanh sau khi cập nhật
  final bool isAudioEnabled;

  // Trạng thái bật/tắt tính năng báo động đèn nhấp nháy sau khi cập nhật
  final bool isFlashingEnabled;

  // Loại âm thanh báo động sau khi cập nhật
  final String? soundType;

  AudioVisualAlarmUpdateSuccess({required this.isAudioEnabled, required this.isFlashingEnabled, this.soundType});

  @override
  List<Object?> get props => [isAudioEnabled, isFlashingEnabled, soundType];
}

// Trạng thái xảy ra lỗi
class AudioVisualAlarmError extends AudioVisualAlarmState {
  // Thông báo lỗi
  final String message;

  AudioVisualAlarmError({required this.message});

  @override
  List<Object?> get props => [message];
}
