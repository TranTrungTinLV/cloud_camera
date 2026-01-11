import 'package:camera_app/src/features/auth/domain/repositories/auth_repository.dart';

class ResetPassword {
  final AuthRepository repository;

  ResetPassword(this.repository);

  Future<void> call(String countryCode, String email, String emailCode, String newPassword) {
    return repository.resetPassword(countryCode, email, emailCode, newPassword);
  }
}
