import 'package:bloc/bloc.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/device_binding_entity.dart';
import 'package:flutter/foundation.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/add_device_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/bind_device_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/get_S_code_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/share_device_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/unbinding_device_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/update_user_permission_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/upload_S_code_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_binding_process/verify_v2_usecase.dart';

part 'device_binding_process_event.dart';
part 'device_binding_process_state.dart';

class DeviceBindingBloc extends Bloc<DeviceBindingEvent, DeviceBindingState> {
  final AddDeviceUseCase addDevice;
  final GetSCodeUseCase getSCode;
  final UnbindDeviceUseCase unbind;
  final BindDeviceUseCase bind;
  final UploadSCodeUseCase uploadSCode;
  final VerifyV2UseCase verifyV2;
  final ShareDeviceUseCase shareDevice;
  final UpdateSharedUserPermissionsUseCase updateUserPermissions;
  DeviceBindingBloc({
    required this.addDevice,
    required this.getSCode,
    required this.unbind,
    required this.bind,
    required this.uploadSCode,
    required this.verifyV2,
    required this.shareDevice,
    required this.updateUserPermissions,
  }) : super(DeviceBindingInitial()) {
    on<StartBinding>(_onStartBinding);
    on<ShareDeviceToGuestEvent>(_onShareDevice);
    on<UpdateUserPermissionEvent>(_onUpdateUserPermission);
  }

  Future<void> _onStartBinding(StartBinding event, Emitter emit) async {
    emit(DeviceBindingLoading());
    try {
      final device = event.device;

      await addDevice(device);
      final scodeResult = await getSCode(device.did);

      if (scodeResult.isValid && scodeResult.sCode != null) {
        await unbind(device.did, scodeResult.sCode!);
      }

      final bindResult = await bind(device);

      if (bindResult.sCode != null) {
        await uploadSCode(device.did, bindResult.sCode!);
      }

      await verifyV2(device.did, device.username, device.password, bindResult.encrypt ?? "", "OWN");

      emit(DeviceBindingSuccess());
    } catch (e) {
      emit(DeviceBindingError(e.toString()));
    }
  }

  Future<void> _onShareDevice(ShareDeviceToGuestEvent event, Emitter emit) async {
    emit(DeviceBindingLoading());
    try {
      await shareDevice(
        did: event.deviceId,
        sn: event.sn,
        encrypt: event.encrypt,
        permissions: event.permissions,
        email: event.email,
      );

      emit(
        DeviceBindingSuccess(message: "Device shared successfully with guest."),
      ); // hoặc emit trạng thái riêng nếu muốn
    } catch (e) {
      emit(DeviceBindingError("Failed to share device: ${e.toString()}"));
    }
  }

  Future<void> _onUpdateUserPermission(UpdateUserPermissionEvent event, Emitter emit) async {
    emit(DeviceBindingLoading());
    try {
      await updateUserPermissions(deviceId: event.deviceId, userEmail: event.userEmail, permissions: event.permissions);
      emit(DeviceBindingSuccess(message: "device_binding_permission_success"));
    } catch (e) {
      debugPrint("Error updating permissions: $e");
      emit(DeviceBindingError("device_binding_permission_error"));
    }
  }
}
