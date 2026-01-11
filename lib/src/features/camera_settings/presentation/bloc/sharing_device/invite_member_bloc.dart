import 'package:camera_app/src/features/camera_settings/domain/entities/shared_device_entity.dart' as shared;
import 'package:camera_app/src/features/camera_settings/domain/usecases/invite_member_usecase.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/sharing_device/invite_member_event.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/sharing_device/invite_member_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Bloc cho tính năng mời thành viên chia sẻ thiết bị
class InviteMemberBloc extends Bloc<InviteMemberEvent, InviteMemberState> {
  final InviteMemberUseCase _useCase;

  InviteMemberBloc(this._useCase) : super(const InviteMemberInitial()) {
    on<ShareDevicesEvent>(_onShareDevices);
    on<AddDevicesToExistingShareEvent>(_onAddDevicesToExistingShare);
    on<InviteShareEvent>(_onInviteShare);
    on<ConfirmInviteShareEvent>(_onConfirmInviteShare);
    on<GetReceiveMemberListEvent>(_onGetReceiveMemberList);
    on<GetShareMemberListEvent>(_onGetShareMemberList);
    on<GetShareMemberDetailEvent>(_onGetShareMemberDetail);
    on<GetReceiveMemberDetailEvent>(_onGetReceiveMemberDetail);
    on<GetDeviceShareMemberListEvent>(_onGetDeviceShareMemberList);
    on<RemoveShareMemberEvent>(_onRemoveShareMember);
    on<RemoveReceiveShareMemberEvent>(_onRemoveReceiveShareMember);
    on<RemoveDeviceShareEvent>(_onRemoveDeviceShare);
    on<UpdateShareMemberNameEvent>(_onUpdateShareMemberName);
    on<UpdateReceiveShareMemberNameEvent>(_onUpdateReceiveShareMemberName);
    on<GetGroupShareMemberListEvent>(_onGetGroupShareMemberList);
    on<AddGroupShareToMemberEvent>(_onAddGroupShareToMember);
    on<RemoveGroupShareEvent>(_onRemoveGroupShare);
    on<ResetInviteMemberEvent>(_onResetInviteMember);
    on<GetShareMemberListWDevIdEvent>(_onGetShareMemberListWDevId);
    on<GetAllDevicesSharedEvent>(_onGetAllDevicesShared);
  }

  /// Xử lý chia sẻ thiết bị với người dùng
  Future<void> _onShareDevices(ShareDevicesEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      final member = await _useCase.shareDevices(
        homeId: event.homeId,
        countryCode: event.countryCode,
        userAccount: event.userAccount,
        deviceIds: event.deviceIds,
      );
      emit(ShareDevicesSuccess(member: member));
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý thêm thiết bị vào chia sẻ hiện có
  Future<void> _onAddDevicesToExistingShare(
    AddDevicesToExistingShareEvent event,
    Emitter<InviteMemberState> emit,
  ) async {
    try {
      emit(const InviteMemberLoading());
      await _useCase.addDevicesToExistingShare(memberId: event.memberId, deviceIds: event.deviceIds);
      emit(const AddDevicesToExistingShareSuccess());
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý gửi lời mời chia sẻ
  Future<void> _onInviteShare(InviteShareEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      final shareId = await _useCase.inviteShare(
        countryCode: event.countryCode,
        userAccount: event.userAccount,
        deviceId: event.deviceId,
      );
      emit(InviteShareSuccess(shareId: shareId));
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý xác nhận lời mời chia sẻ
  Future<void> _onConfirmInviteShare(ConfirmInviteShareEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      await _useCase.confirmInviteShare(shareId: event.shareId);
      emit(const ConfirmInviteShareSuccess());
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý lấy danh sách thành viên nhận chia sẻ
  Future<void> _onGetReceiveMemberList(GetReceiveMemberListEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      final members = await _useCase.getReceiveMemberList();
      emit(GetReceiveMemberListSuccess(members: members));
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý lấy danh sách thành viên chia sẻ
  Future<void> _onGetShareMemberList(GetShareMemberListEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      final members = await _useCase.getShareMemberList(spaceId: event.spaceId);
      // if (members.isNotEmpty) {
      //   add(GetShareMemberDetailEvent(memberId: (members.first.memberId ?? 0) as int));
      // }
      emit(GetShareMemberListSuccess(members: members));
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý lấy chi tiết thành viên chia sẻ
  Future<void> _onGetShareMemberDetail(GetShareMemberDetailEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      final member = await _useCase.getShareMemberDetail(memberId: event.memberId);
      emit(GetShareMemberDetailSuccess(member: member));
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý lấy chi tiết thành viên nhận chia sẻ
  Future<void> _onGetReceiveMemberDetail(GetReceiveMemberDetailEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      final member = await _useCase.getReceiveMemberDetail(memberId: event.memberId);
      emit(GetReceiveMemberDetailSuccess(member: member));
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý lấy danh sách thành viên chia sẻ thiết bị
  Future<void> _onGetDeviceShareMemberList(GetDeviceShareMemberListEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      final members = await _useCase.getDeviceShareMemberList(deviceId: event.deviceId);
      emit(GetDeviceShareMemberListSuccess(members: members));
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý xóa thành viên chia sẻ
  Future<void> _onRemoveShareMember(RemoveShareMemberEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      await _useCase.removeShareMember(memberId: event.memberId);
      emit(const RemoveShareMemberSuccess());
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý xóa thành viên nhận chia sẻ
  Future<void> _onRemoveReceiveShareMember(RemoveReceiveShareMemberEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      await _useCase.removeReceiveShareMember(memberId: event.memberId);
      emit(const RemoveReceiveShareMemberSuccess());
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý xóa chia sẻ thiết bị
  Future<void> _onRemoveDeviceShare(RemoveDeviceShareEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      await _useCase.removeDeviceShare(memberId: event.memberId, deviceId: event.deviceId);
      emit(const RemoveDeviceShareSuccess());
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý cập nhật tên thành viên chia sẻ
  Future<void> _onUpdateShareMemberName(UpdateShareMemberNameEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      await _useCase.updateShareMemberName(memberId: event.memberId, name: event.name);
      emit(const UpdateShareMemberNameSuccess());
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý cập nhật tên thành viên nhận chia sẻ
  Future<void> _onUpdateReceiveShareMemberName(
    UpdateReceiveShareMemberNameEvent event,
    Emitter<InviteMemberState> emit,
  ) async {
    try {
      emit(const InviteMemberLoading());
      await _useCase.updateReceiveShareMemberName(memberId: event.memberId, name: event.name);
      emit(const UpdateReceiveShareMemberNameSuccess());
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý lấy danh sách thành viên chia sẻ nhóm
  Future<void> _onGetGroupShareMemberList(GetGroupShareMemberListEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      final members = await _useCase.getGroupShareMemberList(groupId: event.groupId);
      emit(GetGroupShareMemberListSuccess(members: members));
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  ///Lấy dánh sách thành viên chia sẻ theo ID Thiết bị
  Future<void> _onGetShareMemberListWDevId(GetShareMemberListWDevIdEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      final members = await _useCase.getShareMemberListWDevId(deviceId: event.deviceId);
      emit(ShareMemberListWDevIdSuccess(members: members));
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý thêm chia sẻ nhóm cho thành viên
  Future<void> _onAddGroupShareToMember(AddGroupShareToMemberEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      final relationId = await _useCase.addGroupShareToMember(
        spaceId: event.spaceId,
        countryCode: event.countryCode,
        userAccount: event.userAccount,
        groupId: event.groupId,
      );
      emit(AddGroupShareToMemberSuccess(relationId: relationId));
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý xóa chia sẻ nhóm
  Future<void> _onRemoveGroupShare(RemoveGroupShareEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      await _useCase.removeGroupShare(relationId: event.relationId, groupId: event.groupId);
      emit(const RemoveGroupShareSuccess());
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }

  /// Xử lý reset state
  void _onResetInviteMember(ResetInviteMemberEvent event, Emitter<InviteMemberState> emit) {
    emit(const InviteMemberInitial());
  }

  /// Lấy tất cả thiết bị đã được chia sẻ
  Future<void> _onGetAllDevicesShared(GetAllDevicesSharedEvent event, Emitter<InviteMemberState> emit) async {
    try {
      emit(const InviteMemberLoading());
      final List<shared.SharedDeviceEntity> devices = await _useCase.getAllDevicesShared();
      emit(GetAllDevicesSharedSuccess(devices: devices));
    } catch (e) {
      emit(InviteMemberError(message: e.toString()));
    }
  }
}
