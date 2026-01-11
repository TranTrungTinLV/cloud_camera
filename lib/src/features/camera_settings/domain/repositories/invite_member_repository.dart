import 'package:camera_app/src/features/camera_settings/domain/entities/invite_member_entity.dart' as invite;
import 'package:camera_app/src/features/camera_settings/domain/entities/shared_device_entity.dart' as shared;

/// Repository interface cho tính năng mời thành viên chia sẻ thiết bị
abstract class InviteMemberRepository {
  /// Chia sẻ thiết bị với người dùng
  Future<invite.InviteMemberEntity> shareDevices({
    required int homeId,
    required String countryCode,
    required String userAccount,
    required List<String> deviceIds,
  });

  /// Thêm thiết bị vào chia sẻ hiện có
  Future<void> addDevicesToExistingShare({required int memberId, required List<String> deviceIds});

  /// Gửi lời mời chia sẻ
  Future<int> inviteShare({required String countryCode, required String userAccount, required String deviceId});

  /// Xác nhận lời mời chia sẻ
  Future<void> confirmInviteShare({required int shareId});

  /// Lấy danh sách thành viên nhận chia sẻ
  Future<List<invite.InviteMemberEntity>> getReceiveMemberList();

  /// Lấy danh sách thành viên chia sẻ theo ID Thiết bị
  Future<List<invite.InviteMemberEntity>> getShareMemberListWDevId({required String deviceId});

  /// Lấy danh sách thành viên chia sẻ
  Future<List<invite.InviteMemberEntity>> getShareMemberList({required int spaceId});

  /// Lấy chi tiết thành viên chia sẻ
  Future<invite.InviteMemberEntity> getShareMemberDetail({required int memberId});

  /// Lấy chi tiết thành viên nhận chia sẻ
  Future<invite.InviteMemberEntity> getReceiveMemberDetail({required int memberId});

  /// Lấy danh sách thành viên chia sẻ thiết bị
  Future<List<invite.InviteMemberEntity>> getDeviceShareMemberList({required String deviceId});

  /// Xóa thành viên chia sẻ
  Future<void> removeShareMember({required int memberId});

  /// Xóa thành viên nhận chia sẻ
  Future<void> removeReceiveShareMember({required int memberId});

  /// Xóa chia sẻ thiết bị
  Future<void> removeDeviceShare({required int memberId, required String deviceId});

  /// Cập nhật tên thành viên chia sẻ
  Future<void> updateShareMemberName({required int memberId, required String name});

  /// Cập nhật tên thành viên nhận chia sẻ
  Future<void> updateReceiveShareMemberName({required int memberId, required String name});

  /// Lấy danh sách thành viên chia sẻ nhóm
  Future<List<invite.InviteMemberEntity>> getGroupShareMemberList({required String groupId});

  /// Thêm chia sẻ nhóm cho thành viên
  Future<int> addGroupShareToMember({
    required int spaceId,
    required String countryCode,
    required String userAccount,
    required String groupId,
  });

  /// Xóa chia sẻ nhóm
  Future<void> removeGroupShare({required int relationId, required String groupId});

  /// Lấy tất cả thiết bị đã được chia sẻ
  Future<List<shared.SharedDeviceEntity>> getAllDevicesShared();
}
