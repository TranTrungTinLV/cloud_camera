import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/connect_multi_camera_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/disconnect_all_cameras_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/disconnect_multi_camera_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/initialize_multi_camera_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/listen_multi_camera_events_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/start_multi_preview_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/stop_multi_preview_usecase.dart';
import 'package:camera_app/src/features/multi_tracking/domain/usecases/multi_camera/get_camera_video_segmentation_usecase.dart';

class MultiCameraUseCases {
  MultiCameraUseCases({
    required this.initialize,
    required this.connect,
    required this.startPreview,
    required this.stopPreview,
    required this.disconnect,
    required this.disconnectAll,
    required this.listenNativeEvents,
    required this.getCameraVideoSegmentation,
  });

  final InitializeMultiCameraUseCase initialize;
  final ConnectMultiCameraUseCase connect;
  final StartMultiPreviewUseCase startPreview;
  final StopMultiPreviewUseCase stopPreview;
  final DisconnectMultiCameraUseCase disconnect;
  final DisconnectAllCamerasUseCase disconnectAll;
  final ListenMultiCameraEventsUseCase listenNativeEvents;
  final GetCameraVideoSegmentationUseCase getCameraVideoSegmentation;
}
