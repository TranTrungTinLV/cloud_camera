import 'package:camera_app/src/features/auth/domain/entities/user.dart';

abstract class UserProfileEvent {}

class UpdateUserRequested extends UserProfileEvent {
  final User user;
  UpdateUserRequested(this.user);
}

class DeleteUserRequested extends UserProfileEvent {
  final String userId;
  DeleteUserRequested(this.userId);
}

/// Event để cập nhật nickname qua Tuya SDK
class UpdateUserNicknameRequested extends UserProfileEvent {
  final String nickname;
  UpdateUserNicknameRequested(this.nickname);
}

/// Event để lấy thông tin user từ Tuya SDK
class GetUserInfoRequested extends UserProfileEvent {}

class UpdateUserLocationRequested extends UserProfileEvent {
  final String lat;
  final String lon;
  UpdateUserLocationRequested(this.lat, this.lon);
}
