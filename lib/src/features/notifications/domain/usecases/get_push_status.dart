import '../repositories/notifications_repository.dart';

class GetPushStatus {
  final NotificationsRepository repository;

  GetPushStatus(this.repository);

  Future<bool> call() async {
    return await repository.getPushStatus();
  }
}
