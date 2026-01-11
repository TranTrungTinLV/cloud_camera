/// -------------------------------------------------------------------------
/// 📁 privacy_protection_screen.dart
///
/// ✅ Mục đích:
/// Màn hình chính cấu hình chế độ Sleep Mode cho camera.
///
/// ✅ Flow:
/// - Hiển thị ảnh minh họa và mô tả về chế độ Sleep Mode.
/// - Cho phép bật/tắt Sleep ngay lập tức.
/// - Cho phép bật chế độ Sleep theo thời gian và dẫn đến màn hình thiết lập thời gian.
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/core/utils/loading_indicator.dart';
import 'package:camera_app/src/features/camera_settings/data/mock/privacy_mock.dart';
import 'package:camera_app/src/features/camera_settings/presentation/views/object_zoning/setting_motion_area_screen.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/widgets/customSwitch/switch_custom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 👉 Màn hình cài đặt bảo vệ quyền riêng tư cho camera.
/// Gồm cả thiết lập bật/tắt ngay và cài theo thời gian.
class ObjectZoningScreen extends StatefulWidget {
  const ObjectZoningScreen({super.key});

  @override
  State<ObjectZoningScreen> createState() => _ObjectZoningScreenState();
}

class _ObjectZoningScreenState extends State<ObjectZoningScreen> {
  String? title;
  String? _dpCode;
  TuyaCameraModel? _device;
  late TuyaCameraBloc _tuyaCameraBloc;
  bool _switchValue = false;
  bool _isLoading = false;
  bool? isSwitch;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _tuyaCameraBloc = sl<TuyaCameraBloc>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        setState(() {
          title = args['title'] ?? '';
          _device = args['device'] as TuyaCameraModel?;
          _dpCode = DpCodes.motionAreaSwitch;
        });
      }
      _tuyaCameraBloc.add(GetDeviceByIdEvent(_device?.devId ?? ''));
      debugPrint("ket qua device tra ve $_device");
    });
  }

  /// 👉 Lấy title từ arguments để hiển thị trên AppBar.
  // helper convert DP -> bool
  bool _dpToBool(dynamic v) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      final s = v.toLowerCase();
      if (s == 'true' || s == 'on' || s == '1') return true;
      return false;
    }
    return false;
  } // đọc trạng thái từ device + dpCode

  bool _readCurrentDp(Map<String, dynamic> dps) {
    if (_dpCode == null) return false;
    final raw = dps[_dpCode];
    return _dpToBool(raw);
  }

  void _toggle(bool value) {
    if (_device == null || _isLoading || _dpCode == null) return;
    setState(() {
      _isLoading = true;
      _switchValue = value; // phản hồi UI ngay
    });
    _tuyaCameraBloc.add(
      SetDpValueEvent(
        deviceId: _device!.devId,
        dpCode: _dpCode!, // ✅ dùng dp tương ứng
        value: value,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(title ?? '', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
        centerTitle: true,
      ),
      body: BlocProvider.value(
        value: _tuyaCameraBloc,
        child: BlocListener<TuyaCameraBloc, TuyaCameraState>(
          listener: (context, state) async {
            debugPrint("Gọi state $state");
            if (state is DeviceByIdLoading) {
              LoaddingIndicator.show(context);
            }
            if (state is DeviceByIdLoaded) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                LoaddingIndicator.hide(context);
              });
              setState(() {
                _switchValue = _readCurrentDp(state.device.dps);
                _isLoading = false;
              });
            }
            if (state is TuyaCameraDpSetSuccess) {
              _tuyaCameraBloc.add(GetDeviceByIdEvent(_device!.devId));
            }

            if (state is DpJsonValueLoaded) {
              // ✅ Chỉ xử lý khi đúng DP code cho motion area (169)
              if (state.dpCode == '169') {
                final dpJson = state.value; // là String JSON
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => MotionAreaEditorScreen(
                          device: _device!,
                          backgroundPath: _device!.thumbnailPath,
                          dpJson: dpJson, // 🆕 truyền vào đây!
                        ),
                  ),
                );
                if (result == true) {
                  _tuyaCameraBloc.add(GetDeviceByIdEvent(_device!.devId));
                }
              } else {
                debugPrint('🚫 Ignoring DP response for ${state.dpCode}, expecting 169');
              }
            }
          },
          child: SingleChildScrollView(
            padding: EdgeInsets.only(bottom: 20.h),
            child: Column(
              spacing: 16.sp,
              children: [
                Container(
                  color: Theme.of(context).cardColor,
                  padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 16.h),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        height: 200.h,
                        decoration: BoxDecoration(color: Color(0xffD9D9D9)),
                        child: Row(
                          children: [
                            Expanded(child: SizedBox.shrink()),
                            Container(
                              width: 100.w,
                              height: 70.h,
                              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
                              decoration: BoxDecoration(
                                color: Color(0xffFFCA76),
                                borderRadius: BorderRadius.circular(6.r),
                                border: Border.all(color: Colors.white, width: 4.w),
                              ),
                              margin: EdgeInsets.only(right: 50.w, bottom: 100.h, top: 30.h),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(child: SizedBox.shrink()),
                                  Container(
                                    decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0xffF29561)),
                                    width: 30.w,
                                    height: 30.h,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        localizations.smart_detection_target_notice,
                        textAlign: TextAlign.justify,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 14.sp),
                      ),
                      SizedBox(height: 16.h),

                      /// 👉 Switch bật/tắt chế độ ngủ ngay lập tức (sleepImmediately).
                      ...List.generate(
                        privacyItem.take(1).length,
                        (index) => Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              localizations.getTranslation(privacyItem[index].title),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16.sp),
                            ),
                            CustomSwitch(height: 50.h, value: _switchValue, onChanged: _toggle),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (_switchValue)
                  Container(
                    color: Theme.of(context).cardColor,
                    margin: EdgeInsets.symmetric(horizontal: 0),
                    child: GestureDetector(
                      onTap: () async {
                        _tuyaCameraBloc.add(GetDpJsonValueEvent(devId: _device!.devId, dpCode: '169'));
                        // String? bgPath;
                      },
                      child: Padding(
                        padding: EdgeInsets.all(16.sp),
                        child: Text(
                          S.of(context)!.edit_area,
                          style: TextStyle(color: Colors.blue, fontSize: 16.sp),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
