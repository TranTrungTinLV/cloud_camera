import 'package:camera_app/src/features/auth/domain/repositories/auth_repository.dart';

class SendVerifyCodeUseCase {
  final AuthRepository repository;
  SendVerifyCodeUseCase(this.repository);

  Future<void> call(String email, String countryCode, int type) {
    return repository.sendVerifyCode(email, countryCode, type);
  }
}
