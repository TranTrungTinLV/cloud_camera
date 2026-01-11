import 'package:camera_app/src/features/user_profile/domain/usecases/delete_user.dart';
import 'package:camera_app/src/features/user_profile/domain/usecases/get_user_info.dart';
import 'package:camera_app/src/features/user_profile/domain/usecases/set_user_location.dart';
import 'package:camera_app/src/features/user_profile/domain/usecases/update_user.dart';
import 'package:camera_app/src/features/user_profile/domain/usecases/update_user_nickname.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'user_profile_event.dart';
import 'user_profile_state.dart';

class UserProfileBloc extends Bloc<UserProfileEvent, UserProfileState> {
  final UpdateUser updateUser;
  final DeleteUser deleteUser;
  final UpdateUserNickname updateUserNickname;
  final GetUserInfo getUserInfo;
  final SetUserLocation setUserLocation;

  // final GetTokenHomeidUsecase getTokenHomeidUsecase;
  // ! creAtHome Management
  // final CreateHomeManagementUsecase createHomeManagementUseCase;
  UserProfileBloc({
    required this.updateUser,
    required this.deleteUser,
    required this.updateUserNickname,
    required this.getUserInfo,
    required this.setUserLocation,

    // required this.createHomeManagementUseCase,
    // required this.getTokenHomeidUsecase,
  }) : super(UserProfileInitial()) {
    on<UpdateUserRequested>(_onUpdateUserRequested);
    on<DeleteUserRequested>(_onDeleteUserRequested);
    on<UpdateUserNicknameRequested>(_onUpdateUserNicknameRequested);
    on<GetUserInfoRequested>(_onGetUserInfoRequested);
    on<UpdateUserLocationRequested>(_onUpdateUserLocationRequested);
  }

  Future<void> _onUpdateUserRequested(UpdateUserRequested event, Emitter<UserProfileState> emit) async {
    emit(UpdateUserLoading());
    try {
      final user = await updateUser(event.user);
      emit(UpdateUserLoaded(user, messageKey: 'update_user_success'));
    } catch (e) {
      debugPrint("Error updating user: ${e.toString()}");
      emit(UserProfileFailure('update_user_error', debugMessage: e.toString()));
    }
  }

  Future<void> _onDeleteUserRequested(DeleteUserRequested event, Emitter<UserProfileState> emit) async {
    emit(DeleteUserLoading());
    try {
      await deleteUser(event.userId);
      emit(DeleteUserLoaded(messageKey: 'delete_user_success'));
    } catch (e) {
      debugPrint("Error deleting user: ${e.toString()}");
      emit(UserProfileFailure('delete_user_error', debugMessage: e.toString()));
    }
  }

  /// Handler cho việc cập nhật nickname qua Tuya SDK
  Future<void> _onUpdateUserNicknameRequested(UpdateUserNicknameRequested event, Emitter<UserProfileState> emit) async {
    emit(UpdateUserNicknameLoading());
    try {
      await updateUserNickname(event.nickname);
      emit(UpdateUserNicknameSuccess(event.nickname, messageKey: 'update_nickname_success'));
    } catch (e) {
      debugPrint("Error updating nickname: ${e.toString()}");
      emit(UserProfileFailure('update_nickname_error', debugMessage: e.toString()));
    }
  }

  /// Handler cho việc lấy thông tin user từ Tuya SDK
  Future<void> _onGetUserInfoRequested(GetUserInfoRequested event, Emitter<UserProfileState> emit) async {
    emit(GetUserInfoLoading());
    try {
      final userInfo = await getUserInfo();
      emit(GetUserInfoSuccess(userInfo));
    } catch (e) {
      debugPrint("Error getting user info: ${e.toString()}");
      emit(UserProfileFailure('get_user_info_error', debugMessage: e.toString()));
    }
  }

  Future<void> _onUpdateUserLocationRequested(UpdateUserLocationRequested event, Emitter<UserProfileState> emit) async {
    emit(UpdateLocationLoading());
    await Future.delayed(Duration(milliseconds: 400)); // ép UI hiển thị loading
    try {
      await setUserLocation(event.lat, event.lon);
      emit(UpdateLocationLoaded(messageKey: 'update_location_success'));
    } catch (e) {
      debugPrint("Error updating location: ${e.toString()}");
      emit(UserProfileFailure('update_location_error', debugMessage: e.toString()));
    }
  }
}
