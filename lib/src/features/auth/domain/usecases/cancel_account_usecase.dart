import 'package:camera_app/src/features/auth/domain/repositories/auth_repository.dart';

class CancelAccount {
  final AuthRepository repository;

  CancelAccount(this.repository);

  Future<void> call() async {
    return await repository.cancelAccount();
  }
}
