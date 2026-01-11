import 'package:camera_app/src/features/auth/domain/repositories/auth_repository.dart';

class LogoutAccountUseCase {
  final AuthRepository repository;

  LogoutAccountUseCase(this.repository);

  Future<void> call() async {
    return await repository.logout();
  }
}
