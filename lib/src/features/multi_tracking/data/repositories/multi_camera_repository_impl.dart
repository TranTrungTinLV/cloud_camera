import 'package:camera_app/src/features/multi_tracking/data/datasources/multi_camera_native_data_source.dart';
import 'package:camera_app/src/features/multi_tracking/domain/entities/multi_camera_init_result.dart';
import 'package:camera_app/src/features/multi_tracking/domain/entities/multi_camera_native_event.dart';
import 'package:camera_app/src/features/multi_tracking/domain/repositories/multi_camera_repository.dart';
import 'package:camera_app/src/features/multi_tracking/domain/entities/video_split_info.dart';

class MultiCameraRepositoryImpl implements MultiCameraRepository {
  MultiCameraRepositoryImpl(this._nativeDataSource);

  final MultiCameraNativeDataSource _nativeDataSource;

  @override
  Future<MultiCameraInitResult?> initialize(String deviceId) async {
    final response = await _nativeDataSource.initializeMultiCamera(deviceId);
    if (response == null) return null;

    return MultiCameraInitResult.fromMap(response);
  }

  @override
  Future<bool> connect(String deviceId) {
    return _nativeDataSource.connect(deviceId);
  }

  @override
  Future<bool> startPreview(String deviceId) {
    return _nativeDataSource.startPreview(deviceId);
  }

  @override
  Future<bool> stopPreview(String deviceId) {
    return _nativeDataSource.stopPreview(deviceId);
  }

  @override
  Future<bool> disconnect(String deviceId) {
    return _nativeDataSource.disconnect(deviceId);
  }

  @override
  Future<bool> disconnectAll() {
    return _nativeDataSource.disconnectAll();
  }

  @override
  Stream<MultiCameraNativeEvent> observeNativeEvents() {
    return _nativeDataSource.listenNativeEvents().map(MultiCameraNativeEvent.fromMap);
  }

  @override
  Future<Map<String, dynamic>?> getPreviewStatus() {
    return _nativeDataSource.getPreviewStatus();
  }

  @override
  Future<VideoSegmentationModel?> getCameraVideoSegmentationModel(String deviceId) async {
    final response = await _nativeDataSource.getCameraVideoSegmentationModel(deviceId);
    if (response == null) return null;
    return VideoSegmentationModel.fromMap(response);
  }
}

