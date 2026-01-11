// /// -------------------------------------------------------------------------
// /// 📁 File: home_usecases.dart
// ///
// /// ✅ Mục đích:
// /// Usecases định nghĩa logic nghiệp vụ cho home management - Version đơn giản
// ///
// /// ✅ Flow tổng thể:
// /// - CreateHomeUseCase: Tạo home mới
// /// - GetHomeListUseCase: Lấy danh sách homes
// /// -------------------------------------------------------------------------
// library;

// import 'package:camera_app/src/features/home/domain/repositories/device_repository.dart';

// /// UseCase để tạo home mới
// class CreateHomeUseCase {
//   final HomeRepository repository;

//   CreateHomeUseCase(this.repository);

//   Future<int> call({
//     required String homeName,
//     required String geoName,
//     List<String> rooms = const [],
//     double latitude = 0.0,
//     double longitude = 0.0,
//   }) {
//     return repository.createHome(
//       homeName: homeName,
//       geoName: geoName,
//       rooms: rooms,
//       latitude: latitude,
//       longitude: longitude,
//     );
//   }
// }
