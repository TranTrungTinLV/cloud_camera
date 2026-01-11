import 'package:bloc/bloc.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/change_password_entity.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/change_device_password/change_device_password.dart';

part 'device_password_event.dart';
part 'device_password_state.dart';

class DevicePasswordBloc extends Bloc<DevicePasswordEvent, DevicePasswordState> {
  final ChangeDevicePassword changeUseCase;

  DevicePasswordBloc(this.changeUseCase) : super(PasswordInitial()) {
    on<SubmitPasswordChange>((event, emit) async {
      emit(PasswordLoading());
      try {
        final result = await changeUseCase.call(
          ChangePasswordEntity(did: event.did, oldPassword: event.oldPassword, newPassword: event.newPassword),
        );
        emit(result ? PasswordSuccess() : PasswordFailure("Change failed"));
      } catch (_) {
        emit(PasswordFailure("Error occurred"));
      }
    });
  }
}
