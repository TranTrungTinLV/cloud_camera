import '../../domain/entities/notification_settings.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_remote_datasource.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDataSource remoteDataSource;

  NotificationsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<bool> getPushStatus() async {
    return await remoteDataSource.getPushStatus();
  }

  @override
  Future<void> setPushStatus(bool enable) async {
    return await remoteDataSource.setPushStatus(enable);
  }

  @override
  Future<bool> getDevicePushStatus() async {
    return await remoteDataSource.getDevicePushStatus();
  }

  @override
  Future<void> setDevicePushStatus(bool enable) async {
    return await remoteDataSource.setDevicePushStatus(enable);
  }

  @override
  Future<bool> getFamilyPushStatus() async {
    return await remoteDataSource.getFamilyPushStatus();
  }

  @override
  Future<void> setFamilyPushStatus(bool enable) async {
    return await remoteDataSource.setFamilyPushStatus(enable);
  }

  @override
  Future<bool> getNoticePushStatus() async {
    return await remoteDataSource.getNoticePushStatus();
  }

  @override
  Future<void> setNoticePushStatus(bool enable) async {
    return await remoteDataSource.setNoticePushStatus(enable);
  }

  @override
  Future<NotificationSettings> getNotificationSettings() async {
    return await remoteDataSource.getNotificationSettings();
  }
}
