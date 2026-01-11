// /// -------------------------------------------------------------------------
// /// 📁 get_device_list_use_case.dart
// ///
// /// ✅ Mục đích:
// /// Use case để lấy danh sách thiết bị từ server
// /// -------------------------------------------------------------------------
// library;

// import '../entities/device_entity.dart';
// import '../repositories/device_repository.dart';

// class GetDeviceListUseCase {
//   final DeviceRepository _deviceRepository;

//   GetDeviceListUseCase(this._deviceRepository);

//   /// Lấy danh sách thiết bị từ server
//   Future<List<DeviceEntity>> call({required String sessionToken}) async {
//     return await _deviceRepository.getDeviceList(sessionToken: sessionToken);
//   }
// }
