import 'package:camera_app/src/features/multi_tracking/domain/entities/multi_camera_init_result.dart';
import 'package:camera_app/src/features/multi_tracking/domain/entities/multi_camera_native_event.dart';
import 'package:camera_app/src/features/multi_tracking/domain/entities/video_split_info.dart';

abstract class MultiCameraRepository {
  Future<MultiCameraInitResult?> initialize(String deviceId);
  Future<bool> connect(String deviceId);
  Future<bool> startPreview(String deviceId);
  Future<bool> stopPreview(String deviceId);
  Future<bool> disconnect(String deviceId);
  Future<bool> disconnectAll();
  Future<Map<String, dynamic>?> getPreviewStatus();
  Future<VideoSegmentationModel?> getCameraVideoSegmentationModel(String deviceId);
  Stream<MultiCameraNativeEvent> observeNativeEvents();
}

