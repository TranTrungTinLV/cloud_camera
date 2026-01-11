/// -------------------------------------------------------------------------
/// 📁 File: multi_camera_native_data_source.dart
///
/// ✅ Bridge layer giữa Flutter và native multi-camera plugin.
/// - Ẩn chi tiết MethodChannel/EventChannel khỏi các tầng cao hơn
/// - Trả về dữ liệu dạng Map<String, dynamic> để Repository chuyển đổi
/// - Phơi bày stream broadcast cho các sự kiện native
/// -------------------------------------------------------------------------
library;

import 'dart:async';

import 'package:flutter/services.dart';

abstract class MultiCameraNativeDataSource {
  Stream<Map<String, dynamic>> listenNativeEvents();
  Future<Map<String, dynamic>?> checkVideoSplittingSupport(String deviceId);
  Future<Map<String, dynamic>?> getCameraVideoSegmentationModel(String deviceId);
  Future<Map<String, dynamic>?> initializeMultiCamera(String deviceId);
  Future<bool> registerVideoViews(List<Map<String, dynamic>> viewIndexPairs);
  Future<bool> connect(String deviceId);
  Future<bool> startPreview(String deviceId);
  Future<bool> stopPreview(String deviceId);
  Future<bool> unregisterVideoViews();
  Future<bool> disconnect(String deviceId);
  Future<Map<String, dynamic>?> getPreviewStatus();
  Future<bool> disconnectAll();
}

class MultiCameraNativeDataSourceImpl implements MultiCameraNativeDataSource {
  MultiCameraNativeDataSourceImpl({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  })  : _methodChannel = methodChannel ?? const MethodChannel(_methodChannelName),
        _eventChannel = eventChannel ?? const EventChannel(_eventChannelName);

  static const String _methodChannelName = 'tuya_multi_camera';
  static const String _eventChannelName = 'tuya_multi_camera_events';

  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;
  Stream<Map<String, dynamic>>? _cachedStream;

  @override
  Stream<Map<String, dynamic>> listenNativeEvents() {
    _cachedStream ??= _eventChannel
        .receiveBroadcastStream()
        .where((event) => event is Map)
        .map((event) {
          final raw = (event as Map).cast<String, dynamic>();
          final result = Map<String, dynamic>.from(raw);
          // ignore: avoid_print
          print('🔔 [NativeDataSource] Raw event: $result');
          return result;
        });
    return _cachedStream!;
  }

  @override
  Future<Map<String, dynamic>?> checkVideoSplittingSupport(String deviceId) async {
    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'checkVideoSplittingSupport',
        {'deviceId': deviceId},
      );
      return result?.cast<String, dynamic>();
    } catch (error) {
      _logError('checkVideoSplittingSupport', error);
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>?> getCameraVideoSegmentationModel(String deviceId) async {
    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'getCameraVideoSegmentationModel',
        {'deviceId': deviceId},
      );
      if (result == null) return null;
      return _deepConvertMap(result);
    } catch (error) {
      _logError('getCameraVideoSegmentationModel', error);
      return null;
    }
  }
  
  /// Recursively convert Map<Object?, Object?> to Map<String, dynamic>
  Map<String, dynamic> _deepConvertMap(Map<dynamic, dynamic> map) {
    return map.map((key, value) {
      final stringKey = key?.toString() ?? '';
      if (value is Map) {
        return MapEntry(stringKey, _deepConvertMap(value as Map<dynamic, dynamic>));
      } else if (value is List) {
        return MapEntry(stringKey, _deepConvertList(value));
      } else {
        return MapEntry(stringKey, value);
      }
    });
  }
  
  /// Recursively convert List with nested maps
  List<dynamic> _deepConvertList(List<dynamic> list) {
    return list.map((item) {
      if (item is Map) {
        return _deepConvertMap(item as Map<dynamic, dynamic>);
      } else if (item is List) {
        return _deepConvertList(item);
      } else {
        return item;
      }
    }).toList();
  }

  @override
  Future<Map<String, dynamic>?> initializeMultiCamera(String deviceId) async {
    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'initializeMultiCamera',
        {'deviceId': deviceId},
      );
      return result?.cast<String, dynamic>();
    } catch (error) {
      _logError('initializeMultiCamera', error);
      return null;
    }
  }

  @override
  Future<bool> registerVideoViews(List<Map<String, dynamic>> viewIndexPairs) async {
    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'registerVideoViews',
        {'viewIndexPairs': viewIndexPairs},
      );
      return result?['success'] == true;
    } catch (error) {
      _logError('registerVideoViews', error);
      return false;
    }
  }

  @override
  Future<bool> connect(String deviceId) async {
    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'connectMultiCamera',
        {'deviceId': deviceId},
      );
      return result?['success'] == true;
    } catch (error) {
      _logError('connectMultiCamera', error);
      return false;
    }
  }

  @override
  Future<bool> startPreview(String deviceId) async {
    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'startMultiPreview',
        {'deviceId': deviceId},
      );
      return result?['success'] == true;
    } catch (error) {
      _logError('startMultiPreview', error);
      return false;
    }
  }

  @override
  Future<bool> stopPreview(String deviceId) async {
    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'stopMultiPreview',
        {'deviceId': deviceId},
      );
      return result?['success'] == true;
    } catch (error) {
      _logError('stopMultiPreview', error);
      return false;
    }
  }

  @override
  Future<bool> unregisterVideoViews() async {
    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'unregisterVideoViews',
      );
      return result?['success'] == true;
    } catch (error) {
      _logError('unregisterVideoViews', error);
      return false;
    }
  }

  @override
  Future<bool> disconnect(String deviceId) async {
    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'disconnectMultiCamera',
        {'deviceId': deviceId},
      );
      return result?['success'] == true;
    } catch (error) {
      _logError('disconnectMultiCamera', error);
      return false;
    }
  }

  @override
  Future<Map<String, dynamic>?> getPreviewStatus() async {
    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'getPreviewStatus',
      );
      return result?.cast<String, dynamic>();
    } catch (error) {
      _logError('getPreviewStatus', error);
      return null;
    }
  }

  @override
  Future<bool> disconnectAll() async {
    try {
      final result = await _methodChannel.invokeMethod<Map<dynamic, dynamic>>(
        'disconnectAll',
      );
      return result?['success'] == true;
    } catch (error) {
      _logError('disconnectAll', error);
      return false;
    }
  }

  void _logError(String action, Object error) {
    // ignore: avoid_print
    print('❌ [MultiCameraNativeDataSource] $action error: $error');
  }
}

