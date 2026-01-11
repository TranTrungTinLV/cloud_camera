import 'package:camera_app/src/features/camera_settings/data/datasources/tracking_data_source.dart';
import 'package:camera_app/src/features/camera_settings/domain/repositories/motion_tracking_repository.dart';
import 'package:flutter/foundation.dart';

const fakeGotoPresetDuration = Duration(milliseconds: 3000);

class MotionTrackingRepositoryImpl implements MotionTrackingRepository {
  final MotionTrackingDataSource dataSource;

  MotionTrackingRepositoryImpl(this.dataSource);

  // @override
  // Future<bool> checkHumanTrackingSupport(String did) async {
  //   final res = await dataSource.sendCommand(did, 'GET /System/DeviceCap');
  //   return res.contains("PeopleTrack=true");
  // }

  // @override
  // Future<void> startTracking(String did) async {
  //   await dataSource.sendCommand(did, 'PUT /PTZ/1/Track/Start\r\n\r\nParam1=1');
  // }

  // @override
  // Future<void> stopTracking(String did) async {
  //   await dataSource.sendCommand(did, 'PUT /PTZ/1/Track/Stop\r\n\r\nParam1=1');
  // }

  // @override
  // Future<void> setPresetPosition(String did, int channel, int presetId) async {
  //   await dataSource.sendCommand(did, 'PUT /PTZ/${channel + 1}/Presets/Set\r\n\r\nParam1=$presetId');
  // }

  // @override
  // Future<void> goToPreset(String did, int channel, int presetId) async {
  //   await dataSource.sendCommand(did, 'PUT /PTZ/${channel + 1}/Presets/Goto\r\n\r\nParam1=$presetId');

  //  await sendCommand(did, 'PTZ/$channel/$direction/$speed/$durationMs/start');
  // await Future.delayed(Duration(milliseconds: durationMs));
  // await sendCommand(did, 'PTZ/$channel/$direction/$speed/$durationMs/stop');
  // }

  @override
  Future<bool> checkHumanTrackingSupport(String did) async {
    await Future.delayed(Duration(milliseconds: 200));
    return true;
  }

  @override
  Future<void> startTracking(String did) async {
    await Future.delayed(Duration(milliseconds: 200));
    debugPrint('[Fake] Đã bật theo dõi người cho $did');
  }

  @override
  Future<void> stopTracking(String did) async {
    await Future.delayed(Duration(milliseconds: 200));
    debugPrint('[Fake] Đã tắt theo dõi người cho $did');
  }

  @override
  Future<void> setPresetPosition(String did, int channel, int presetId) async {
    await Future.delayed(Duration(milliseconds: 200));
    debugPrint('[Fake] Set preset $presetId cho $did channel $channel');
  }

  @override
  Future<void> goToPreset(String did, int channel, int presetId, int minute) async {
    await Future.delayed(Duration(seconds: minute));
    debugPrint('[Fake] Goto preset $presetId cho $did channel $channel');
  }

  @override
  Future<void> ptzMove(String did, int channel, String direction, int speed, Duration durationMs) async {
    //  await sendCommand(did, 'PTZ/$channel/$direction/$speed/$durationMs/start');
    // await Future.delayed(Duration(milliseconds: durationMs));
    // await sendCommand(did, 'PTZ/$channel/$direction/$speed/$durationMs/stop');
    debugPrint("[Fake] PTZ move $direction start for $did");
    await Future.delayed(fakeGotoPresetDuration);
    debugPrint("[Fake] PTZ move $direction stop for $did");
  }
}
