import 'package:flutter/services.dart';

/// Data source for mall platform channel communication
class MallPlatformDataSource {
  static const _channel = MethodChannel('com.magiwan.camera/mall');

  /// Request mall page with custom URL
  Future<void> requestMallPageWithUrl(String url) async {
    await _channel.invokeMethod('requestMallPageWithUrl', {'url': url});
  }

  /// Request mall entrance info
  Future<void> requestMallEntrance() async {
    print('🛍️ [MallDataSource] Calling requestMallEntrance...');
    try {
      await _channel.invokeMethod('requestMallEntrance');
      print('✅ [MallDataSource] requestMallEntrance success');
    } catch (e) {
      print('❌ [MallDataSource] requestMallEntrance error: $e');
      rethrow;
    }
  }

  /// Get mall home URL
  Future<String> getMallHomeUrl() async {
    print('🛍️ [MallDataSource] Calling getMallHomeUrl...');
    try {
      final result = await _channel.invokeMethod<String>('getMallHomeUrl');
      print('✅ [MallDataSource] getMallHomeUrl success: $result');
      if (result == null) {
        throw PlatformException(code: 'NULL_RESULT', message: 'Received null url from platform');
      }
      return result;
    } catch (e) {
      print('❌ [MallDataSource] getMallHomeUrl error: $e');
      rethrow;
    }
  }
}
