import 'package:camera_app/src/features/camera_settings/domain/entities/invite_member_entity.dart' as invite;
import 'package:camera_app/src/features/camera_settings/domain/entities/shared_device_entity.dart' as shared;
import 'package:equatable/equatable.dart';

/// States cho InviteMemberBloc
abstract class InviteMemberState extends Equatable {
  const InviteMemberState();

  @override
  List<Object?> get props => [];
}

/// State khởi tạo
class InviteMemberInitial extends InviteMemberState {
  const InviteMemberInitial();
}

/// State đang tải
class InviteMemberLoading extends InviteMemberState {
  const InviteMemberLoading();
}

/// State chia sẻ thiết bị thành công
class ShareDevicesSuccess extends InviteMemberState {
  final invite.InviteMemberEntity member;

  const ShareDevicesSuccess({required this.member});

  @override
  List<Object?> get props => [member];
}

/// State thêm thiết bị vào chia sẻ thành công
class AddDevicesToExistingShareSuccess extends InviteMemberState {
  const AddDevicesToExistingShareSuccess();
}

/// State gửi lời mời chia sẻ thành công
class InviteShareSuccess extends InviteMemberState {
  final int shareId;

  const InviteShareSuccess({required this.shareId});

  @override
  List<Object?> get props => [shareId];
}

/// State xác nhận lời mời chia sẻ thành công
class ConfirmInviteShareSuccess extends InviteMemberState {
  const ConfirmInviteShareSuccess();
}

/// State lấy danh sách thành viên nhận chia sẻ thành công
class GetReceiveMemberListSuccess extends InviteMemberState {
  final List<invite.InviteMemberEntity> members;

  const GetReceiveMemberListSuccess({required this.members});

  @override
  List<Object?> get props => [members];
}

/// State lấy danh sách thành viên chia sẻ thành công
class GetShareMemberListSuccess extends InviteMemberState {
  final List<invite.InviteMemberEntity> members;

  const GetShareMemberListSuccess({required this.members});

  @override
  List<Object?> get props => [members];
}

/// State lấy chi tiết thành viên chia sẻ thành công
class GetShareMemberDetailSuccess extends InviteMemberState {
  final invite.InviteMemberEntity member;

  const GetShareMemberDetailSuccess({required this.member});

  @override
  List<Object?> get props => [member];
}

/// State lấy chi tiết thành viên nhận chia sẻ thành công
class GetReceiveMemberDetailSuccess extends InviteMemberState {
  final invite.InviteMemberEntity member;

  const GetReceiveMemberDetailSuccess({required this.member});

  @override
  List<Object?> get props => [member];
}

/// State lấy danh sách thành viên chia sẻ thiết bị thành công
class GetDeviceShareMemberListSuccess extends InviteMemberState {
  final List<invite.InviteMemberEntity> members;

  const GetDeviceShareMemberListSuccess({required this.members});

  @override
  List<Object?> get props => [members];
}

/// State xóa thành viên chia sẻ thành công
class RemoveShareMemberSuccess extends InviteMemberState {
  const RemoveShareMemberSuccess();
}

/// State xóa thành viên nhận chia sẻ thành công
class RemoveReceiveShareMemberSuccess extends InviteMemberState {
  const RemoveReceiveShareMemberSuccess();
}

/// State xóa chia sẻ thiết bị thành công
class RemoveDeviceShareSuccess extends InviteMemberState {
  const RemoveDeviceShareSuccess();
}

/// State cập nhật tên thành viên chia sẻ thành công
class UpdateShareMemberNameSuccess extends InviteMemberState {
  const UpdateShareMemberNameSuccess();
}

/// State cập nhật tên thành viên nhận chia sẻ thành công
class UpdateReceiveShareMemberNameSuccess extends InviteMemberState {
  const UpdateReceiveShareMemberNameSuccess();
}

/// State lấy danh sách thành viên chia sẻ nhóm thành công
class GetGroupShareMemberListSuccess extends InviteMemberState {
  final List<invite.InviteMemberEntity> members;

  const GetGroupShareMemberListSuccess({required this.members});

  @override
  List<Object?> get props => [members];
}

/// State thêm chia sẻ nhóm cho thành viên thành công
class AddGroupShareToMemberSuccess extends InviteMemberState {
  final int relationId;

  const AddGroupShareToMemberSuccess({required this.relationId});

  @override
  List<Object?> get props => [relationId];
}

/// State xóa chia sẻ nhóm thành công
class RemoveGroupShareSuccess extends InviteMemberState {
  const RemoveGroupShareSuccess();
}

/// State lỗi
class InviteMemberError extends InviteMemberState {
  final String message;

  const InviteMemberError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Lấy danh sách thành viên nhận chia sẻ cảu thiết bị
class ShareMemberListWDevIdSuccess extends InviteMemberState {
  final List<invite.InviteMemberEntity> members;

  const ShareMemberListWDevIdSuccess({required this.members});

  @override
  List<Object> get props => [members];
}

/// State lấy tất cả thiết bị đã được chia sẻ thành công
class GetAllDevicesSharedSuccess extends InviteMemberState {
  final List<shared.SharedDeviceEntity> devices;
  final int count;

  const GetAllDevicesSharedSuccess({required this.devices}) : count = devices.length;

  @override
  List<Object?> get props => [devices, count];
}

/// State lỗi khi lấy danh sách thiết bị chia sẻ
class GetAllDevicesSharedError extends InviteMemberState {
  final String message;
  const GetAllDevicesSharedError(this.message);
  @override
  List<Object?> get props => [message];
}
