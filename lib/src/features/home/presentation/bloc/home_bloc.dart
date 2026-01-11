/// -------------------------------------------------------------------------
/// 📁 File: home_bloc.dart
///
/// ✅ Mục đích:
/// Bloc quản lý logic tải danh sách thiết bị cho HomeScreen.
///
/// ✅ Flow tổng thể:
/// - Nhận `FetchHomeDeviceListEvent` với mã SN.
/// - Gọi `GetDeviceListUseCase` để lấy danh sách thiết bị từ repository.
/// - Trả về các state tương ứng: `HomeLoading`, `HomeLoaded`, `HomeError`.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/src/features/camera_settings/domain/entities/shared_device_entity.dart' as shared_entity;
import 'package:camera_app/src/features/camera_settings/domain/usecases/invite_member_usecase.dart' as invite_uc;
import 'package:camera_app/src/features/home/domain/repositories/device_repository.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final DeviceRepository deviceRepository;
  final invite_uc.InviteMemberUseCase inviteMemberUseCase;
  HomeBloc(this.deviceRepository, {required this.inviteMemberUseCase}) : super(HomeInitial()) {
    on<FetchDevicesEvent>((event, emit) async {
      emit(DeviceLoading());
      try {
        final devices = await deviceRepository.getDevices();
        // Lấy danh sách thiết bị được chia sẻ từ feature camera_settings
        final List<shared_entity.SharedDeviceEntity> sharedDevices = await inviteMemberUseCase.getAllDevicesShared();

        // Tạo set devId cho thiết bị được chia sẻ để merge nhanh
        final Set<String> sharedIds = sharedDevices.map((e) => e.devId).whereType<String>().toSet();

        // Gắn cờ isShare = true cho những TuyaCameraModel có devId nằm trong tập sharedIds
        final merged = devices.map((d) => sharedIds.contains(d.devId) ? d.markShared(true) : d).toList();
        debugPrint("✅ Bloc: Devices fetched & merged shared flags: ${merged.length}");
        emit(DeviceLoaded(merged));
      } catch (e) {
        debugPrint("❌ Bloc error: $e");
        emit(DeviceError(e.toString()));
      }
    });
  }
}
