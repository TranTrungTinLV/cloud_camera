/// -------------------------------------------------------------------------
/// 📁 motion_dection_scr.dart
///
/// ✅ Mục đích:
/// Màn hình cài đặt phát hiện chuyển động cho camera.
///
/// ✅ Flow:
/// - Hiển thị danh sách các tuỳ chọn liên quan đến phát hiện chuyển động.
/// - Tuỳ chọn có thể bật tắt bằng switch hoặc mở modal để cấu hình.
/// - Có phần chỉnh sửa "Vị trí điều hướng" bằng bottom sheet.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/core/utils/loading_indicator.dart';
import 'package:camera_app/src/features/camera_settings/data/mock/motion_detection_mock.dart';
import 'package:camera_app/src/features/camera_settings/data/models/motion_dection_model.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

// ignore: must_be_immutable
class HumanTrackingScreen extends StatefulWidget {
  HumanTrackingScreen({super.key});
  bool isSwitched = false;
  @override
  State<HumanTrackingScreen> createState() => _HumanTrackingScreenState();
}

class _HumanTrackingScreenState extends State<HumanTrackingScreen> {
  String? title;
  TuyaCameraModel? device;
  late TuyaCameraBloc _tuyaCameraBloc;
  bool _fetchedOnce = false;

  int? selectedPresetId;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _tuyaCameraBloc = sl<TuyaCameraBloc>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_fetchedOnce) return;
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      title = args?['title'];

      if (args != null) {
        setState(() {
          device = args['device'] as TuyaCameraModel;
        });
      }
      _tuyaCameraBloc.add(GetDeviceByIdEvent(device?.devId ?? ''));
      _fetchedOnce = true;
      debugPrint("device HumanDectionScreen $device");
    });
  }

  bool hasDp(TuyaCameraModel device, String dpCode) {
    try {
      final schema = device.dps;
      return schema.containsKey(dpCode);
    } catch (_) {
      return false;
    }
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    try {
      LoaddingIndicator.hide(context);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text('$title', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.secondary),
        centerTitle: true,
      ),
      body: BlocListener<TuyaCameraBloc, TuyaCameraState>(
        listener: (context, state) {
          final isCurrent = ModalRoute.of(context)?.isCurrent ?? false;
          debugPrint("state trong human $state");
          if (state is DeviceByIdLoading) {
            if (mounted && isCurrent) {
              // chỉ show nếu InfoScreen đang là top route
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
                  LoaddingIndicator.show(context);
                }
              });
            }
          }
          if (state is DeviceByIdLoaded) {
            // dùng postFrame để tránh setState trùng frame
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              // ✅ hide an toàn kể cả khi không ở current
              LoaddingIndicator.hide(context);
            });
          }
        },
        child: BlocBuilder<TuyaCameraBloc, TuyaCameraState>(
          buildWhen: (previous, current) => current is DeviceByIdLoaded || current is DeviceByIdLoading,
          builder: (context, state) {
            if (state is DeviceByIdLoaded) {
              device = state.device;
              final filteredItems =
                  motionItems.where((item) {
                    if (item.dpCode == null) return false; // item không có dpCode vẫn hiển thị
                    return hasDp(device!, item.dpCode!);
                  }).toList();

              final activeItems = filteredItems.where((item) => isMotionItemActive(item, device!)).toList();
              final inactiveItems = filteredItems.where((item) => !isMotionItemActive(item, device!)).toList();
              return Container(
                margin: EdgeInsets.symmetric(vertical: 30.h),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildSection(context, localizations.in_use, activeItems, device!, localizations),
                      SizedBox(height: 20.h),
                      _buildSection(context, localizations.not_use, inactiveItems, device!, localizations),
                    ],
                  ),
                ),
              );
            }
            return Container(
              margin: EdgeInsets.symmetric(vertical: 30.h),
              child: Column(
                children: [
                  _buildSection(context, localizations.in_use, [], device!, localizations),
                  SizedBox(height: 20.h),
                  _buildSection(context, localizations.not_use, [], device!, localizations),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

Widget _buildSection(
  BuildContext context,
  String title,
  List<MotionItemModel> items,
  TuyaCameraModel device,
  S localizations,
) {
  return Container(
    padding: EdgeInsets.only(
      top: items.isNotEmpty ? 30.h : 10.h,
      bottom: items.isNotEmpty ? 30.h : 10.h,
      right: 25.sp,
      left: 25.sp,
    ),
    width: double.infinity,
    color: Theme.of(context).cardColor,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: items.isNotEmpty ? 20.h : 0.0),
          child: Text(title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
        ),
        items.isNotEmpty
            ? Column(
              spacing: 35.h,
              children: List.generate(items.length, (index) {
                final item = items[index];
                final title = S.of(context)!.getTranslation(item.titleKey);
                final description = S.of(context)!.getTranslation(item.description);

                final dpCode = item.dpCode;
                final dpSensivity = item.sensivityDP;
                return GestureDetector(
                  onTap: () async {
                    if (item.route != null) {
                      final changed = await Navigator.pushNamed(
                        context,
                        item.route!,
                        arguments: {
                          'title': title,
                          'description': description,
                          'device': device ?? [],
                          'dpCode': dpCode,
                          'dpSensivity': dpSensivity,
                        },
                      );
                      if (changed == true) {
                        context.read<TuyaCameraBloc>().add(GetDeviceByIdEvent(device.devId));
                      }
                    }
                  },
                  child: Row(
                    spacing: 30.w,
                    children: [
                      item.img != null
                          ? Container(
                            decoration: BoxDecoration(shape: BoxShape.circle, color: item.color),
                            width: 40.sp,
                            padding: EdgeInsets.all(8.sp),
                            child: Image.asset(item.img!, fit: BoxFit.cover, scale: 2.0),
                          )
                          : Container(
                            decoration: BoxDecoration(shape: BoxShape.circle, color: item.color),
                            padding: EdgeInsets.all(8.sp),
                            child: Icon(item.icon, size: 24.sp),
                          ),
                      Expanded(
                        child: Row(
                          spacing: 16.sp,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.end,

                          children: [
                            Expanded(
                              child: Text(
                                localizations.getTranslation(item.titleKey),
                                style: GoogleFonts.inter(fontSize: 14.sp),
                              ),
                            ),

                            !item.isSwitch!
                                ? Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppTheme.lightPrimaryColor),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Text(
                                    S.of(context)!.use,
                                    style: TextStyle(color: AppTheme.lightPrimaryColor, fontSize: 12.sp),
                                  ),
                                )
                                : Row(
                                  spacing: 8.w,
                                  children: [
                                    Text(isMotionItemActive(item, device) ? localizations.active : localizations.off),
                                    Icon(Icons.arrow_forward_ios),
                                  ],
                                ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            )
            : SizedBox.shrink(),
      ],
    ),
  );
}

bool isMotionItemActive(MotionItemModel item, TuyaCameraModel device) {
  switch (item.titleKey) {
    case "motion_detected":
      return device.isMotionSwitchEnabled ?? false;
    case "human_tracking":
      return device.isHumanoidFilterEnabled ?? false;
    // thêm các case khác nếu có
    case "noise_detection":
      return device.isDecibelSwitchEnabled ?? false;
    case "area_motion_detection":
      return device.isMotionAreaSwitchEnabled ?? false;
    case "human_filter":
      return device.isHumanoidFilterEnabled ?? false;
    default:
      return false;
  }
}
