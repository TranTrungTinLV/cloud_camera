import 'package:camera_app/src/features/multi_tracking/domain/entities/multi_camera_native_event.dart';
import 'package:camera_app/src/features/multi_tracking/domain/repositories/multi_camera_repository.dart';

class ListenMultiCameraEventsUseCase {
  ListenMultiCameraEventsUseCase(this._repository);

  final MultiCameraRepository _repository;

  Stream<MultiCameraNativeEvent> call() => _repository.observeNativeEvents();
}
