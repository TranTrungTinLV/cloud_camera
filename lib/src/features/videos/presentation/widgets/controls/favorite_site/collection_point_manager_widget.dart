import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/videos/domain/entities/preset_item.dart';
import 'package:camera_app/src/features/videos/presentation/bloc/ptz_preset/ptz_preset_bloc.dart';
import 'package:camera_app/src/features/videos/presentation/widgets/controls/favorite_site/collection_point_grid_item.dart';
import 'package:camera_app/src/widgets/toast/toast_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Widget quản lý danh sách vị trí yêu thích
class CollectionPointManagerWidget extends StatefulWidget {
  final PTZPresetBloc ptzPresetBloc;
  final VoidCallback onClose;

  const CollectionPointManagerWidget({super.key, required this.ptzPresetBloc, required this.onClose});

  @override
  State<CollectionPointManagerWidget> createState() => _CollectionPointManagerWidgetState();
}

class _CollectionPointManagerWidgetState extends State<CollectionPointManagerWidget> {
  final TextEditingController _nameController = TextEditingController();
  List<PresetItem> _cachedPresets = [];
  bool _isEditMode = false; // Chế độ chỉnh sửa
  String? selectedId;
  @override
  void initState() {
    super.initState();
    // Load danh sách vị trí yêu thích
    widget.ptzPresetBloc.add(LoadPresetListEvent());
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  /// Convert message key to localized string
  String _getLocalizedMessage(BuildContext context, String messageKey) {
    final s = S.of(context)!;
    switch (messageKey) {
      case 'ptz_preset_saved':
        return s.ptz_preset_saved;
      case 'ptz_preset_deleted':
        return s.ptz_delete_preset_success;
      case 'ptz_add_preset_error':
        return s.ptz_add_preset_error;
      case 'ptz_delete_preset_error':
        return s.ptz_delete_preset_error;
      case 'ptz_goto_preset_success':
        return s.ptz_goto_preset_success;
      case 'ptz_goto_preset_error':
        return s.ptz_goto_preset_error;
      case 'ptz_load_preset_error':
        return s.ptz_load_preset_error;
      case 'ptz_rename_preset_success':
        return s.ptz_rename_preset_success;
      case 'ptz_rename_preset_error':
        return s.ptz_rename_preset_error;
      default:
        return messageKey; // Fallback to key if not found
    }
  }

  void _showAddDialog(S localization) {
    if (_cachedPresets.length >= 6) {
      ToastMessage.showErrorToast(localization.favorite_length_6 ?? "");
      return;
    }

    _nameController.clear();
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(S.of(context)!.add_favorite_location),
            content: TextField(
              controller: _nameController,
              maxLength: 14,
              decoration: InputDecoration(
                hintText: S.of(context)!.enter_location_name,
                counterText: "",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
              ),
              autofocus: true,
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(S.of(context)!.cancel)),
              ElevatedButton(
                onPressed: () {
                  String name = _nameController.text.trim();
                  if (name.isEmpty) {
                    ToastMessage.showErrorToast(S.of(context)!.please_enter_name);
                    return;
                  }

                  // Replace spaces with underscores because SDK truncates names with spaces
                  if (name.contains(' ')) {
                     name = name.replaceAll(' ', '_');
                  }

                  widget.ptzPresetBloc.add(SetPresetEvent(name));
                  Navigator.pop(context);
                },
                child: Text(S.of(context)!.save),
              ),
            ],
          ),
    );
  }

  void _showRenameDialog(PresetItem item) {
    _nameController.text = item.name ?? '';
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(S.of(context)!.rename_location),
            content: TextField(
              controller: _nameController,
              maxLength: 14,
              decoration: InputDecoration(
                hintText: S.of(context)!.enter_location_name,
                counterText: "",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
              ),
              autofocus: true,
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: Text(S.of(context)!.cancel)),
              ElevatedButton(
                onPressed: () {
                  String newName = _nameController.text.trim();
                  if (newName.isEmpty) {
                    ToastMessage.showErrorToast(S.of(context)!.please_enter_name);
                    return;
                  }

                  // Replace spaces with underscores because SDK truncates names with spaces
                  if (newName.contains(' ')) {
                     newName = newName.replaceAll(' ', '_');
                  }

                  widget.ptzPresetBloc.add(RenamePresetEvent(item, newName));
                  Navigator.pop(context);
                },
                child: Text(S.of(context)!.save),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Header với nút back và add
          Positioned(top: 10.h, left: 10.w, right: 10.w, child: _buildHeader(S.of(context)!)),
          // Grid content
          Positioned(top: 60.h, left: 0, right: 0, bottom: 50.h, child: _buildContent()),
          // Footer với nút chỉnh sửa
          Positioned(bottom: 10.h, left: 10.w, right: 10.w, child: _buildFooter()),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: TextButton.icon(
        onPressed: () {
          setState(() {
            _isEditMode = !_isEditMode;
          });
        },
        icon: Icon(
          _isEditMode ? Icons.done : Icons.edit,
          color: AppTheme.getTextColor(context),
        ),
        label: Text(
          _isEditMode ? S.of(context)!.close : S.of(context)!.edit,
          style: TextStyle(
            color: AppTheme.getTextColor(context),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(S localization) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Nút quay lại với text "Yêu thích"
        GestureDetector(
          onTap: widget.onClose,
          child: Row(
            children: [
              Icon(Icons.arrow_back_ios, size: 18.sp, color: AppTheme.getPrimaryColor(context)),
              SizedBox(width: 4.w),
              Text(
                S.of(context)!.favorite_locations,
                style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 16.sp, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        // Nút thêm mới
        GestureDetector(
          onTap: () => _showAddDialog(localization),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                S.of(context)!.add_new,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w500, color: AppTheme.getTextColor(context)),
              ),
              Icon(Icons.add, size: 24.sp, color: AppTheme.getTextColor(context)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return BlocConsumer<PTZPresetBloc, PTZPresetState>(
      bloc: widget.ptzPresetBloc,
      listener: (context, state) {
        if (state is PTZPresetFailure) {
          ToastMessage.showErrorToast(_getLocalizedMessage(context, state.message));
        } else if (state is SetPTZPresetFailure) {
          ToastMessage.showErrorToast(_getLocalizedMessage(context, state.message));
        } else if (state is DeletePTZPresetFailure) {
          ToastMessage.showErrorToast(_getLocalizedMessage(context, state.message));
        } else if (state is RenamePTZPresetFailure) {
          ToastMessage.showErrorToast(_getLocalizedMessage(context, state.message));
        } else if (state is PTZPresetListLoaded) {
          // Cập nhật cache khi có data mới
          _cachedPresets = state.presets;
          if (state.message != null) {
            ToastMessage.showSuccessToast(_getLocalizedMessage(context, state.message!));
          }
        }
      },
      builder: (context, state) {
        final isLoading = state is PTZPresetLoading;

        // Lấy presets từ state nếu có, nếu không thì dùng cache
        List<PresetItem> presets;
        if (state is PTZPresetListLoaded) {
          presets = state.presets;
          _cachedPresets = state.presets; // Cập nhật cache
        } else {
          presets = _cachedPresets;
        }

        return Stack(
          children: [
            // Layer 1: Content (Grid hoặc Empty State)
            presets.isNotEmpty
                ? _buildGrid(presets)
                : (isLoading
                    ? SizedBox.shrink() // Nếu đang load lần đầu và chưa có data, không hiện empty state
                    : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.favorite_border, size: 64.sp, color: Colors.grey),
                          SizedBox(height: 16.h),
                          Text(
                            S.of(context)!.no_favorite_locations,
                            style: TextStyle(color: Colors.grey, fontSize: 16.sp),
                          ),
                          SizedBox(height: 8.h),
                          Text(S.of(context)!.tap_add_to_create, style: TextStyle(color: Colors.grey, fontSize: 14.sp)),
                        ],
                      ),
                    )),

            // Layer 2: Loading Overlay (Đè lên trên)
            if (isLoading)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.3), // Hiệu ứng mờ mờ
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildGrid(List<PresetItem> presets) {
    return GridView.builder(
      padding: EdgeInsets.all(8.w),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 1,
      ),
      itemCount: presets.length,
      itemBuilder: (context, index) {
        final item = presets[index];
        return CollectionPointGridItem(
          item: item,
          ptzPresetBloc: widget.ptzPresetBloc,
          isSelected: item.id == selectedId,
          isEditMode: _isEditMode,
          onTap: () async {
            setState(() {
              selectedId = item.id;
            });
            widget.ptzPresetBloc.add(GotoPresetEvent(item));
          },
          onDelete: () {
            widget.ptzPresetBloc.add(DeletePresetEvent(item));
          },
          onRename: () => _showRenameDialog(item),
        );
      },
    );
  }
}
