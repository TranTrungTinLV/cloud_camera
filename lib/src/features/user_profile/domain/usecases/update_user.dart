import 'package:camera_app/src/features/auth/domain/entities/user.dart';
import 'package:camera_app/src/features/user_profile/domain/repositories/user_profile_repository.dart';

class UpdateUser {
  final UserProfileRepository repository;
  UpdateUser(this.repository);
  Future<User> call(User user) => repository.updateUser(user);
}
