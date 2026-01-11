abstract class MotionTrackingRepository {
  Future<bool> checkHumanTrackingSupport(String did);

  // ! Bắt đầu theo dõi chuyển động
  Future<void> startTracking(String did);
  Future<void> stopTracking(String did);
  //! Vị trí điều dưỡng
  Future<void> setPresetPosition(String did, int channel, int presetId);
  // ! Thời gian nghỉ
  Future<void> goToPreset(String did, int channel, int presetId, int minute);
  // !Hiệu chỉnh vị trí
  Future<void> ptzMove(String did, int channel, String direction, int speed, Duration durationMs);
}
