import 'package:camera_app/src/features/camera_settings/data/models/info_device_model.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/setting_entity.dart';

// ✅ MỚI: Mỗi item có id tương ứng với vị trí trong description array
// ❌ CŨ (CẤM DÙNG): Tính toán index bằng startIndex + index trong loop
List<SettingEntity> infoDeviceItem = [
  InfoDeviceModel(title: "device_name", descriptionKey: "title_info_device_name", id: 0),
  InfoDeviceModel(title: "ip_address", descriptionKey: "title_info_ip_address", id: 1),
  InfoDeviceModel(title: "mac_address", descriptionKey: "title_info_mac_address", id: 2),
  InfoDeviceModel(title: "device_timezone", descriptionKey: "title_info_timezone", id: 3),
  InfoDeviceModel(title: "virtual_id", descriptionKey: "title_info_virtual_id", id: 4),
  InfoDeviceModel(title: "did", descriptionKey: "title_info_did", hasCopy: true, id: 5),
  InfoDeviceModel(title: "title_info_product_id", descriptionKey: "title_info_product_id", id: 6),
  InfoDeviceModel(
    title: "title_info_device_version",
    descriptionKey: "title_info_device_version",
    id: 7,
  ), // 🆕 Firmware
];
