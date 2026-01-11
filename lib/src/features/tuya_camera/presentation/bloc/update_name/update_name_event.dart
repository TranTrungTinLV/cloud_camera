abstract class UpdateNameEvent {}

class UpdateNameRequested extends UpdateNameEvent {
  final String deviceId;
  final String newName;
  UpdateNameRequested(this.deviceId, this.newName);
}
