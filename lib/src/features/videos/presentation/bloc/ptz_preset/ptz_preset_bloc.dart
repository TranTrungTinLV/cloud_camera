import 'package:bloc/bloc.dart';
import 'package:camera_app/src/features/videos/domain/entities/preset_item.dart';
import 'package:camera_app/src/features/videos/domain/usecases/ptz_preset/check_support_collection_point_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/ptz_preset/delete_preset_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/ptz_preset/get_preset_list_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/ptz_preset/goto_preset_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/ptz_preset/rename_preset_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/ptz_preset/set_cruise_mode_usecase.dart';
import 'package:camera_app/src/features/videos/domain/usecases/video_controls/set_preset_usecase.dart';
import 'package:flutter/foundation.dart';

part 'ptz_preset_event.dart';
part 'ptz_preset_state.dart';

class PTZPresetBloc extends Bloc<PTZPresetEvent, PTZPresetState> {
  final SetPresetUseCase setPreset;
  final GotoPresetUseCase gotoPreset;
  final DeletePresetUseCase deletePreset;
  final String did;
  final int channel;
  final GetPresetListUseCase getPresetList;
  final SetCruiseModeUseCase setCruiseModeUseCase;
  final CheckSupportCollectionPointUseCase checkSupport;
  final RenamePresetUseCase renamePreset;
  PTZPresetBloc({
    required this.setPreset,
    required this.gotoPreset,
    required this.deletePreset,
    required this.did,
    required this.getPresetList,
    required this.setCruiseModeUseCase,
    required this.checkSupport,
    required this.renamePreset,
    this.channel = 0,
  }) : super(PTZPresetInitial()) {
    on<SetPresetEvent>(_onSetPreset);
    on<GotoPresetEvent>(_onGotoPreset);
    on<LoadPresetListEvent>(_onLoadPresetList);
    on<SetCruiseModeEvent>(_onStopCruise);
    on<DeletePresetEvent>(_onDeletePreset);
    on<RenamePresetEvent>(_onRenamePreset);
    on<CheckSupportEvent>(_onCheckSupport);
  }

  Future<void> _onSetPreset(SetPresetEvent event, Emitter<PTZPresetState> emit) async {
    emit(PTZPresetLoading());
    try {
      // Bước 1: Gọi native để thêm collection point
      await setPreset(did, channel, event.name);

      // Bước 2: Delay ngắn để SDK cập nhật danh sách
      await Future.delayed(const Duration(milliseconds: 500));

      // Bước 3: Reload danh sách trực tiếp (không dispatch event mới)
      final list = await getPresetList(did, 0);
      final presets = list.map((m) => PresetItem.fromMap(Map<String, dynamic>.from(m))).toList();

      // Bước 4: Emit state mới với danh sách đã cập nhật
      emit(PTZPresetListLoaded(presets, message: "ptz_preset_saved"));
    } catch (e) {
      emit(SetPTZPresetFailure("ptz_add_preset_error"));
    }
  }

  Future<void> _onGotoPreset(GotoPresetEvent event, Emitter<PTZPresetState> emit) async {
    try {
      await gotoPreset(did, channel, event.item);
      final list = await getPresetList(did, channel);
      final presets = list.map((m) => PresetItem.fromMap(Map<String, dynamic>.from(m))).toList();
      emit(PTZPresetListLoaded(presets, message: "ptz_goto_preset_success"));
    } catch (e) {
      emit(PTZPresetFailure("ptz_goto_preset_error"));
    }
  }

  Future<void> _onLoadPresetList(LoadPresetListEvent event, Emitter<PTZPresetState> emit) async {
    emit(PTZPresetLoading());
    try {
      final list = await getPresetList(did, 0);
      final presets = list.map((m) => PresetItem.fromMap(Map<String, dynamic>.from(m))).toList();
      emit(PTZPresetListLoaded(presets, message: event.message));
    } catch (e, stackTrace) {
      emit(PTZPresetFailure("ptz_load_preset_error"));
    }
  }

  Future<void> _onStopCruise(SetCruiseModeEvent event, Emitter<PTZPresetState> emit) async {
    try {
      await setCruiseModeUseCase();
      final list = await getPresetList(did, channel);
      final presets = list.map((m) => PresetItem.fromMap(Map<String, dynamic>.from(m))).toList();
      emit(PTZPresetListLoaded(presets, message: 'ptz_cruise_stopped'));
    } catch (e) {
      emit(PTZPresetFailure('ptz_stop_cruise_error'));
    }
  }

  Future<void> _onDeletePreset(DeletePresetEvent event, Emitter<PTZPresetState> emit) async {
    emit(PTZPresetLoading());
    try {
      await deletePreset(did, [event.item]);
      await Future.delayed(const Duration(milliseconds: 500));
      final list = await getPresetList(did, 0);
      final presets = list.map((m) => PresetItem.fromMap(Map<String, dynamic>.from(m))).toList();
      emit(PTZPresetListLoaded(presets, message: "ptz_preset_deleted"));
    } catch (e) {
      emit(DeletePTZPresetFailure("ptz_delete_preset_error"));
    }
  }

  Future<void> _onRenamePreset(RenamePresetEvent event, Emitter<PTZPresetState> emit) async {
    emit(PTZPresetLoading());
    try {
      await renamePreset(did, event.item, event.newName);
      await Future.delayed(const Duration(milliseconds: 500));
      final list = await getPresetList(did, 0);
      final presets = list.map((m) => PresetItem.fromMap(Map<String, dynamic>.from(m))).toList();
      emit(PTZPresetListLoaded(presets, message: "ptz_rename_preset_success"));
    } catch (e) {
      emit(RenamePTZPresetFailure("ptz_rename_preset_error"));
    }
  }

  Future<void> _onCheckSupport(CheckSupportEvent event, Emitter<PTZPresetState> emit) async {
    try {
      final isSupported = await checkSupport(did);
      emit(PTZSupportLoaded(isSupported));
    } catch (e) {
      debugPrint('❌ [PTZPresetBloc] Error checking support: $e');
      emit(PTZSupportLoaded(false));
    }
  }
}
