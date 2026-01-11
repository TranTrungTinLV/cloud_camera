import 'package:camera_app/src/features/user_profile/domain/repositories/user_profile_repository.dart';

class DeleteUser {
  final UserProfileRepository repository;
  DeleteUser(this.repository);
  Future<void> call(String userId) => repository.deleteUser(userId);
}
