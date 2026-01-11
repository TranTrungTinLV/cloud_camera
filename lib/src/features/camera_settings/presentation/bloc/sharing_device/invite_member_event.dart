import 'package:equatable/equatable.dart';

/// Events cho InviteMemberBloc
abstract class InviteMemberEvent extends Equatable {
  const InviteMemberEvent();

  @override
  List<Object?> get props => [];
}

/// Event chia sẻ thiết bị với người dùng
class ShareDevicesEvent extends InviteMemberEvent {
  final int homeId;
  final String countryCode;
  final String userAccount;
  final List<String> deviceIds;

  const ShareDevicesEvent({
    required this.homeId,
    required this.countryCode,
    required this.userAccount,
    required this.deviceIds,
  });

  @override
  List<Object?> get props => [homeId, countryCode, userAccount, deviceIds];
}

/// Event thêm thiết bị vào chia sẻ hiện có
class AddDevicesToExistingShareEvent extends InviteMemberEvent {
  final int memberId;
  final List<String> deviceIds;

  const AddDevicesToExistingShareEvent({required this.memberId, required this.deviceIds});

  @override
  List<Object?> get props => [memberId, deviceIds];
}

/// Event gửi lời mời chia sẻ
class InviteShareEvent extends InviteMemberEvent {
  final String countryCode;
  final String userAccount;
  final String deviceId;

  const InviteShareEvent({required this.countryCode, required this.userAccount, required this.deviceId});

  @override
  List<Object?> get props => [countryCode, userAccount, deviceId];
}

/// Event xác nhận lời mời chia sẻ
class ConfirmInviteShareEvent extends InviteMemberEvent {
  final int shareId;

  const ConfirmInviteShareEvent({required this.shareId});

  @override
  List<Object?> get props => [shareId];
}

/// Event lấy danh sách thành viên nhận chia sẻ
class GetReceiveMemberListEvent extends InviteMemberEvent {
  const GetReceiveMemberListEvent();
}

/// Event lấy danh sách thành viên chia sẻ
class GetShareMemberListEvent extends InviteMemberEvent {
  final int spaceId;

  const GetShareMemberListEvent({required this.spaceId});

  @override
  List<Object?> get props => [spaceId];
}

/// Event lấy chi tiết thành viên chia sẻ
class GetShareMemberDetailEvent extends InviteMemberEvent {
  final int memberId;

  const GetShareMemberDetailEvent({required this.memberId});

  @override
  List<Object?> get props => [memberId];
}

/// Event lấy chi tiết thành viên nhận chia sẻ
class GetReceiveMemberDetailEvent extends InviteMemberEvent {
  final int memberId;

  const GetReceiveMemberDetailEvent({required this.memberId});

  @override
  List<Object?> get props => [memberId];
}

/// Event lấy danh sách thành viên chia sẻ thiết bị
class GetDeviceShareMemberListEvent extends InviteMemberEvent {
  final String deviceId;

  const GetDeviceShareMemberListEvent({required this.deviceId});

  @override
  List<Object?> get props => [deviceId];
}

/// Event xóa thành viên chia sẻ
class RemoveShareMemberEvent extends InviteMemberEvent {
  final int memberId;

  const RemoveShareMemberEvent({required this.memberId});

  @override
  List<Object?> get props => [memberId];
}

/// Event xóa thành viên nhận chia sẻ
class RemoveReceiveShareMemberEvent extends InviteMemberEvent {
  final int memberId;

  const RemoveReceiveShareMemberEvent({required this.memberId});

  @override
  List<Object?> get props => [memberId];
}

/// Event xóa chia sẻ thiết bị
class RemoveDeviceShareEvent extends InviteMemberEvent {
  final int memberId;
  final String deviceId;

  const RemoveDeviceShareEvent({required this.memberId, required this.deviceId});

  @override
  List<Object?> get props => [memberId, deviceId];
}

/// Event cập nhật tên thành viên chia sẻ
class UpdateShareMemberNameEvent extends InviteMemberEvent {
  final int memberId;
  final String name;

  const UpdateShareMemberNameEvent({required this.memberId, required this.name});

  @override
  List<Object?> get props => [memberId, name];
}

/// Event cập nhật tên thành viên nhận chia sẻ
class UpdateReceiveShareMemberNameEvent extends InviteMemberEvent {
  final int memberId;
  final String name;

  const UpdateReceiveShareMemberNameEvent({required this.memberId, required this.name});

  @override
  List<Object?> get props => [memberId, name];
}

/// Event lấy danh sách thành viên chia sẻ nhóm
class GetGroupShareMemberListEvent extends InviteMemberEvent {
  final String groupId;

  const GetGroupShareMemberListEvent({required this.groupId});

  @override
  List<Object?> get props => [groupId];
}

/// Event thêm chia sẻ nhóm cho thành viên
class AddGroupShareToMemberEvent extends InviteMemberEvent {
  final int spaceId;
  final String countryCode;
  final String userAccount;
  final String groupId;

  const AddGroupShareToMemberEvent({
    required this.spaceId,
    required this.countryCode,
    required this.userAccount,
    required this.groupId,
  });

  @override
  List<Object?> get props => [spaceId, countryCode, userAccount, groupId];
}

/// Event xóa chia sẻ nhóm
class RemoveGroupShareEvent extends InviteMemberEvent {
  final int relationId;
  final String groupId;

  const RemoveGroupShareEvent({required this.relationId, required this.groupId});

  @override
  List<Object?> get props => [relationId, groupId];
}

/// Event reset state
class ResetInviteMemberEvent extends InviteMemberEvent {
  const ResetInviteMemberEvent();
}

/// Event lấy danh sách thành viên chia sẻ theo ID Thiết bị
class GetShareMemberListWDevIdEvent extends InviteMemberEvent {
  final String deviceId;
  const GetShareMemberListWDevIdEvent({required this.deviceId});
  @override
  List<Object?> get props => [deviceId];
}

/// Event lấy tất cả thiết bị đã được chia sẻ
class GetAllDevicesSharedEvent extends InviteMemberEvent {
  const GetAllDevicesSharedEvent();
}
