import 'package:camera_app/src/features/auth/domain/entities/user.dart';
import 'package:camera_app/src/features/user_profile/user_profile.dart';

abstract class UserProfileState {}

class UserProfileInitial extends UserProfileState {}

class UserProfileLoading extends UserProfileState {}

class UpdateUserLoading extends UserProfileState {}

class UpdateUserLoaded extends UserProfileState {
  final User user;
  final String messageKey;
  UpdateUserLoaded(this.user, {this.messageKey = 'update_user_success'});
}

class DeleteUserLoading extends UserProfileState {}

class DeleteUserLoaded extends UserProfileState {
  final String messageKey;
  DeleteUserLoaded({this.messageKey = 'delete_user_success'});
}

// ✅ States cho Tuya SDK operations
class UpdateUserNicknameLoading extends UserProfileState {}

class UpdateLocationLoading extends UserProfileState {}

class UpdateLocationLoaded extends UserProfileState {
  final String messageKey;
  UpdateLocationLoaded({this.messageKey = 'update_location_success'});
}

class UpdateUserNicknameSuccess extends UserProfileState {
  final String nickname;
  final String messageKey;
  UpdateUserNicknameSuccess(this.nickname, {this.messageKey = 'update_nickname_success'});
}

// ✅ States cho Get User Info operations
class GetUserInfoLoading extends UserProfileState {}

class GetUserInfoSuccess extends UserProfileState {
  final TuyaUserInfo userInfo; // Sử dụng dynamic để tránh import issue
  GetUserInfoSuccess(this.userInfo);
}

class UserProfileFailure extends UserProfileState {
  final String errorKey;
  final String? debugMessage; // Để debug, không hiển thị cho user
  UserProfileFailure(this.errorKey, {this.debugMessage});
}

class LogoutLoading extends UserProfileState {}

// class LogoutSuccess extends UserProfileState {
//   final String? message;
//   LogoutSuccess({this.message});
// }

class LogoutFailure extends UserProfileState {
  final String? message;
  LogoutFailure({this.message});
}
