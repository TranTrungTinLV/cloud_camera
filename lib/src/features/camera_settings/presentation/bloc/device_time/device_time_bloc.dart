import 'package:bloc/bloc.dart';
import 'package:camera_app/src/features/camera_settings/data/models/device_time_model.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_time/get_device_dst_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_time/get_device_time_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_time/get_device_timezone_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_time/get_formatted_time_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_time/sync_device_time_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_time/sync_with_phone_time_usecase.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/device_time/device_time_event.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/device_time/device_time_state.dart';
import 'package:flutter/foundation.dart';

class DeviceTimeBloc extends Bloc<DeviceTimeEvent, DeviceTimeState> {
  final SyncDeviceTimeUseCase syncDeviceTimeUseCase;
  final GetFormattedTimeUseCase getFormattedTimeUseCase;
  final GetDeviceTimeUseCase getDeviceTimeUseCase;
  final GetDeviceTimezoneUseCase getDeviceTimezoneUseCase;
  final GetDeviceDSTUseCase getDeviceDSTUseCase;
  final SyncWithPhoneTimeUseCase syncWithPhoneTimeUseCase;

  // Lưu trữ múi giờ hiện tại
  int _currentTimezone = DateTime.now().timeZoneOffset.inHours;

  DeviceTimeBloc({
    required this.syncDeviceTimeUseCase,
    required this.getFormattedTimeUseCase,
    required this.getDeviceTimeUseCase,
    required this.getDeviceTimezoneUseCase,
    required this.getDeviceDSTUseCase,
    required this.syncWithPhoneTimeUseCase,
  }) : super(DeviceTimeInitial()) {
    on<LoadDeviceTimeEvent>(_onLoadDeviceTime);
    on<SyncDeviceTimeEvent>(_onSyncDeviceTime);
    on<UpdateTimezoneEvent>(_onUpdateTimezone);
    on<FetchDeviceTimeInfoEvent>(_onFetchDeviceTimeInfo);
    on<SyncWithPhoneTimeEvent>(_onSyncWithPhoneTime);
  }

  void _onLoadDeviceTime(LoadDeviceTimeEvent event, Emitter<DeviceTimeState> emit) {
    emit(DeviceTimeLoading());

    try {
      // Sử dụng timezone từ event nếu có, nếu không thì sử dụng múi giờ hiện tại
      final timezone = event.timezone ?? _currentTimezone;
      _currentTimezone = timezone; // Cập nhật múi giờ hiện tại

      // Tạo model với múi giờ đã chọn
      final deviceTime = DeviceTimeModel.withCurrentTime(customTimezone: timezone);

      emit(
        DeviceTimeLoaded(
          formattedTime: deviceTime.systemTime,
          isDST: false, // Giá trị mặc định, có thể lấy từ preferences nếu cần
          deviceId: event.deviceId,
          timezone: timezone,
          timezoneDisplay: deviceTime.getTimezoneDisplay(),
        ),
      );
    } catch (e) {
      emit(DeviceTimeSyncFailure(error: e.toString()));
    }
  }

  void _onUpdateTimezone(UpdateTimezoneEvent event, Emitter<DeviceTimeState> emit) {
    final currentState = state;

    if (currentState is DeviceTimeLoaded) {
      _currentTimezone = event.timezone;

      // Tạo model với múi giờ mới
      final deviceTime = DeviceTimeModel.withCurrentTime(
        dst: currentState.isDST,
        deviceId: currentState.deviceId,
        customTimezone: event.timezone,
      );

      emit(
        currentState.copyWith(
          formattedTime: deviceTime.systemTime,
          timezone: event.timezone,
          timezoneDisplay: deviceTime.getTimezoneDisplay(),
        ),
      );
    }
  }

  Future<void> _onFetchDeviceTimeInfo(FetchDeviceTimeInfoEvent event, Emitter<DeviceTimeState> emit) async {
    emit(DeviceTimeLoading());

    try {
      // Lấy thông tin thời gian từ thiết bị
      final deviceTime = await getDeviceTimeUseCase.execute(event.deviceId);

      if (deviceTime != null) {
        // Lấy thông tin DST
        final isDST = await getDeviceDSTUseCase.execute(event.deviceId) ?? false;

        // Tạo model thời gian
        final deviceTimeModel = DeviceTimeModel(
          dateTimeFormat: deviceTime.dateTimeFormat,
          timeFormat: deviceTime.timeFormat,
          systemTime: deviceTime.systemTime,
          dst: isDST,
          deviceId: event.deviceId,
          timezone: deviceTime.timezone,
        );

        // Cập nhật múi giờ hiện tại
        _currentTimezone = deviceTime.timezone;

        emit(
          DeviceTimeLoaded(
            formattedTime: deviceTime.systemTime,
            isDST: isDST,
            deviceId: event.deviceId,
            timezone: deviceTime.timezone,
            timezoneDisplay: deviceTimeModel.getTimezoneDisplay(),
          ),
        );
      } else {
        // Nếu không lấy được thời gian từ thiết bị, sử dụng thời gian hiện tại
        final deviceTimeModel = DeviceTimeModel.withCurrentTime(deviceId: event.deviceId);

        emit(
          DeviceTimeLoaded(
            formattedTime: deviceTimeModel.systemTime,
            isDST: false,
            deviceId: event.deviceId,
            timezone: deviceTimeModel.timezone,
            timezoneDisplay: deviceTimeModel.getTimezoneDisplay(),
          ),
        );
      }
    } catch (e) {
      emit(DeviceTimeSyncFailure(error: e.toString()));
    }
  }

  Future<void> _onSyncWithPhoneTime(SyncWithPhoneTimeEvent event, Emitter<DeviceTimeState> emit) async {
    emit(DeviceTimeSyncing());
    debugPrint("event.deviceId ${event.deviceId}");

    try {
      debugPrint("Starting sync with phone time");

      // Đồng bộ thời gian thiết bị với thời gian của điện thoại
      final success = await syncWithPhoneTimeUseCase.execute(
        deviceId: event.deviceId,
        isDST: event.isDST,
        timezone: event.timezone,
      );

      debugPrint("Sync result: $success");

      if (success) {
        // Cập nhật múi giờ hiện tại
        _currentTimezone = event.timezone;

        // Tạo model với thời gian hiện tại
        final deviceTime = DeviceTimeModel.withCurrentTime(
          dst: event.isDST,
          deviceId: event.deviceId,
          customTimezone: event.timezone,
        );

        emit(
          DeviceTimeSyncSuccess(
            formattedTime: deviceTime.systemTime,
            timezone: event.timezone,
            timezoneDisplay: deviceTime.getTimezoneDisplay(),
          ),
        );

        // Sau khi hiển thị trạng thái thành công, cập nhật về trạng thái đã tải
        emit(
          DeviceTimeLoaded(
            formattedTime: deviceTime.systemTime,
            isDST: event.isDST,
            deviceId: event.deviceId,
            timezone: event.timezone,
            timezoneDisplay: deviceTime.getTimezoneDisplay(),
          ),
        );
      } else {
        emit(DeviceTimeSyncFailure(error: 'device_time_sync_failed'));
      }
    } catch (e) {
      debugPrint("Error in _onSyncWithPhoneTime: $e");
      emit(DeviceTimeSyncFailure(error: e.toString()));
    }
  }

  Future<void> _onSyncDeviceTime(SyncDeviceTimeEvent event, Emitter<DeviceTimeState> emit) async {
    emit(DeviceTimeSyncing());

    try {
      // Tạo model thời gian thiết bị với thời gian hiện tại và múi giờ đã chọn
      final deviceTime = DeviceTimeModel.withCurrentTime(
        dst: event.isDST,
        deviceId: event.deviceId,
        customTimezone: event.timezone,
      );

      // Đồng bộ thời gian thiết bị
      final success = await syncDeviceTimeUseCase.execute(deviceTime);

      if (success) {
        _currentTimezone = event.timezone;

        emit(
          DeviceTimeSyncSuccess(
            formattedTime: deviceTime.systemTime,
            timezone: event.timezone,
            timezoneDisplay: deviceTime.getTimezoneDisplay(),
          ),
        );

        emit(
          DeviceTimeLoaded(
            formattedTime: deviceTime.systemTime,
            isDST: event.isDST,
            deviceId: event.deviceId,
            timezone: event.timezone,
            timezoneDisplay: deviceTime.getTimezoneDisplay(),
          ),
        );
      } else {
        emit(DeviceTimeSyncFailure(error: 'device_time_sync_failed'));
      }
    } catch (e) {
      emit(DeviceTimeSyncFailure(error: e.toString()));
    }
  }
}
