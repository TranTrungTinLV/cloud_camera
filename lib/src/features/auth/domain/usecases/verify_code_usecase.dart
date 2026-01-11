import 'package:camera_app/src/features/auth/domain/repositories/auth_repository.dart';

class VerifyCodeUseCase {
  final AuthRepository repository;
  VerifyCodeUseCase(this.repository);

  Future<void> call(String email, String countryCode, String code, int type) {
    return repository.verifyCode(email, countryCode, code, type);
  }
}
