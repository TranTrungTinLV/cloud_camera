import 'package:camera_app/src/features/camera_settings/data/models/storage_model.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/setting_entity.dart';

// Mock Data
List<SettingEntity> storageItem = [
  StorageModel(
    title: 'Ghi hình cả ngày',
    titleKey: 'record_all_day',
    description: "Ghi liên tục và không bị gián đoạn",
    descriptionKey: 'record_all_day_description',
    isSwitch: true,
    switchValue: true,
  ),
  StorageModel(
    title: 'Chỉ ghi khi có báo động',
    titleKey: 'record_on_alarm',
    description: "Khi có báo động video sẽ được lưu để tiết kiệm dung lượng thẻ nhớ",
    descriptionKey: 'record_on_alarm_description',
    isSwitch: true,
    switchValue: true,
  ),
  StorageModel(
    title: 'Video rõ ràng',
    titleKey: 'clear_video',
    description:
        "Chất lượng video càng cao thì video sẽ càng rõ nét nhưng sẽ chiếm nhiều dung lượng trên thẻ nhớ và tổng thời lượng quay video sẽ tương đối giảm, bạn hãy lựa chọn chất lượng lưu trữ tuỳ theo nhu cầu của mình.",
    descriptionKey: 'clear_video_description',
    labelIcon: 'HD',
  ),
  StorageModel(title: 'Cài đặt thời gian ghi', titleKey: 'record_time_setting', description: '', descriptionKey: ''),
];
