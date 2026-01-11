import 'package:camera_app/src/features/user_profile/domain/repositories/user_profile_repository.dart';

/// UseCase để cập nhật nickname người dùng qua Tuya SDK
///
/// API: updateNickname:success:failure:
class UpdateUserNickname {
  final UserProfileRepository repository;

  UpdateUserNickname(this.repository);

  /// Cập nhật nickname người dùng
  ///
  /// [nickname] - Tên hiển thị mới của người dùng
  Future<void> call(String nickname) async {
    if (nickname.trim().isEmpty) {
      throw ArgumentError('Nickname không được để trống');
    }

    return await repository.updateUserNickname(nickname);
  }
}
