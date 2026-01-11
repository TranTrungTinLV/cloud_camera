import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/home_management/presentation/view/room_setting_screen.dart';
import 'package:camera_app/src/features/home_management/presentation/widgets/add_room_bottom_sheet_widget.dart';
import 'package:camera_app/src/widgets/alert/custom_top_alert.dart';
import 'package:camera_app/src/widgets/loaddings/loading_overlay_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../bloc/room_bloc.dart';

class HomeListScreen extends StatelessWidget {
  const HomeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Sử dụng global RoomBloc từ app.dart
    return const HomeListBody();
  }
}

class HomeListBody extends StatefulWidget {
  const HomeListBody({super.key});

  @override
  State<HomeListBody> createState() => _HomeListBodyState();
}

class _HomeListBodyState extends State<HomeListBody> with WidgetsBindingObserver {
  bool _isProcessing = false; // Loading state cho các thao tác

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<RoomBloc>().add(RoomRequested());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Refresh data khi app resume (user quay lại từ background)
    if (state == AppLifecycleState.resumed) {
      final roomBloc = context.read<RoomBloc>();
      if (roomBloc.state is RoomLoaded) {
        roomBloc.add(RoomDataRefreshRequested());
      }
    }
  }

  void _showAddRoomBottomSheet(localizations) {
    // Lưu lại context cha (nơi có BlocProvider)
    final parentContext = context;
    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext _) {
        return AddRoomBottomSheet(
          localizations: localizations,
          onRoomAdded: (String roomName) async {
            setState(() {
              _isProcessing = true;
            });

            try {
              parentContext.read<RoomBloc>().add(AddRoomRequested(roomName));
              // Simulate processing time
              await Future.delayed(const Duration(milliseconds: 500));
            } finally {
              if (mounted) {
                setState(() {
                  _isProcessing = false;
                });
              }
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        backgroundColor: AppTheme.getTopBarBackgroundColor(context),
        elevation: 1,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppTheme.getTextColor(context)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: BlocBuilder<RoomBloc, RoomState>(
          builder: (context, state) {
            String title = '';
            if (state is RoomLoaded && state.home != null) {
              title = state.home!.name;
            } else if (state is RoomDevicesLoaded && state.home != null) {
              title = state.home!.name;
            }
            return Text(
              title,
              style: TextStyle(color: AppTheme.getTextColor(context), fontSize: 18.sp, fontWeight: FontWeight.w500),
            );
          },
        ),
        centerTitle: true,
        actions: [
          BlocBuilder<RoomBloc, RoomState>(
            builder: (context, state) {
              if (state is RoomLoaded) {
                if (state.isEditing) {
                  return TextButton(
                    onPressed: _isProcessing ? null : () => context.read<RoomBloc>().add(RoomDeleteSaved()),
                    child: Text(
                      localization.save ?? 'Lưu',
                      style: TextStyle(
                        color: _isProcessing ? Colors.grey : const Color(0xFFE57C5A),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                } else {
                  return TextButton(
                    onPressed: _isProcessing ? null : () => context.read<RoomBloc>().add(RoomEditToggled()),
                    child: Text(
                      localization.edit ?? 'Chỉnh sửa',
                      style: TextStyle(
                        color: _isProcessing ? Colors.grey : const Color(0xFFE57C5A),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }
              } else if (state is RoomDevicesLoaded) {
                // Khi ở RoomDevicesLoaded, chỉ hiển thị nút Edit (không có isEditing)
                return TextButton(
                  onPressed: _isProcessing ? null : () => context.read<RoomBloc>().add(RoomEditToggled()),
                  child: Text(
                    localization.edit,
                    style: TextStyle(
                      color: _isProcessing ? Colors.grey : const Color(0xFFE57C5A),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: LoadingOverlayWidget(
        isLoading: _isProcessing,
        loadingIconSize: 32.w,
        animationDuration: const Duration(milliseconds: 250),
        child: RefreshIndicator(
          onRefresh: () async {
            // Pull to refresh
            context.read<RoomBloc>().add(RoomRequested());
          },

          child: BlocBuilder<RoomBloc, RoomState>(
            builder: (context, state) {
              if (state is RoomLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is RoomLoaded || state is RoomDevicesLoaded) {
                // Lấy data phòng từ cả hai state
                final rooms = state is RoomLoaded ? (state).rooms : (state as RoomDevicesLoaded).rooms;
                final home = state is RoomLoaded ? (state).home : (state as RoomDevicesLoaded).home;
                final isEditing =
                    state is RoomLoaded ? (state).isEditing : false; // RoomDevicesLoaded không có isEditing

                if (rooms.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.home_outlined, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          localization.room_empty ?? "Empty Room",
                          style: TextStyle(color: Colors.grey, fontSize: 16),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: rooms.length,
                  itemBuilder: (context, index) {
                    final room = rooms[index];
                    return GestureDetector(
                      onTap:
                          _isProcessing || isEditing
                              ? null
                              : () async {
                                setState(() {
                                  _isProcessing = true;
                                });

                                try {
                                  final roomBloc = context.read<RoomBloc>();
                                  // Navigate và chờ kết quả
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => BlocProvider.value(
                                            value: roomBloc,
                                            child: RoomSettingScreen(room: room, homeId: home?.homeId ?? 0),
                                          ),
                                    ),
                                  );
                                  // Sau khi quay lại, refresh data
                                  roomBloc.add(RoomDataRefreshRequested());
                                } finally {
                                  if (mounted) {
                                    setState(() {
                                      _isProcessing = false;
                                    });
                                  }
                                }
                              },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.getSecondaryBackgroundColor(context),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2)),
                          ],
                        ),
                        child: Row(
                          children: [
                            if (isEditing)
                              GestureDetector(
                                onTap:
                                    _isProcessing
                                        ? null
                                        : () => context.read<RoomBloc>().add(RoomDeleteMarked(room.roomId)),
                                child: Container(
                                  width: 24.w,
                                  height: 24.h,
                                  decoration: BoxDecoration(
                                    color: _isProcessing ? Colors.grey : Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.remove, color: Colors.white, size: 16.sp),
                                ),
                              )
                            else
                              Icon(Icons.home, color: AppTheme.getIconColor(context), size: 24.sp),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                room.name,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w500,
                                  color: _isProcessing ? Colors.grey : AppTheme.getTextColor(context),
                                ),
                              ),
                            ),
                            if (!isEditing) Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16.sp),
                          ],
                        ),
                      ),
                    );
                  },
                );
              } else if (state is RoomError) {
                // return Center(
                //   child: Column(
                //     mainAxisAlignment: MainAxisAlignment.center,
                //     children: [
                //       Text('Lỗi: ${state.message}'),
                //       const SizedBox(height: 16),
                //       ElevatedButton(
                //         onPressed:
                //             _isProcessing
                //                 ? null
                //                 : () {
                //                   context.read<RoomBloc>().add(RoomRequested());
                //                 },
                //         child: Text(_isProcessing ? 'Đang tải...' : 'Thử lại'),
                //       ),
                //     ],
                //   ),
                // );
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) TopAlertManager.showError(context, localization.room_add_failed);
                });
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
      floatingActionButton: BlocBuilder<RoomBloc, RoomState>(
        builder: (context, state) {
          if (state is RoomLoaded && state.isEditing) {
            return const SizedBox.shrink(); // Ẩn FAB khi đang edit
          }
          // Hiển thị FAB cho RoomDevicesLoaded (không có isEditing)
          return FloatingActionButton(
            onPressed: _isProcessing ? null : () => _showAddRoomBottomSheet(localization),
            backgroundColor: _isProcessing ? Colors.grey : const Color(0xFFE57C5A),
            child: Icon(Icons.add, color: Colors.white, size: 28.sp),
          );
        },
      ),
    );
  }
}
