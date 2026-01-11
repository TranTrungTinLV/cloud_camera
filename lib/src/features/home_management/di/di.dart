import 'package:camera_app/src/config/injection_container.dart';
import 'package:flutter/services.dart';

import '../data/datasources/room_datasource.dart';
import '../data/repositories/room_repository_impl.dart';
import '../domain/usecases/add_device_to_room_usecase.dart';
import '../domain/usecases/add_room_to_current_home_usecase.dart';
import '../domain/usecases/get_devices_of_room_usecase.dart';
import '../domain/usecases/get_room_list_usecase.dart';
import '../domain/usecases/remove_device_from_room_usecase.dart';
import '../domain/usecases/remove_room_from_home_usecase.dart';
import '../domain/usecases/update_room_name_usecase.dart';
import '../presentation/bloc/room_bloc.dart';

class HomeManagementDI {
  static void init() {
    sl.registerLazySingleton<RoomBloc>(() => provideRoomBloc());
  }

  static void dispose() {
    sl.unregister<RoomBloc>();
  }

  static RoomBloc provideRoomBloc() {
    final channel = const MethodChannel('tuya_home');
    final datasource = RoomDatasource(channel);
    final repository = RoomRepositoryImpl(datasource);
    final getRoomListUseCase = GetRoomListUseCase(repository);
    final addRoomToCurrentHomeUseCase = AddRoomToCurrentHomeUseCase(repository);
    final removeRoomFromHomeUseCase = RemoveRoomFromHomeUseCase(repository);
    final getDevicesOfRoomUseCase = GetDevicesOfRoomUseCase(repository);
    final addDeviceToRoomUseCase = AddDeviceToRoomUseCase(repository);
    final removeDeviceFromRoomUseCase = RemoveDeviceFromRoomUseCase(repository);
    final updateRoomNameUseCase = UpdateRoomNameUseCase(repository);
    return RoomBloc(
      getRoomListUseCase,
      addRoomToCurrentHomeUseCase,
      removeRoomFromHomeUseCase,
      addDeviceToRoomUseCase,
      removeDeviceFromRoomUseCase,
      getDevicesOfRoomUseCase,
      updateRoomNameUseCase,
    );
  }

  static GetDevicesOfRoomUseCase? _getDevicesOfRoomUseCase;
  static GetDevicesOfRoomUseCase get getDevicesOfRoomUseCase {
    if (_getDevicesOfRoomUseCase == null) {
      final channel = const MethodChannel('tuya_home');
      final datasource = RoomDatasource(channel);
      final repository = RoomRepositoryImpl(datasource);
      _getDevicesOfRoomUseCase = GetDevicesOfRoomUseCase(repository);
    }
    return _getDevicesOfRoomUseCase!;
  }

  static AddDeviceToRoomUseCase? _addDeviceToRoomUseCase;
  static AddDeviceToRoomUseCase get addDeviceToRoomUseCase {
    if (_addDeviceToRoomUseCase == null) {
      final channel = const MethodChannel('tuya_home');
      final datasource = RoomDatasource(channel);
      final repository = RoomRepositoryImpl(datasource);
      _addDeviceToRoomUseCase = AddDeviceToRoomUseCase(repository);
    }
    return _addDeviceToRoomUseCase!;
  }

  static RemoveDeviceFromRoomUseCase? _removeDeviceFromRoomUseCase;
  static RemoveDeviceFromRoomUseCase get removeDeviceFromRoomUseCase {
    if (_removeDeviceFromRoomUseCase == null) {
      final channel = const MethodChannel('tuya_home');
      final datasource = RoomDatasource(channel);
      final repository = RoomRepositoryImpl(datasource);
      _removeDeviceFromRoomUseCase = RemoveDeviceFromRoomUseCase(repository);
    }
    return _removeDeviceFromRoomUseCase!;
  }
}
