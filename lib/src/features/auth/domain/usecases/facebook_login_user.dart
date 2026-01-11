import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class FacebookLoginUser {
  final AuthRepository repository;

  FacebookLoginUser(this.repository);

  Future<User> call(String countryCode, String token) {
    return repository.loginFacebook(countryCode, token);
  }
}
