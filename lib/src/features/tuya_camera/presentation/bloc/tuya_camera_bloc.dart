import 'dart:async';

import 'package:camera_app/src/features/camera_settings/domain/entities/shared_device_entity.dart' as shared_entity;
import 'package:camera_app/src/features/tuya_camera/domain/usecases/add_or_update_group_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/create_group_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/create_or_update_group_biz_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/dismiss_group_biz_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/fetch_device_list_biz_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/get_dp_json_value.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/get_motion_sensivity_use_case.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/get_wifi_signal_strength_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/set_dp_value_json_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/set_dp_value_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/set_motion_sensivity_use_case.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/update_group_biz_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/domain/usecases/update_group_usecase.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TuyaCameraBloc extends Bloc<TuyaCameraEvent, TuyaCameraState> {
  final GetDeviceByIdUseCase getDeviceByIdUseCase;
  final GetAllDevicesUseCase getAllDevicesUseCase;
  final SetDpValueUseCase setDpsValueUsecase;
  final GetCurrentHomeIdUseCase getCurrentHomeIdUseCase;
  final GetMotionSensitivityUseCase getSensivityUsecase;
  final SetMotionSensitivityUseCase setSensivityUsecase;
  final SetDpJsonValueUseCase setDpJsonValueUseCase;
  final TuyaCameraRepository repository;
  final GetDpJsonValueUseCase getDpJsonValueUseCase;
  final GetWifiSignalStrengthUseCase getWifiSignalStrengthUseCase;
  final CreateGroupUseCase createGroupUseCase;
  final UpdateGroupUseCase updateGroupUseCase;
  final AddOrUpdateGroupUseCase addOrUpdateGroupUseCase;

  // ! ================================================= BIZ BUNDLE ==================================================
  final FetchDeviceListBizUseCase fetchDeviceListBizUseCase;
  final DismissGroupBizUseCase dismissGroupBizUseCase;
  final CreateOrUpdateGroupBizUseCase createOrUpdateGroupBizUseCase;
  final UpdateGroupBizUseCase updateGroupBizUseCase;
  // ! ================================================ BIZ BUNDLE ==================================================

  // Note: đã loại bỏ cache/local subscriptions để đơn giản hoá Bloc
  // Cache cho danh sách thiết bị được chia sẻ để tránh gọi native quá thường xuyên
  List<shared_entity.SharedDeviceEntity>? _sharedDevicesCache;
  DateTime? _sharedDevicesCacheTime;
  static const Duration _sharedDevicesTtl = Duration(seconds: 60);
  Future<List<shared_entity.SharedDeviceEntity>>? _sharedDevicesInFlight;

  // Deduplicate _loadDevices khi nhiều event bắn liên tiếp
  Future<void>? _loadDevicesInFlight;

  TuyaCameraBloc({
    required this.getDeviceByIdUseCase,
    required this.getSensivityUsecase,
    required this.setSensivityUsecase,
    required this.getAllDevicesUseCase,
    required this.setDpsValueUsecase,
    required this.getCurrentHomeIdUseCase,
    required this.repository,
    required this.setDpJsonValueUseCase,
    required this.getDpJsonValueUseCase,
    required this.getWifiSignalStrengthUseCase,
    required this.createGroupUseCase,
    required this.updateGroupUseCase,
    required this.addOrUpdateGroupUseCase,
    // ! ================================================= BIZ BUNDLE ==================================================
    required this.fetchDeviceListBizUseCase,
    required this.dismissGroupBizUseCase,
    required this.createOrUpdateGroupBizUseCase,
    required this.updateGroupBizUseCase,
    // required this.updateThumbnailUseCase,
  }) : super(TuyaCameraInitial()) {
    on<GetDeviceByIdEvent>(_onGetDeviceById);
    on<GetAllDevicesEvent>(_onGetAllDevices);
    on<RefreshDevicesEvent>(_onRefreshDevices); // Thêm lại event này
    on<DeleteDeviceEvent>(_onDeleteDevice);
    on<SetDpValueEvent>(_onSetDpValue);
    on<ClearCacheEvent>(_onClearCache); // Thêm event clear cache
    on<GetCurrentHomeIdEvent>(_onGetCurrentHomeId); // 🆕 Thêm handler cho homeId
    on<MotionSensStarted>(_onStart);
    on<MotionSensChanged>(_onChange);
    on<SetDpJsonValueEvent>(_onSetDpJsonValue);
    on<GetDpJsonValueEvent>(_onGetDpJsonValue);
    on<GetWifiSignalStrengthEvent>(_onGetWifiSignalStrength);
    on<CreateGroupEvent>(_onCreateGroup);
    on<UpdateGroupEvent>(_onUpdateGroup); // 🆕
    on<AddOrUpdateGroupEvent>(_onAddOrUpdateGroup);
    // ! ================================================= BIZ BUNDLE ==================================================
    on<FetchDeviceListBizEvent>(_onFetchDeviceListBiz);
    on<DismissGroupBizEvent>(_onDismissGroupBiz);
    on<CreateOrUpdateGroupBizEvent>(_onCreateOrUpdateGroupBiz);
    on<UpdateGroupBizEvent>(_onUpdateGroupBizBiz);
    // ! ================================================ BIZ BUNDLE ==================================================
  }

  Future<void> _onGetDeviceById(GetDeviceByIdEvent event, Emitter<TuyaCameraState> emit) async {
    debugPrint("📥 GetDeviceByIdEvent received: ${event.devId}");

    try {
      emit(DeviceByIdLoading());

      final device = await getDeviceByIdUseCase(event.devId);

      if (device != null) {
        emit(DeviceByIdLoaded(device));
      } else {
        emit(DeviceByIdNotFound(event.devId));
      }
    } catch (e) {
      debugPrint('Error getting device by id: $e');
      emit(TuyaCameraError('tuya_get_device_error'));
    }
  }

  Future<void> _onGetAllDevices(GetAllDevicesEvent event, Emitter<TuyaCameraState> emit) async {
    // Chống spam: nếu đang tải thì chờ kết quả hiện tại
    if (_loadDevicesInFlight != null) {
      await _loadDevicesInFlight;
      return;
    }
    emit(TuyaCameraLoading());
    _loadDevicesInFlight = _loadDevices(emit);
    try {
      await _loadDevicesInFlight;
    } finally {
      _loadDevicesInFlight = null;
    }
  }

  Future<void> _onRefreshDevices(RefreshDevicesEvent event, Emitter<TuyaCameraState> emit) async {
    debugPrint("🔄 Force refresh devices");
    // Bỏ qua dedupe để cho phép refresh cưỡng bức, nhưng vẫn tránh overlap
    if (_loadDevicesInFlight != null) {
      await _loadDevicesInFlight;
      return;
    }
    emit(TuyaCameraLoading());
    _loadDevicesInFlight = _loadDevices(emit, forceRefreshShared: true);
    try {
      await _loadDevicesInFlight;
    } finally {
      _loadDevicesInFlight = null;
    }
  }

  Future<void> _onDeleteDevice(DeleteDeviceEvent event, Emitter<TuyaCameraState> emit) async {
    try {
      emit(TuyaCameraLoading());

      // TODO: Implement delete device logic
      await repository.deleteDevice(event.devId);

      emit(DeviceDeleted(event.devId));
    } catch (e) {
      debugPrint('Error deleting device: $e');
      emit(TuyaCameraError('tuya_delete_device_error'));
    }
  }

  Future<void> _onSetDpValue(SetDpValueEvent event, Emitter<TuyaCameraState> emit) async {
    try {
      debugPrint("🔧 SetDpValueEvent received: ${event.deviceId} - ${event.dpCode} = ${event.value}");
      emit(TuyaCameraLoading());

      final success = await setDpsValueUsecase(event.deviceId, event.dpCode, event.value);

      if (success) {
        emit(TuyaCameraDpSetSuccess());
      } else {
        emit(TuyaCameraError('tuya_set_dp_failed'));
      }
    } catch (e) {
      debugPrint('Error setting DP value: $e');
      emit(TuyaCameraError('tuya_set_dp_error'));
    }
  }

  Future<void> _onClearCache(ClearCacheEvent event, Emitter<TuyaCameraState> emit) async {
    // Không còn cache để clear, vẫn phát sự kiện để UI có thể lắng nghe nếu cần
    debugPrint("🧹 ClearCacheEvent received (no-op)");
    emit(TuyaCacheCleared());
  }

  /// 🆕 Handler cho GetCurrentHomeIdEvent
  Future<void> _onGetCurrentHomeId(GetCurrentHomeIdEvent event, Emitter<TuyaCameraState> emit) async {
    try {
      debugPrint("🏠 GetCurrentHomeIdEvent received");
      emit(GettingCurrentHomeId());
      final homeId = await getCurrentHomeIdUseCase();
      debugPrint("🏠 Fetched homeId: $homeId");
      if (homeId != null) {
        debugPrint("✅ HomeId loaded: $homeId");
        emit(CurrentHomeIdLoaded(homeId));
      } else {
        debugPrint("❌ No home found");
        emit(NoHomeFound());
      }
    } catch (e) {
      debugPrint("❌ Error getting homeId: $e");
      emit(GetCurrentHomeIdError('tuya_get_home_id_error'));
    }
  }

  Future<void> _onStart(MotionSensStarted e, Emitter emit) async {
    emit(MotionSensLoading());
    try {
      final lv = await getSensivityUsecase(e.devId) ?? 1;
      emit(MotionSensLoaded(lv));
    } catch (err) {
      emit(MotionSensError(err.toString()));
    }
  }

  Future<void> _onChange(MotionSensChanged e, Emitter emit) async {
    final cur = state;
    if (cur is MotionSensLoaded) {
      emit(MotionSensLoaded(e.level)); // optimistic
      final ok = await setSensivityUsecase(e.devId, e.level);
      if (!ok) {
        // rollback nếu cần:
        emit(MotionSensLoaded(cur.level));
      }
    }
  }

  Future<void> _onCreateGroup(CreateGroupEvent event, Emitter<TuyaCameraState> emit) async {
    emit(GroupCreating());
    try {
      final res = await createGroupUseCase(
        homeId: event.homeId,
        productId: event.productId,
        name: event.name,
        deviceIds: event.deviceIds,
      );
      emit(GroupCreated(res));
    } catch (e) {
      debugPrint("Error creating group: $e");
      emit(GroupError("tuya_create_group_error"));
    }
  }

  Future<void> _onUpdateGroup(UpdateGroupEvent event, Emitter<TuyaCameraState> emit) async {
    emit(GroupUpdating());
    try {
      final ok = await updateGroupUseCase(groupId: event.groupId, deviceIds: event.deviceIds);
      if (ok) {
        emit(GroupUpdated());
      } else {
        emit(GroupError("tuya_update_group_failed"));
      }
    } catch (e) {
      debugPrint("Error updating group: $e");
      emit(GroupError("tuya_update_group_error"));
    }
  }

  Future<void> _onFetchDeviceListBiz(FetchDeviceListBizEvent event, Emitter<TuyaCameraState> emit) async {
    emit(GroupBizOperationInProgress());
    try {
      final result = await fetchDeviceListBizUseCase(homeId: event.homeId, devId: event.devId);
      emit(GroupBizOperationSuccess(result));
    } catch (e) {
      debugPrint("Error fetchDeviceListBiz: $e");
      emit(GroupBizOperationFailure("tuya_fetch_device_list_error"));
    }
  }

  Future<void> _onDismissGroupBiz(DismissGroupBizEvent event, Emitter<TuyaCameraState> emit) async {
    emit(GroupBizOperationInProgress());
    try {
      final ok = await dismissGroupBizUseCase(homeId: event.homeId, groupId: event.groupId);
      if (ok) {
        emit(GroupBizOperationSuccess({"dismissed": true, "groupId": event.groupId}));
      } else {
        emit(GroupBizOperationFailure("tuya_dismiss_group_failed"));
      }
    } catch (e) {
      debugPrint("Error dismissGroupBiz: $e");
      emit(GroupBizOperationFailure("tuya_dismiss_group_error"));
    }
  }

  Future<void> _onCreateOrUpdateGroupBiz(CreateOrUpdateGroupBizEvent event, Emitter<TuyaCameraState> emit) async {
    emit(GroupBizOperationInProgress());
    try {
      final result = await createOrUpdateGroupBizUseCase(
        homeId: event.homeId,
        devId: event.devId,
        deviceIds: event.deviceIds,
      );
      emit(GroupBizOperationSuccess(result));
    } catch (e) {
      debugPrint("Error createOrUpdateGroupBiz: $e");
      emit(GroupBizOperationFailure("tuya_create_update_group_error"));
    }
  }

  Future<void> _onUpdateGroupBizBiz(UpdateGroupBizEvent event, Emitter<TuyaCameraState> emit) async {
    emit(GroupBizOperationInProgress());
    try {
      final result = await updateGroupBizUseCase(
        homeId: event.homeId,
        groupId: event.groupId,
        deviceIds: event.deviceIds,
      );
      emit(GroupBizOperationSuccess(result));
    } catch (e) {
      debugPrint("Error updateGroupBiz: $e");
      emit(GroupBizOperationFailure("tuya_update_group_biz_error"));
    }
  }
}

// ==================== Helpers ====================

class _SharedDevicesIndex {
  final Set<String> sharedIds;
  final Map<String, shared_entity.SharedDeviceEntity> byId;
  final Map<String, String?> idToName;
  const _SharedDevicesIndex({required this.sharedIds, required this.byId, required this.idToName});
}

extension on TuyaCameraBloc {
  Future<void> _loadDevices(Emitter<TuyaCameraState> emit, {bool forceRefreshShared = false}) async {
    try {
      final devices = await getAllDevicesUseCase();
      final List<TuyaCameraModel> sharedDevices = [];

      final merged = [...devices, ...sharedDevices];
      emit(TuyaCameraLoaded(devices: merged));
    } catch (e) {
      debugPrint('Error loading devices: $e');
      emit(TuyaCameraError('tuya_load_devices_error'));
    }
  }

  _SharedDevicesIndex _buildSharedIndex(List<shared_entity.SharedDeviceEntity> sharedDevices) {
    final Set<String> sharedIds = sharedDevices.map((e) => e.devId).whereType<String>().toSet();
    final Map<String, shared_entity.SharedDeviceEntity> byId = {
      for (final s in sharedDevices)
        if (s.devId != null) s.devId!: s,
    };
    final Map<String, String?> idToName = {
      for (final s in sharedDevices)
        if (s.devId != null) s.devId!: s.name,
    };
    return _SharedDevicesIndex(sharedIds: sharedIds, byId: byId, idToName: idToName);
  }

  Future<void> _onSetDpJsonValue(SetDpJsonValueEvent event, Emitter emit) async {
    emit(TuyaCameraLoading());
    try {
      final ok = await setDpJsonValueUseCase(event.dps, event.deviceId);
      debugPrint("setDpValue (${event.dps}):::: $ok");
      if (ok) {
        emit(TuyaCameraJsonSetSuccess());
      } else {
        emit(TuyaCameraError('tuya_set_dp_json_failed'));
      }
    } catch (e) {
      debugPrint('Error setting DP JSON: $e');
      emit(TuyaCameraError('tuya_set_dp_json_error'));
    }
  }

  Future<void> _onGetDpJsonValue(GetDpJsonValueEvent event, Emitter<TuyaCameraState> emit) async {
    emit(DpJsonLoading());
    try {
      final value = await getDpJsonValueUseCase(event.devId, event.dpCode);
      if (value != null) {
        emit(DpJsonValueLoaded(value, event.dpCode));
      } else {
        emit(DpJsonValueNotFound());
      }
    } catch (e) {
      debugPrint('Error getting DP JSON: $e');
      emit(TuyaCameraError('tuya_get_dp_json_error'));
    }
  }

  Future<void> _onGetWifiSignalStrength(GetWifiSignalStrengthEvent event, Emitter<TuyaCameraState> emit) async {
    emit(TuyaCameraLoading());
    try {
      final res = await getWifiSignalStrengthUseCase(event.deviceId);
      if (res != null && res.success && (res.signalStrength != null)) {
        emit(
          WifiSignalStrengthLoaded(
            deviceId: event.deviceId,
            signalStrength: res.signalStrength!,
            ssid: res.ssid, // có thể là "Unknown"
          ),
        );
      } else {
        emit(WifiSignalStrengthError(deviceId: event.deviceId, message: 'tuya_wifi_signal_failed'));
      }
    } catch (e) {
      debugPrint('Error getting WiFi signal: $e');
      emit(TuyaCameraError('tuya_wifi_signal_error'));
    }
  }

  Future<void> _onAddOrUpdateGroup(AddOrUpdateGroupEvent event, Emitter<TuyaCameraState> emit) async {
    emit(GroupOperationInProgress());
    try {
      final result = await addOrUpdateGroupUseCase(
        homeId: event.homeId,
        productId: event.productId,
        name: event.name,
        deviceIds: event.deviceIds,
      );
      emit(GroupOperationSuccess(result));
    } catch (e) {
      debugPrint('Error addOrUpdateGroup: $e');
      emit(GroupOperationFailure("tuya_add_update_group_error"));
    }
  }
}
