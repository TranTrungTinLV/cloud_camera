import 'package:bloc/bloc.dart';
import 'package:camera_app/src/features/camera_settings/data/mock/mode_activity_mock.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/frame_config_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/frame_rate_repository.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/frame_config/set_frame_usecase.dart';

part 'frame_rate_event.dart';
part 'frame_rate_state.dart';

class FrameRateBloc extends Bloc<FrameRateEvent, FrameRateState> {
  final SetFrameRateUseCase setUseCase;
  final FrameRateRepository repository;
  bool _wasFromCustom = false;

  FrameRateBloc(this.setUseCase, this.repository) : super(FrameRateInitial()) {
    on<SelectFrameMode>((event, emit) async {
      emit(FrameRateLoading());

      final roundedFps = double.parse(event.config.frameRate.toStringAsFixed(2));

      // ✅ Force index = 2 nếu là từ "Chế độ tuỳ chỉnh"
      final bool isCustom = event.isFromCustom;
      final int index =
          isCustom
              ? 2
              : modeActivity.indexWhere((mode) => mode.frame != null && (mode.frame! - roundedFps).abs() < 0.01);

      _wasFromCustom = isCustom;

      try {
        await setUseCase(event.config);
        emit(FrameRateLoaded(roundedFps, index, config: event.config, isCustom: isCustom));
      } catch (_) {
        emit(FrameRateError("Failed to update mode"));
      }
    });

    on<LoadFrameRate>((event, emit) async {
      emit(FrameRateLoading());
      try {
        final fps = await repository.getCurrentFrameRate(event.deviceId, event.channel);
        final roundedFps = double.parse(fps.toStringAsFixed(2));

        final isCustom = _wasFromCustom || isCustomFps(roundedFps);
        final index =
            isCustom
                ? 2
                : modeActivity.indexWhere((mode) => mode.frame != null && (mode.frame! - roundedFps).abs() < 0.01);

        emit(
          FrameRateLoaded(
            roundedFps,
            index,
            config: FrameRateConfig(frameRate: roundedFps, deviceId: event.deviceId, channel: event.channel),
            isCustom: isCustom,
          ),
        );
      } catch (_) {
        emit(FrameRateError("Failed to load frame rate"));
      }
    });
  }
}

bool isCustomFps(double fps) {
  return !modeActivity.any((mode) => mode.frame != null && (mode.frame! - fps).abs() < 0.01);
}
