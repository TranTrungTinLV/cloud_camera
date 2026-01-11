import 'package:camera_app/src/features/camera_settings/domain/entities/invite_member_entity.dart' as invite;
import 'package:camera_app/src/features/camera_settings/domain/entities/shared_device_entity.dart' as shared;
import 'package:camera_app/src/features/camera_settings/domain/repositories/invite_member_repository.dart';

/// Use case cho tính năng mời thành viên chia sẻ thiết bị
class InviteMemberUseCase {
  final InviteMemberRepository _repository;

  InviteMemberUseCase(this._repository);

  /// Chia sẻ thiết bị với người dùng
  Future<invite.InviteMemberEntity> shareDevices({
    required int homeId,
    required String countryCode,
    required String userAccount,
    required List<String> deviceIds,
  }) {
    return _repository.shareDevices(
      homeId: homeId,
      countryCode: countryCode,
      userAccount: userAccount,
      deviceIds: deviceIds,
    );
  }

  /// Thêm thiết bị vào chia sẻ hiện có
  Future<void> addDevicesToExistingShare({required int memberId, required List<String> deviceIds}) {
    return _repository.addDevicesToExistingShare(memberId: memberId, deviceIds: deviceIds);
  }

  /// Gửi lời mời chia sẻ
  Future<int> inviteShare({required String countryCode, required String userAccount, required String deviceId}) {
    return _repository.inviteShare(countryCode: countryCode, userAccount: userAccount, deviceId: deviceId);
  }

  /// Xác nhận lời mời chia sẻ
  Future<void> confirmInviteShare({required int shareId}) {
    return _repository.confirmInviteShare(shareId: shareId);
  }

  /// Lấy danh sách thành viên nhận chia sẻ
  Future<List<invite.InviteMemberEntity>> getReceiveMemberList() {
    return _repository.getReceiveMemberList();
  }

  /// Lấy danh sách thành viên chia sẻ
  Future<List<invite.InviteMemberEntity>> getShareMemberList({required int spaceId}) {
    return _repository.getShareMemberList(spaceId: spaceId);
  }

  /// Lấy danh sách thành viên chia sẻ theo ID Thiết bị
  Future<List<invite.InviteMemberEntity>> getShareMemberListWDevId({required String deviceId}) {
    return _repository.getShareMemberListWDevId(deviceId: deviceId);
  }

  /// Lấy chi tiết thành viên chia sẻ
  Future<invite.InviteMemberEntity> getShareMemberDetail({required int memberId}) {
    return _repository.getShareMemberDetail(memberId: memberId);
  }

  /// Lấy chi tiết thành viên nhận chia sẻ
  Future<invite.InviteMemberEntity> getReceiveMemberDetail({required int memberId}) {
    return _repository.getReceiveMemberDetail(memberId: memberId);
  }

  /// Lấy danh sách thành viên chia sẻ thiết bị
  Future<List<invite.InviteMemberEntity>> getDeviceShareMemberList({required String deviceId}) {
    return _repository.getDeviceShareMemberList(deviceId: deviceId);
  }

  /// Xóa thành viên chia sẻ
  Future<void> removeShareMember({required int memberId}) {
    return _repository.removeShareMember(memberId: memberId);
  }

  /// Xóa thành viên nhận chia sẻ
  Future<void> removeReceiveShareMember({required int memberId}) {
    return _repository.removeReceiveShareMember(memberId: memberId);
  }

  /// Xóa chia sẻ thiết bị
  Future<void> removeDeviceShare({required int memberId, required String deviceId}) {
    return _repository.removeDeviceShare(memberId: memberId, deviceId: deviceId);
  }

  /// Cập nhật tên thành viên chia sẻ
  Future<void> updateShareMemberName({required int memberId, required String name}) {
    return _repository.updateShareMemberName(memberId: memberId, name: name);
  }

  /// Cập nhật tên thành viên nhận chia sẻ
  Future<void> updateReceiveShareMemberName({required int memberId, required String name}) {
    return _repository.updateReceiveShareMemberName(memberId: memberId, name: name);
  }

  /// Lấy danh sách thành viên chia sẻ nhóm
  Future<List<invite.InviteMemberEntity>> getGroupShareMemberList({required String groupId}) {
    return _repository.getGroupShareMemberList(groupId: groupId);
  }

  /// Thêm chia sẻ nhóm cho thành viên
  Future<int> addGroupShareToMember({
    required int spaceId,
    required String countryCode,
    required String userAccount,
    required String groupId,
  }) {
    return _repository.addGroupShareToMember(
      spaceId: spaceId,
      countryCode: countryCode,
      userAccount: userAccount,
      groupId: groupId,
    );
  }

  /// Xóa chia sẻ nhóm
  Future<void> removeGroupShare({required int relationId, required String groupId}) {
    return _repository.removeGroupShare(relationId: relationId, groupId: groupId);
  }

  /// Lấy tất cả thiết bị đã được chia sẻ
  Future<List<shared.SharedDeviceEntity>> getAllDevicesShared() {
    return _repository.getAllDevicesShared();
  }
}
