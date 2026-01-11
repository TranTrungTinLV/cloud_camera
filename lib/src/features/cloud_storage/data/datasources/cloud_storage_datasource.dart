import 'dart:async';

import 'package:camera_app/src/features/cloud_storage/data/models/cloud_storage_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// DataSource để giao tiếp với Native Platform qua Method Channel & Event Channel
abstract class CloudStorageDataSource {
  /// Mở trang mua Cloud Storage
  Future<CloudStorageResultModel> openPurchasePage(CloudStorageModel request);

  /// Lắng nghe các event từ Cloud Storage
  Stream<CloudStorageEventModel> get eventStream;

  /// Dispose các stream và resource
  void dispose();
}

/// Implementation của CloudStorageDataSource sử dụng Platform Channels
class CloudStorageDataSourceImpl implements CloudStorageDataSource {
  static const MethodChannel _methodChannel = MethodChannel('tuya_cloud_storage');
  static const EventChannel _eventChannel = EventChannel('tuya_cloud_storage_event');

  StreamSubscription? _eventSubscription;
  final StreamController<CloudStorageEventModel> _eventController = StreamController.broadcast();

  CloudStorageDataSourceImpl() {
    _initializeEventListener();
  }

  /// Khởi tạo listener cho Event Channel
  void _initializeEventListener() {
    _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
      (event) {
        if (event is Map) {
          try {
            final eventModel = CloudStorageEventModel.fromMap(Map<String, dynamic>.from(event));
            _eventController.add(eventModel);
          } catch (e) {
            _eventController.addError('Failed to parse event: $e');
          }
        }
      },
      onError: (error) {
        _eventController.addError('EventChannel error: $error');
      },
    );
  }

  @override
  Future<CloudStorageResultModel> openPurchasePage(CloudStorageModel request) async {
    debugPrint('Invoking openPurchasePage with request: ${request.toMap()}');
    try {
      final result = await _methodChannel.invokeMethod('openPurchasePage', request.toMap());

      if (result is Map) {
        return CloudStorageResultModel.fromMap(Map<String, dynamic>.from(result));
      }

      // Nếu không có result (iOS có thể không trả về gì)
      return const CloudStorageResultModel(success: true, message: 'Purchase page opened successfully');
    } on PlatformException catch (e) {
      return CloudStorageResultModel(success: false, error: 'PlatformException: ${e.message ?? e.code}');
    } catch (e) {
      return CloudStorageResultModel(success: false, error: 'Unexpected error: $e');
    }
  }

  @override
  Stream<CloudStorageEventModel> get eventStream => _eventController.stream;

  @override
  void dispose() {
    _eventSubscription?.cancel();
    _eventController.close();
  }
}
