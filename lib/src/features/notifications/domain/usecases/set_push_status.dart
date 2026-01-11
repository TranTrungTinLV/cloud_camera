import '../repositories/notifications_repository.dart';

class SetPushStatus {
  final NotificationsRepository repository;

  SetPushStatus(this.repository);

  Future<void> call(bool enable) async {
    return await repository.setPushStatus(enable);
  }
}
