import 'package:camera_app/src/core/blocs/app_initialization_bloc.dart';
import 'package:camera_app/src/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:camera_app/src/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:camera_app/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:camera_app/src/features/auth/domain/usecases/auto_login.dart';
import 'package:camera_app/src/features/auth/domain/usecases/complete_registration.dart';
import 'package:camera_app/src/features/auth/domain/usecases/facebook_login_user.dart';
import 'package:camera_app/src/features/auth/domain/usecases/google_login_user.dart';
import 'package:camera_app/src/features/auth/domain/usecases/apple_login_user.dart';
import 'package:camera_app/src/features/auth/domain/usecases/login_user.dart';
import 'package:camera_app/src/features/auth/domain/usecases/logout_user.dart';
import 'package:camera_app/src/features/auth/domain/usecases/register_user.dart';
import 'package:camera_app/src/features/auth/domain/usecases/reset_password.dart';
import 'package:camera_app/src/features/auth/domain/usecases/send_verifyCode_use_case.dart';
import 'package:camera_app/src/features/auth/domain/usecases/verify_code_usecase.dart';
import 'package:camera_app/src/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:get_it/get_it.dart';

/// Dependency Injection cho Auth Feature
class AuthDI {
  static final GetIt _getIt = GetIt.instance;

  /// Khởi tạo tất cả dependencies cho Auth feature
  static void init() {
    // Data Sources
    _getIt.registerLazySingleton<AuthRemoteDatasource>(() => AuthRemoteDatasourceImpl());

    // Repositories
    _getIt.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(_getIt()));

    // Use Cases
    _getIt.registerLazySingleton(() => AutoLogin(_getIt()));
    _getIt.registerLazySingleton(() => LoginUser(_getIt()));
    _getIt.registerLazySingleton(() => LogoutAccountUseCase(_getIt()));
    _getIt.registerLazySingleton(() => RegisterUser(_getIt()));
    _getIt.registerLazySingleton(() => CompleteRegistration(_getIt()));
    _getIt.registerLazySingleton(() => SendVerifyCodeUseCase(_getIt()));
    _getIt.registerLazySingleton(() => VerifyCodeUseCase(_getIt()));
    _getIt.registerLazySingleton(() => ResetPassword(_getIt()));
    _getIt.registerLazySingleton(() => FacebookLoginUser(_getIt()));
    _getIt.registerLazySingleton(() => GoogleLoginUser(_getIt()));
    _getIt.registerLazySingleton(() => AppleLoginUser(_getIt()));

    // Blocs
    _getIt.registerFactory(
      () => AuthBloc(
        autoLogin: _getIt(),
        loginUser: _getIt(),
        logoutUser: _getIt(),
        registerUser: _getIt(),
        completeRegistration: _getIt(),
        resetPassword: _getIt(),
        sendVerifyCodeUseCase: _getIt(),
        verifyCodeTuYa: _getIt(),
        cancelAccount: _getIt(),
        facebookLoginUser: _getIt(),
        googleLoginUser: _getIt(),
        appleLoginUser: _getIt(),
      ),
    );

    // App Initialization Bloc
    _getIt.registerLazySingleton(() => AppInitializationBloc(autoLogin: _getIt()));
  }

  /// Lấy AuthBloc
  static AuthBloc get authBloc => _getIt<AuthBloc>();

  /// Lấy AppInitializationBloc
  static AppInitializationBloc get appInitializationBloc => _getIt<AppInitializationBloc>();

  /// Lấy AuthRepository
  static AuthRepository get authRepository => _getIt<AuthRepository>();

  /// Lấy AutoLogin UseCase
  static AutoLogin get autoLogin => _getIt<AutoLogin>();

  /// Lấy LoginUser UseCase
  static LoginUser get loginUser => _getIt<LoginUser>();

  /// Lấy LogoutUser UseCase
  static LogoutAccountUseCase get logoutUser => _getIt<LogoutAccountUseCase>();

  /// Lấy RegisterUser UseCase
  static RegisterUser get registerUser => _getIt<RegisterUser>();

  /// Xóa tất cả dependencies
  static void dispose() {
    _getIt.unregister<AuthRemoteDatasource>();
    _getIt.unregister<AuthRepository>();
    _getIt.unregister<AutoLogin>();
    _getIt.unregister<LoginUser>();
    _getIt.unregister<LogoutAccountUseCase>();
    _getIt.unregister<RegisterUser>();
    _getIt.unregister<CompleteRegistration>();
    _getIt.unregister<SendVerifyCodeUseCase>();
    _getIt.unregister<VerifyCodeUseCase>();
    _getIt.unregister<ResetPassword>();
    _getIt.unregister<AuthBloc>();
    _getIt.unregister<AppInitializationBloc>();
  }
}
