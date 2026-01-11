import 'package:camera_app/src/features/camera_settings/domain/entities/device_time.dart';

abstract class DeviceTimeRepository {
  /// Đồng bộ thời gian thiết bị với cài đặt [deviceTime] đã cho
  /// Trả về true nếu đồng bộ thành công, false nếu không thành công
  Future<bool> syncDeviceTime(DeviceTime deviceTime);

  /// Lấy chuỗi thời gian đã định dạng hiện tại để hiển thị
  String getCurrentFormattedTime();

  /// Lấy thông tin thời gian từ thiết bị
  Future<DeviceTime?> getDeviceTime(String deviceId);

  /// Lấy thông tin múi giờ từ thiết bị
  Future<int?> getDeviceTimezone(String deviceId);

  /// Lấy thông tin DST từ thiết bị
  Future<bool?> getDeviceDST(String deviceId);

  /// Đồng bộ thời gian thiết bị với thời gian của điện thoại
  Future<bool> syncWithPhoneTime(String deviceId, bool isDST, int timezone);
}
