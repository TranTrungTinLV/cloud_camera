import 'package:camera_app/src/features/notifications/data/datasources/notifications_remote_datasource.dart';
import 'package:camera_app/src/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:camera_app/src/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:camera_app/src/features/notifications/domain/usecases/get_push_status.dart';
import 'package:camera_app/src/features/notifications/domain/usecases/set_push_status.dart';
import 'package:camera_app/src/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:get_it/get_it.dart';

/// Dependency Injection cho Notifications Feature
class NotificationsDI {
  static final GetIt _getIt = GetIt.instance;

  /// Khởi tạo tất cả dependencies cho Notifications feature
  static void init() {
    // Data Sources
    _getIt.registerLazySingleton<NotificationsRemoteDataSource>(() => NotificationsRemoteDataSourceImpl());

    // Repositories
    _getIt.registerLazySingleton<NotificationsRepository>(
      () => NotificationsRepositoryImpl(remoteDataSource: _getIt()),
    );

    // Use Cases
    _getIt.registerLazySingleton(() => GetPushStatus(_getIt()));
    _getIt.registerLazySingleton(() => SetPushStatus(_getIt()));

    // Blocs
    _getIt.registerFactory(() => NotificationsBloc(repository: _getIt()));
  }

  /// Lấy NotificationsBloc
  static NotificationsBloc get notificationsBloc => _getIt<NotificationsBloc>();

  /// Lấy NotificationsRepository
  static NotificationsRepository get notificationsRepository => _getIt<NotificationsRepository>();

  /// Lấy GetPushStatus UseCase
  static GetPushStatus get getPushStatus => _getIt<GetPushStatus>();

  /// Lấy SetPushStatus UseCase
  static SetPushStatus get setPushStatus => _getIt<SetPushStatus>();

  /// Xóa tất cả dependencies
  static void dispose() {
    // Unregister data sources
    _getIt.unregister<NotificationsRemoteDataSource>();

    // Unregister repositories
    _getIt.unregister<NotificationsRepository>();

    // Unregister use cases
    _getIt.unregister<GetPushStatus>();
    _getIt.unregister<SetPushStatus>();

    // Unregister blocs
    _getIt.unregister<NotificationsBloc>();
  }
}
