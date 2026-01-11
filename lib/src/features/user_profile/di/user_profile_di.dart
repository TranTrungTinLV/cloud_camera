import 'package:camera_app/src/features/auth/domain/usecases/cancel_account_usecase.dart';
import 'package:camera_app/src/features/user_profile/data/datasources/user_profile_remote_datasource.dart';
import 'package:camera_app/src/features/user_profile/data/repositories/user_profile_repository_impl.dart';
import 'package:camera_app/src/features/user_profile/domain/repositories/user_profile_repository.dart';
import 'package:camera_app/src/features/user_profile/domain/usecases/delete_user.dart';
import 'package:camera_app/src/features/user_profile/domain/usecases/get_user_info.dart';
import 'package:camera_app/src/features/user_profile/domain/usecases/set_user_location.dart';
import 'package:camera_app/src/features/user_profile/domain/usecases/update_user.dart';
import 'package:camera_app/src/features/user_profile/domain/usecases/update_user_nickname.dart';
import 'package:camera_app/src/features/user_profile/presentation/bloc/user_profile_bloc.dart';
import 'package:get_it/get_it.dart';

/// Dependency Injection cho User Profile Feature
class UserProfileDI {
  static final GetIt _getIt = GetIt.instance;

  /// Khởi tạo tất cả dependencies cho User Profile feature
  static void init() {
    // Data Sources
    _getIt.registerLazySingleton<UserProfileRemoteDataSource>(() => UserProfileRemoteDataSourceImpl());

    // Repositories
    _getIt.registerLazySingleton<UserProfileRepository>(() => UserProfileRepositoryImpl(remoteDataSource: _getIt()));

    // Use Cases
    _getIt.registerLazySingleton(() => UpdateUser(_getIt()));
    _getIt.registerLazySingleton(() => DeleteUser(_getIt()));
    _getIt.registerLazySingleton(() => UpdateUserNickname(_getIt()));
    _getIt.registerLazySingleton(() => GetUserInfo(_getIt()));
    _getIt.registerLazySingleton(() => SetUserLocation(_getIt()));
    _getIt.registerLazySingleton(() => CancelAccount(_getIt()));

    // Cross-feature dependency - CreateHomeManagementUsecase from add_device_camera
    // _getIt.registerLazySingleton(() => CreateHomeManagementUsecase(_getIt()));

    // Blocs
    _getIt.registerFactory(
      () => UserProfileBloc(
        updateUser: _getIt(),
        deleteUser: _getIt(),
        updateUserNickname: _getIt(),
        getUserInfo: _getIt(),
        setUserLocation: _getIt(),
        // createHomeManagementUseCase: _getIt(),
      ),
    );
  }

  /// Lấy UserProfileBloc
  static UserProfileBloc get userProfileBloc => _getIt<UserProfileBloc>();

  /// Lấy UserProfileRepository
  static UserProfileRepository get userProfileRepository => _getIt<UserProfileRepository>();

  /// Lấy GetUserInfo UseCase
  static GetUserInfo get getUserInfo => _getIt<GetUserInfo>();

  /// Lấy UpdateUser UseCase
  static UpdateUser get updateUser => _getIt<UpdateUser>();

  /// Lấy DeleteUser UseCase
  static DeleteUser get deleteUser => _getIt<DeleteUser>();

  /// Xóa tất cả dependencies
  static void dispose() {
    // Unregister data sources
    _getIt.unregister<UserProfileRemoteDataSource>();

    // Unregister repositories
    _getIt.unregister<UserProfileRepository>();

    // Unregister use cases
    _getIt.unregister<UpdateUser>();
    _getIt.unregister<DeleteUser>();
    _getIt.unregister<UpdateUserNickname>();
    _getIt.unregister<GetUserInfo>();
    _getIt.unregister<SetUserLocation>();
    _getIt.unregister<CancelAccount>();

    // _getIt.unregister<CreateHomeManagementUsecase>();

    // Unregister blocs
    _getIt.unregister<UserProfileBloc>();
  }
}
