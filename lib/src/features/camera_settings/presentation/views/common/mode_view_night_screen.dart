import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/enums/night_vision_mode.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/domain/entities/tuya_camera_entity.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/bloc/tuya_camera_bloc.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/bloc/tuya_camera_event.dart';
import 'package:camera_app/src/features/tuya_camera/presentation/bloc/tuya_camera_state.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:camera_app/src/widgets/loaddings/loading_overlay_widget.dart';
import 'package:camera_app/src/widgets/toast/toast_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// ignore: must_be_immutable
class ModeViewNightScreen extends StatefulWidget {
  ModeViewNightScreen({super.key});
  bool isSwitched = false;
  @override
  State<ModeViewNightScreen> createState() => _ModeViewNightScreenState();
}

class _ModeViewNightScreenState extends State<ModeViewNightScreen> with WidgetsBindingObserver {
  String? deviceId;
  String? channelId;
  TuyaCameraEntity? devices;
  NightVisionMode selectedMode = NightVisionMode.auto;
  bool _isLoading = false;
  String? initialNightVisionValue; // Giá trị được truyền từ settings screen

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    devices = args?['device'];
    deviceId = devices?.devId;
    initialNightVisionValue = args?['nightVisionValue']; // Lấy giá trị từ arguments
    debugPrint("🔍 Device ID: $deviceId");
    debugPrint("🌙 Initial night vision value: $initialNightVisionValue");

    // Sử dụng giá trị đã được truyền từ settings screen
    if (initialNightVisionValue != null) {
      _setInitialModeFromValue(initialNightVisionValue!);
    } else {
      // Fallback: nếu không có giá trị, mới gọi API
      debugPrint("⚠️ No night vision value provided, loading from API");
      if (deviceId != null) {
        setState(() {
          _isLoading = true;
        });
        context.read<TuyaCameraBloc>().add(GetDpJsonValueEvent(devId: deviceId!, dpCode: '124'));
      }
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed && deviceId != null) {
      // Reload giá trị khi app được resume (chỉ khi cần thiết)
      debugPrint("📱 App resumed, refreshing night vision value");
      context.read<TuyaCameraBloc>().add(GetDpJsonValueEvent(devId: deviceId!, dpCode: '124'));
    }
  }

  /// Đặt chế độ ban đầu từ giá trị đã được truyền
  void _setInitialModeFromValue(String value) {
    debugPrint("🌙 Setting initial mode from value: $value");
    setState(() {
      switch (value) {
        case '0':
          selectedMode = NightVisionMode.auto;
          break;
        case '1':
          selectedMode = NightVisionMode.irMode;
          break;
        case '2':
          selectedMode = NightVisionMode.colorMode;
          break;
        default:
          selectedMode = NightVisionMode.auto;
          debugPrint("⚠️ Unknown night vision value: $value, defaulting to auto");
      }
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final localization = S.of(context)!;
    String? title = args?['title'] ?? localization.night_vision_mode_screen_title;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          title ?? localization.night_vision_mode_screen_title,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp),
        ),
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
        centerTitle: true,
      ),
      body: LoadingOverlayWidget(
        isLoading: _isLoading,
        loadingText: localization.processing,
        child: Container(
          margin: EdgeInsets.only(right: 12.w, left: 12.w, top: 30.h, bottom: 0.h),
          child: BlocListener<TuyaCameraBloc, TuyaCameraState>(
            listener: (context, state) {
              if (state is TuyaCameraJsonSetSuccess) {
                // Reload lại giá trị để đảm bảo đồng bộ
                if (deviceId != null) {
                  context.read<TuyaCameraBloc>().add(GetDpJsonValueEvent(devId: deviceId!, dpCode: '124'));
                }

                setState(() {
                  _isLoading = false;
                });
                ToastMessage.showSuccessToast(localization.night_vision_updated_success);
                // Delay một chút để đảm bảo reload hoàn tất
                Future.delayed(const Duration(milliseconds: 500), () {
                  if (mounted) {
                    Navigator.pop(context);
                  }
                });
              } else if (state is TuyaCameraError) {
                setState(() {
                  _isLoading = false;
                });
                ToastMessage.showErrorToast(state.message);
              } else if (state is DpJsonValueLoaded && state.dpCode == '124') {
                final mode = NightVisionMode.fromValue(state.value);

                setState(() {
                  selectedMode = mode;
                  _isLoading = false; // TẮT LOADING NGAY TẠI ĐÂY
                });
              }
            },
            child: BlocBuilder<TuyaCameraBloc, TuyaCameraState>(
              builder: (context, state) {
                return Column(
                  children: [
                    // Danh sách các chế độ nhìn đêm
                    Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Column(
                        children:
                            NightVisionMode.allModes.map((mode) {
                              final isSelected = selectedMode == mode;
                              debugPrint("🎯 Rendering mode $mode, selected: $isSelected");

                              return ListTile(
                                title: Text(
                                  _getModeDisplayName(mode, localization),
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                subtitle: Text(
                                  _getModeDescription(mode, localization),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.copyWith(color: Colors.grey[600], fontSize: 12.sp),
                                ),
                                leading: Radio<NightVisionMode>(
                                  value: mode,
                                  groupValue: selectedMode,
                                  onChanged: (NightVisionMode? value) {
                                    if (value != null) {
                                      debugPrint("📻 Radio selected: $value");
                                      setState(() {
                                        selectedMode = value;
                                      });
                                    }
                                  },
                                ),
                                onTap: () {
                                  debugPrint("👆 ListTile tapped: $mode");
                                  setState(() {
                                    selectedMode = mode;
                                  });
                                },
                              );
                            }).toList(),
                      ),
                    ),

                    SizedBox(height: 30.h),

                    // Nút lưu
                    CustomBottom(
                      onPressed: () {
                        // Gửi event cập nhật dp "124" với giá trị nightvision_mode
                        debugPrint('🔄 Sending DP to server: ${selectedMode.value}');
                        setState(() {
                          _isLoading = true;
                        });
                        context.read<TuyaCameraBloc>().add(
                          SetDpJsonValueEvent(deviceId: deviceId!, dps: {'124': selectedMode.value}),
                        );
                      },
                      title: localization.save,
                      vertical: 30.h,
                      horizontal: 33.33.w,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Lấy mô tả cho từng chế độ
  String _getModeDescription(NightVisionMode mode, S localization) {
    switch (mode) {
      case NightVisionMode.auto:
        return localization.view_mode_auto_desc;
      case NightVisionMode.irMode:
        return localization.view_mode_ir_desc;
      case NightVisionMode.colorMode:
        return localization.view_mode_color_mode_desc;
    }
  }

  /// Lấy tên hiển thị cho từng chế độ
  String _getModeDisplayName(NightVisionMode mode, S localization) {
    switch (mode) {
      case NightVisionMode.auto:
        return localization.view_mode_auto;
      case NightVisionMode.irMode:
        return localization.view_mode_ir;
      case NightVisionMode.colorMode:
        return localization.view_mode_color_mode;
    }
  }
}
