import 'package:camera_app/src/features/tuya_camera/domain/usecases/update_camera_name_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'update_name_event.dart';
import 'update_name_state.dart';

class UpdateNameBloc extends Bloc<UpdateNameEvent, UpdateNameState> {
  final UpdateCameraNameUseCase updateCameraNameUseCase;

  UpdateNameBloc(this.updateCameraNameUseCase) : super(UpdateNameInitial()) {
    on<UpdateNameRequested>((event, emit) async {
      emit(UpdateNameLoading());
      try {
        final success = await updateCameraNameUseCase(event.deviceId, event.newName);
        if (success) {
          emit(UpdateNameSuccess());
        } else {
          emit(UpdateNameFailure('update_name_failed'));
        }
      } catch (e) {
        emit(UpdateNameFailure(e.toString()));
      }
    });
  }
}
