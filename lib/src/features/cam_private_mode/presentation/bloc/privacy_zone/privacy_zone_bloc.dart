import 'package:bloc/bloc.dart';
import 'package:camera_app/src/features/cam_private_mode/domain/entities/sleep_now.dart';
import 'package:camera_app/src/features/cam_private_mode/domain/usecases/sleep_now.dart';

part 'privacy_zone_event.dart';
part 'privacy_zone_state.dart';

class PrivacyZoneBloc extends Bloc<PrivacyZoneEvent, PrivacyZoneState> {
  final CheckPrivacySupport checkPrivacySupport;
  final TogglePrivacyZone togglePrivacyZone;

  PrivacyZoneBloc({required this.checkPrivacySupport, required this.togglePrivacyZone}) : super(PrivacyZoneInitial()) {
    on<LoadPrivacyZoneStatus>(_onLoad);
    on<TogglePrivacyZoneEvent>(_onToggle);
  }

  Future<void> _onLoad(LoadPrivacyZoneStatus event, Emitter<PrivacyZoneState> emit) async {
    emit(PrivacyZoneLoading());
    try {
      final result = await checkPrivacySupport(event.deviceId);
      emit(PrivacyZoneLoaded(result));
    } catch (_) {
      emit(PrivacyZoneError("privacy_zone_check_error"));
    }
  }

  Future<void> _onToggle(TogglePrivacyZoneEvent event, Emitter<PrivacyZoneState> emit) async {
    try {
      await togglePrivacyZone(event.deviceId, event.enable);
      final updated = await checkPrivacySupport(event.deviceId);
      emit(PrivacyZoneLoaded(updated, message: event.enable ? "privacy_zone_enabled" : "privacy_zone_disabled"));
    } catch (_) {
      emit(PrivacyZoneError("privacy_zone_toggle_error"));
    }
  }
}
