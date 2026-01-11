// lib/src/features/tuya_camera/presentation/screens/info_device_screen.dart

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/core/utils/loading_indicator.dart';
import 'package:camera_app/src/features/camera_settings/data/mock/info_device_mock.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/build_device_header_image_widget.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class InfoDeviceScreen extends StatefulWidget {
  final String deviceId;

  const InfoDeviceScreen({super.key, required this.deviceId});

  @override
  State<InfoDeviceScreen> createState() => _InfoDeviceScreenState();
}

class _InfoDeviceScreenState extends State<InfoDeviceScreen> {
  late List<String> description;

  @override
  void initState() {
    super.initState();
    // Gọi event để lấy thông tin device khi vào màn hình
    if (widget.deviceId.isNotEmpty) {
      context.read<TuyaCameraBloc>().add(GetDeviceByIdEvent(widget.deviceId));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      LoaddingIndicator.hide(context);
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: CustomAppBar(title: localizations?.device_info ?? "", onBackPressed: () => Navigator.pop(context)),
      body: BlocConsumer<TuyaCameraBloc, TuyaCameraState>(
        listenWhen:
            (prev, cur) =>
                cur is TuyaCameraError ||
                cur is DeviceByIdLoaded ||
                cur is DeviceByIdNotFound ||
                cur is DeviceByIdLoading,

        // cur is DeviceByIdLoading, // ✅ thêm
        buildWhen:
            (prev, cur) =>
                cur is DeviceByIdLoading ||
                cur is DeviceByIdLoaded ||
                cur is DeviceByIdNotFound ||
                cur is TuyaCameraError ||
                cur is DeviceByIdLoading,
        listener: (context, state) {
          debugPrint("deviceIfo $state");
          final isCurrent = ModalRoute.of(context)?.isCurrent ?? false;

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
          if (state is DeviceByIdLoaded || state is DeviceByIdNotFound || state is TuyaCameraError) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) LoaddingIndicator.hide(context);
            });
          }

          if (state is TuyaCameraError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red));
          }
        },
        builder: (context, state) {
          if (state is DeviceByIdLoaded) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              LoaddingIndicator.hide(context);
            });
            return _buildDeviceInfoContent(state.device);
          }

          if (state is DeviceByIdNotFound) {
            return _buildNotFoundContent();
          }

          if (state is TuyaCameraError) {
            return _buildErrorContent(state.message);
          }

          return _buildInitialContent();
        },
      ),
    );
  }

  Widget _buildInitialContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.device_unknown, size: 64.sp, color: Colors.grey),
          SizedBox(height: 16.h),
          Text(S.of(context)!.device_info_not_found, style: TextStyle(fontSize: 16.sp, color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildDeviceInfoContent(TuyaCameraModel device) {
    description = [
      device.name,
      device.ip ?? S.of(context)!.not_found,
      device.mac ?? S.of(context)!.not_found,
      device.timezoneId ?? S.of(context)!.not_found,
      device.uuid ?? '',
      device.devId,
      device.productId!,
      device.verSw ?? S.of(context)!.not_found, // 🆕 Firmware version (verSw)
    ];
    // ✅ LOGIC MỚI: Chia thành 3 nhóm để hiển thị (2 items, 2 items, 4 items)
    final groups = [infoDeviceItem.sublist(0, 2), infoDeviceItem.sublist(2, 4), infoDeviceItem.sublist(4, 8)];
    return SingleChildScrollView(
      child: Column(
        spacing: 32.h,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(),
          // Header với icon camera và tên device
          BuildDeviceHeaderImageWidget(device: device),

          ...List.generate(groups.length, (groupIndex) {
            final group = groups[groupIndex];
            // ❌ LOGIC CŨ (CẤM DÙNG): final startIndex = groupIndex * 2; rồi dùng description[startIndex + index]
            // ✅ LOGIC MỚI: Dùng item.id để lấy giá trị trực tiếp từ description array
            return Container(
              margin: EdgeInsets.only(bottom: 16.h),
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: AppTheme.getSecondaryBackgroundColor(context),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2)),
                ],
              ),
              child: Column(
                children: List.generate(group.length, (index) {
                  final item = group[index];
                  final title = S.of(context)?.getTranslation(item.title ?? '') ?? '';
                  // ✅ DÙNG item.id thay vì tính toán startIndex + index
                  final desc = description[item.id ?? 0];
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: 13.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(title, style: GoogleFonts.inter(fontSize: 16.sp, fontWeight: FontWeight.w500)),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            desc,
                            style: TextStyle(fontSize: 15.sp, color: AppTheme.getTextColor(context)),
                            textAlign: TextAlign.end,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        item.hasCopy == true
                            ? GestureDetector(
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: desc));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(S.of(context)!.copied_to_clipboard),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              },
                              child: Icon(Icons.copy, size: 18.sp, color: AppTheme.lightPrimaryColor),
                            )
                            : Icon(Icons.arrow_forward_ios, size: 16.sp, color: Colors.grey[400]),
                      ],
                    ),
                  );
                }),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildNotFoundContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.device_unknown, size: 64.sp, color: Colors.grey),
          SizedBox(height: 16.h),
          Text(
            S.of(context)!.device_not_found,
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: Colors.grey[700]),
          ),
          SizedBox(height: 8.h),
          Text(
            S.of(context)!.deivice_maybe_del_or_not_exist,
            style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorContent(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64.sp, color: Colors.red),
          SizedBox(height: 16.h),
          Text(
            S.of(context)!.error_occurred,
            style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w600, color: Colors.red),
          ),
          SizedBox(height: 8.h),
          Text(message, style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
