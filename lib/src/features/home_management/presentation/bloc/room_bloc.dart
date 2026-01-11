import 'package:camera_app/src/features/home_management/domain/entities/home_entity.dart';
import 'package:camera_app/src/features/home_management/domain/usecases/add_device_to_room_usecase.dart';
import 'package:camera_app/src/features/home_management/domain/usecases/remove_device_from_room_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/room_entity.dart';
import '../../domain/usecases/add_room_to_current_home_usecase.dart';
import '../../domain/usecases/get_devices_of_room_usecase.dart';
import '../../domain/usecases/get_room_list_usecase.dart';
import '../../domain/usecases/remove_room_from_home_usecase.dart';
import '../../domain/usecases/update_room_name_usecase.dart';

part 'room_event.dart';
part 'room_state.dart';

class RoomBloc extends Bloc<RoomEvent, RoomState> {
  final GetRoomListUseCase getRoomListUseCase;
  final AddRoomToCurrentHomeUseCase addRoomToCurrentHomeUseCase;
  final RemoveRoomFromHomeUseCase removeRoomFromHomeUseCase;
  final AddDeviceToRoomUseCase addDeviceToRoomUseCase;
  final RemoveDeviceFromRoomUseCase removeDeviceFromRoomUseCase;
  final GetDevicesOfRoomUseCase getDevicesOfRoomUseCase;
  final UpdateRoomNameUseCase updateRoomNameUseCase;

  RoomBloc(
    this.getRoomListUseCase,
    this.addRoomToCurrentHomeUseCase,
    this.removeRoomFromHomeUseCase,
    this.addDeviceToRoomUseCase,
    this.removeDeviceFromRoomUseCase,
    this.getDevicesOfRoomUseCase,
    this.updateRoomNameUseCase,
  ) : super(RoomInitial()) {
    on<RoomRequested>((event, emit) async {
      emit(RoomLoading());
      try {
        final (home, rooms) = await getRoomListUseCase();
        emit(RoomLoaded(home, rooms));
      } catch (e) {
        emit(RoomError(e.toString()));
      }
    });

    on<AddRoomRequested>((event, emit) async {
      if (state is RoomLoaded) {
        final currentState = state as RoomLoaded;
        try {
          final newRoom = await addRoomToCurrentHomeUseCase(event.roomName);
          if (newRoom != null) {
            emit(currentState.copyWith(rooms: [...currentState.rooms, newRoom]));
          }
        } catch (e) {
          emit(RoomError(e.toString()));
        }
      } else if (state is RoomDevicesLoaded) {
        final currentState = state as RoomDevicesLoaded;
        try {
          final newRoom = await addRoomToCurrentHomeUseCase(event.roomName);
          if (newRoom != null) {
            // Cập nhật rooms trong RoomDevicesLoaded
            emit(
              RoomDevicesLoaded(
                currentState.home,
                [...currentState.rooms, newRoom],
                currentState.devicesInRoom,
                currentState.devicesNotInRoom,
                processingDeviceIds: currentState.processingDeviceIds,
              ),
            );
          }
        } catch (e) {
          emit(RoomDevicesError(currentState.home, currentState.rooms, e.toString()));
        }
      }
    });

    on<RoomEditToggled>((event, emit) {
      if (state is RoomLoaded) {
        final currentState = state as RoomLoaded;
        emit(currentState.copyWith(isEditing: !currentState.isEditing));
      } else if (state is RoomDevicesLoaded) {
        // Chuyển về RoomLoaded với isEditing = true
        final currentState = state as RoomDevicesLoaded;
        emit(RoomLoaded(currentState.home, currentState.rooms, isEditing: true));
      }
    });

    on<RoomDeleteMarked>((event, emit) {
      if (state is RoomLoaded) {
        final currentState = state as RoomLoaded;
        final updatedRooms = currentState.rooms.where((r) => r.roomId != event.roomId).toList();
        final updatedPending = {...currentState.pendingDeleteRoomIds, event.roomId};
        emit(currentState.copyWith(rooms: updatedRooms, pendingDeleteRoomIds: updatedPending));
      } else if (state is RoomDevicesLoaded) {
        // Chuyển về RoomLoaded để xử lý delete
        final currentState = state as RoomDevicesLoaded;
        final updatedRooms = currentState.rooms.where((r) => r.roomId != event.roomId).toList();
        final updatedPending = {event.roomId};
        emit(RoomLoaded(currentState.home, updatedRooms, isEditing: true, pendingDeleteRoomIds: updatedPending));
      }
    });

    on<RoomDeleteUnmarked>((event, emit) {
      if (state is RoomLoaded) {
        final currentState = state as RoomLoaded;
        final updatedPending = {...currentState.pendingDeleteRoomIds}..remove(event.roomId);
        emit(currentState.copyWith(pendingDeleteRoomIds: updatedPending));
      }
      // RoomDevicesLoaded không cần xử lý unmark vì không có pendingDeleteRoomIds
    });

    on<RoomDeleteSaved>((event, emit) async {
      if (state is RoomLoaded) {
        final currentState = state as RoomLoaded;
        emit(RoomLoading());
        try {
          // Gọi API xóa từng roomId trong pendingDeleteRoomIds
          for (final roomId in currentState.pendingDeleteRoomIds) {
            await removeRoomFromHomeUseCase(roomId);
          }
          // Không reload lại từ API, chỉ update local state
          emit(currentState.copyWith(pendingDeleteRoomIds: {}, isEditing: false));
        } catch (e) {
          emit(RoomError(e.toString()));
        }
      }
    });

    // Event để load danh sách thiết bị trong phòng
    on<RoomDevicesRequested>((event, emit) async {
      if (state is RoomLoaded) {
        final currentState = state as RoomLoaded;
        emit(RoomDevicesLoading(currentState.home, currentState.rooms));
        try {
          final (devicesInRoom, devicesNotInRoom) = await getDevicesOfRoomUseCase(event.homeId, event.roomId);

          // Giữ nguyên processingDeviceIds từ state hiện tại nếu có
          Set<String> processingDeviceIds = const {};
          if (state is RoomDevicesLoaded) {
            final devicesState = state as RoomDevicesLoaded;
            processingDeviceIds = {...devicesState.processingDeviceIds};
          }

          emit(
            RoomDevicesLoaded(
              currentState.home,
              currentState.rooms,
              devicesInRoom,
              devicesNotInRoom,
              processingDeviceIds: processingDeviceIds,
            ),
          );
        } catch (e) {
          emit(RoomDevicesError(currentState.home, currentState.rooms, e.toString()));
        }
      } else if (state is RoomDevicesLoaded) {
        // Nếu đã có state RoomDevicesLoaded, chỉ refresh data
        final currentState = state as RoomDevicesLoaded;
        try {
          final (devicesInRoom, devicesNotInRoom) = await getDevicesOfRoomUseCase(event.homeId, event.roomId);
          emit(
            RoomDevicesLoaded(
              currentState.home,
              currentState.rooms,
              devicesInRoom,
              devicesNotInRoom,
              processingDeviceIds: currentState.processingDeviceIds,
            ),
          );
        } catch (e) {
          emit(RoomDevicesError(currentState.home, currentState.rooms, e.toString()));
        }
      } else {
        // Nếu state không phải RoomLoaded hoặc RoomDevicesLoaded, load room trước
        try {
          final (home, rooms) = await getRoomListUseCase();
          emit(RoomDevicesLoading(home, rooms));

          final (devicesInRoom, devicesNotInRoom) = await getDevicesOfRoomUseCase(event.homeId, event.roomId);
          emit(RoomDevicesLoaded(home, rooms, devicesInRoom, devicesNotInRoom, processingDeviceIds: const {}));
        } catch (e) {
          emit(RoomError(e.toString()));
        }
      }
    });

    // Event thêm thiết bị vào phòng
    on<AddDeviceToRoomRequested>((event, emit) async {
      if (state is RoomDevicesLoaded) {
        final currentState = state as RoomDevicesLoaded;

        // Thêm device vào processing list
        final updatedProcessing = {...currentState.processingDeviceIds, event.devId};
        emit(currentState.copyWith(processingDeviceIds: updatedProcessing));

        try {
          // Gọi API thêm thiết bị vào phòng
          await addDeviceToRoomUseCase(event.roomId, event.devId, event.homeId);

          // Thêm delay nhỏ để đảm bảo server đã cập nhật
          await Future.delayed(const Duration(milliseconds: 800));

          // Refresh data ngay lập tức sau khi thêm thành công
          final (devicesInRoom, devicesNotInRoom) = await getDevicesOfRoomUseCase(
            currentState.home?.homeId ?? 0,
            event.roomId,
          );

          // Xóa device khỏi processing list và emit state mới
          final refreshProcessing = {...currentState.processingDeviceIds}..remove(event.devId);
          emit(
            RoomDevicesLoaded(
              currentState.home,
              currentState.rooms,
              devicesInRoom,
              devicesNotInRoom,
              processingDeviceIds: refreshProcessing,
            ),
          );
        } catch (e) {
          // Xóa device khỏi processing list nếu lỗi
          final errorProcessing = {...currentState.processingDeviceIds}..remove(event.devId);
          emit(currentState.copyWith(processingDeviceIds: errorProcessing));
          emit(RoomDevicesError(currentState.home, currentState.rooms, 'room_add_device_error'));
        }
      }
    });

    // Event xóa thiết bị khỏi phòng
    on<RemoveDeviceFromRoomRequested>((event, emit) async {
      if (state is RoomDevicesLoaded) {
        final currentState = state as RoomDevicesLoaded;

        // Thêm device vào processing list
        final updatedProcessing = {...currentState.processingDeviceIds, event.devId};
        emit(currentState.copyWith(processingDeviceIds: updatedProcessing));

        try {
          // Gọi API xóa thiết bị khỏi phòng
          await removeDeviceFromRoomUseCase(event.roomId, event.devId, event.homeId);

          // Thêm delay nhỏ để đảm bảo server đã cập nhật
          await Future.delayed(const Duration(milliseconds: 500));

          // Refresh data ngay lập tức sau khi xóa thành công
          final (devicesInRoom, devicesNotInRoom) = await getDevicesOfRoomUseCase(
            currentState.home?.homeId ?? 0,
            event.roomId,
          );

          // Xóa device khỏi processing list và emit state mới
          final refreshProcessing = {...currentState.processingDeviceIds}..remove(event.devId);
          emit(
            RoomDevicesLoaded(
              currentState.home,
              currentState.rooms,
              devicesInRoom,
              devicesNotInRoom,
              processingDeviceIds: refreshProcessing,
            ),
          );
        } catch (e) {
          // Xóa device khỏi processing list nếu lỗi
          final errorProcessing = {...currentState.processingDeviceIds}..remove(event.devId);
          emit(currentState.copyWith(processingDeviceIds: errorProcessing));
          emit(RoomDevicesError(currentState.home, currentState.rooms, 'room_remove_device_error'));
        }
      }
    });

    // Thêm event mới để refresh data từ bên ngoài
    on<RoomDataRefreshRequested>((event, emit) async {
      try {
        final (home, rooms) = await getRoomListUseCase();

        // Kiểm tra state hiện tại để quyết định emit state nào
        if (state is RoomDevicesLoaded) {
          // Nếu đang ở RoomDevicesLoaded, giữ nguyên state này nhưng cập nhật home và rooms
          final currentState = state as RoomDevicesLoaded;
          emit(
            RoomDevicesLoaded(
              home,
              rooms,
              currentState.devicesInRoom,
              currentState.devicesNotInRoom,
              processingDeviceIds: currentState.processingDeviceIds,
            ),
          );
        } else if (state is RoomDevicesError) {
          // Nếu đang ở RoomDevicesError, chuyển về RoomDevicesLoaded với data mới
          emit(
            RoomDevicesLoaded(
              home,
              rooms,
              [], // devicesInRoom rỗng
              [], // devicesNotInRoom rỗng
              processingDeviceIds: const {},
            ),
          );
        } else {
          // Các trường hợp khác, emit RoomLoaded
          emit(RoomLoaded(home, rooms));
        }
      } catch (e) {
        // Nếu có lỗi, emit RoomError
        emit(RoomError(e.toString()));
      }
    });

    // Events cho update room name - CHỈ UPDATE TÊN, KHÔNG THAY ĐỔI STATE CHÍNH
    on<UpdateRoomNameRequested>((event, emit) async {
      final previousState = state;

      emit(UpdateRoomNameLoading());
      try {
        await updateRoomNameUseCase(event.homeId, event.roomId, event.newRoomName);

        emit(UpdateRoomNameSuccess(message: 'room_update_name_success', newRoomName: event.newRoomName));

        // Sau đó quay lại state trước đó để UI tiếp tục hiển thị bình thường
        await Future.delayed(const Duration(milliseconds: 100));
        if (previousState is RoomDevicesLoaded) {
          emit(previousState);
        } else if (previousState is RoomLoaded) {
          emit(previousState);
        } else {
          // Nếu không có state trước đó phù hợp, load lại data
          final (home, rooms) = await getRoomListUseCase();
          emit(RoomLoaded(home, rooms));
        }
      } catch (e) {
        emit(UpdateRoomNameFailure(e.toString()));

        // Sau khi emit error, cũng quay lại state trước đó
        await Future.delayed(const Duration(milliseconds: 100));
        if (previousState is RoomDevicesLoaded) {
          emit(previousState);
        } else if (previousState is RoomLoaded) {
          emit(previousState);
        }
      }
    });
  }
}
