import 'package:flutter/services.dart';

abstract class TuyaHomeDataSource {
  /// Lấy homeId hiện tại của user
  Future<int?> getCurrentHomeId();

  /// Lấy danh sách home của user
  Future<List<Map<String, dynamic>>> getHomeList();
}

class TuyaHomeDataSourceImpl implements TuyaHomeDataSource {
  static const MethodChannel _channel = MethodChannel('tuya_home');

  @override
  Future<int?> getCurrentHomeId() async {
    try {
      final result = await _channel.invokeMethod('getCurrentHomeId');

      if (result != null) {
        final homeId = result['homeId'] as int?;
        return homeId;
      }
      return null;
    } on PlatformException catch (e) {
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getHomeList() async {
    try {
      final result = await _channel.invokeMethod('getHomeList');

      if (result != null) {
        final List<dynamic> homeList = result;
        final homes = homeList.map((home) => Map<String, dynamic>.from(home)).toList();

        return homes;
      } else {
        return [];
      }
    } on PlatformException catch (e) {
      return [];
    } catch (e) {
      return [];
    }
  }
}
