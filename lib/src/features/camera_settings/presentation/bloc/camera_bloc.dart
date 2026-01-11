/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/camera/presentation/bloc/camera_bloc.dart
///
/// ✅ Mục đích:
/// Bloc quản lý logic tải thông tin chi tiết một thiết bị cụ thể.
///
/// ✅ Flow tổng thể:
/// - Nhận `FetchDeviceInfo` với ID của thiết bị.
/// - Gọi usecase `getById` để lấy thông tin thiết bị.
/// - Trả về state tương ứng: Loading, Loaded hoặc Error.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/home/domain/usecases/get_device_by_id_usecase.dart';
import 'package:camera_app/src/features/home/domain/usecases/get_device_list_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// 👉 Event trigger fetch thông tin chi tiết một thiết bị theo ID.
abstract class DeviceInfoEvent {}

class FetchDeviceInfo extends DeviceInfoEvent {
  final String did;
  FetchDeviceInfo(this.did);
}

/// 👉 State ban đầu khi chưa có thao tác.
abstract class DeviceInfoState {}

/// 👉 State khi đang tải thông tin thiết bị.
class DeviceInfoInitial extends DeviceInfoState {}

/// 👉 State khi tải thông tin thành công.
class DeviceInfoLoading extends DeviceInfoState {}

/// 👉 State khi có lỗi xảy ra trong quá trình tải thông tin.
class DeviceInfoLoaded extends DeviceInfoState {
  final TuyaCameraEntity device;
  DeviceInfoLoaded(this.device);
}

class DeviceInfoError extends DeviceInfoState {
  final String message;
  DeviceInfoError(this.message);
}

/// 👉 State khi đang tải thông tin thiết bị.
class FetchDeviceInitial extends DeviceInfoState {}

/// 👉 State khi tải thông tin thành công.
class FetchDeviceLoading extends DeviceInfoState {}

/// 👉 State khi có lỗi xảy ra trong quá trình tải thông tin.
class FetchDevicesLoaded extends DeviceInfoState {
  final TuyaCameraEntity device;
  FetchDevicesLoaded(this.device);
}

class FetchDeviceError extends DeviceInfoState {
  final String message;
  FetchDeviceError(this.message);
}

/// 👉 Bloc xử lý event fetch thông tin thiết bị, emit các state tương ứng theo kết quả.
class DeviceInfoBloc extends Bloc<DeviceInfoEvent, DeviceInfoState> {
  final GetDeviceListUseCase getDeviceListUseCase;
  final GetDeviceByIdUseCase getDeviceByIdUseCase;
  DeviceInfoBloc(this.getDeviceListUseCase, this.getDeviceByIdUseCase) : super(DeviceInfoInitial()) {
    on<FetchDeviceInfo>((event, emit) async {
      emit(FetchDeviceLoading());
      try {
        final device = await getDeviceByIdUseCase(event.did);
        emit(FetchDevicesLoaded(device));
      } catch (e) {
        emit(FetchDeviceError(e.toString()));
      }
    });
  }
}
