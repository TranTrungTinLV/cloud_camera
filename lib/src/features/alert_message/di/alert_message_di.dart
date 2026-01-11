import 'package:camera_app/src/features/alert_message/data/datasources/alert_message_remote_data_source.dart';
import 'package:camera_app/src/features/alert_message/data/repositories/alert_message_repository_impl.dart';
import 'package:camera_app/src/features/alert_message/domain/repositories/alert_message_repository.dart';
import 'package:camera_app/src/features/alert_message/domain/usecases/usecases.dart';
import 'package:camera_app/src/features/alert_message/presentation/bloc/alert_bloc.dart';
import 'package:get_it/get_it.dart';

class AlertMessageDI {
  static final GetIt _getIt = GetIt.instance;

  static void init() {
    _getIt.registerLazySingleton<AlertMessageRemoteDataSource>(() => AlertMessageRemoteDataSourceImpl());
    _getIt.registerLazySingleton<AlertMessageRepository>(() => AlertMessageRepositoryImpl(_getIt()));

    _getIt.registerLazySingleton(() => GetAlertDaysUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetAlertListForDayUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetAlertClassificationsUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetAllMessagesUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetMessagesByDeviceIdUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetMessagesByMsgSrcIdUseCase(_getIt()));
    _getIt.registerLazySingleton(() => GetDecryptedImageUsecase(_getIt()));
    _getIt.registerLazySingleton(() => BulkDeleteMessagesUseCase(_getIt()));
    _getIt.registerLazySingleton(() => DeleteMessageByIdsUseCase(_getIt()));
    _getIt.registerLazySingleton(() => MarkMessageAsReadUseCase(_getIt()));
    _getIt.registerFactory(
      () => AlertBloc(
        getDays: _getIt(),
        getAlerts: _getIt(),
        getTypes: _getIt(),
        getAllMessages: _getIt(),
        getMessagesByDeviceId: _getIt(),
        getMessagesByMsgSrcId: _getIt(),
        getDecryptedImage: _getIt(),
        bulkDeleteMessages: _getIt(),
        deleteMessageByIds: _getIt(),
        markMessageAsRead: _getIt(),
      ),
    );
  }

  static void dispose() {
    _getIt.unregister<AlertMessageRemoteDataSource>();
    _getIt.unregister<AlertMessageRepository>();
    _getIt.unregister<GetAlertDaysUseCase>();
    _getIt.unregister<GetAlertListForDayUseCase>();
    _getIt.unregister<GetAlertClassificationsUseCase>();
    _getIt.unregister<GetAllMessagesUseCase>();
    _getIt.unregister<GetMessagesByDeviceIdUseCase>();
    _getIt.unregister<GetDecryptedImageUsecase>();
    _getIt.unregister<AlertBloc>();
  }
}
