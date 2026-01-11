/// -------------------------------------------------------------------------
/// 📁 app_initialization_bloc.dart
///
/// ✅ Mục đích:
/// BLoC quản lý trạng thái khởi tạo ứng dụng, bao gồm auto login.
/// Được gọi khi ứng dụng khởi động để kiểm tra session đã lưu.
///
/// ✅ Chức năng:
/// - Khởi tạo ứng dụng
/// - Thực hiện auto login
/// - Điều hướng đến màn hình phù hợp dựa trên kết quả auto login
/// -------------------------------------------------------------------------
library;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/domain/usecases/auto_login.dart';
import '../../features/auth/domain/entities/user.dart';

// Events
abstract class AppInitializationEvent {}

class AppStarted extends AppInitializationEvent {}

// States
abstract class AppInitializationState {}

class AppInitializing extends AppInitializationState {}

class AppInitialized extends AppInitializationState {
  final User? user;
  final bool isAuthenticated;

  AppInitialized({this.user, this.isAuthenticated = false});
}

class AppInitializationFailed extends AppInitializationState {
  final String error;

  AppInitializationFailed(this.error);
}

// BLoC
class AppInitializationBloc extends Bloc<AppInitializationEvent, AppInitializationState> {
  final AutoLogin autoLogin;

  AppInitializationBloc({required this.autoLogin}) : super(AppInitializing()) {
    on<AppStarted>(_onAppStarted);
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AppInitializationState> emit) async {
    try {
      emit(AppInitializing());

      final user = await autoLogin();

      if (user != null) {
        emit(AppInitialized(user: user, isAuthenticated: true));
      } else {
        emit(AppInitialized(isAuthenticated: false));
      }
    } catch (e) {
      emit(AppInitializationFailed('app_init_error'));
    }
  }
}
