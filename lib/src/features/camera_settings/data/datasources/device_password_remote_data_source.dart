abstract class DevicePasswordRemoteDataSource {
  Future<bool> changeDevicePassword(String did, String oldPass, String newPass);
}

class DevicePasswordRemoteDataSourceImpl implements DevicePasswordRemoteDataSource {
  @override
  Future<bool> changeDevicePassword(String did, String oldPass, String newPass) async {
    // Gửi cmd902 hoặc gọi API thực tế tại đây
    // Đây chỉ là ví dụ giả định
    // final success = await DevicesManage.getInstance().cmd902(did, "CHANGE_PASSWORD_CMD", "old=$oldPass&new=$newPass");
    return true;
  }
}
