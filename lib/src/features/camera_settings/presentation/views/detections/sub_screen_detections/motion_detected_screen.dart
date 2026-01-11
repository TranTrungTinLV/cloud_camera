import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/features/camera_settings/data/mock/motion_detection_mock.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/widgets/customSwitch/switch_custom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class MotionDetectedScreen extends StatefulWidget {
  const MotionDetectedScreen({super.key});

  @override
  State<MotionDetectedScreen> createState() => _MotionDetectedScreenState();
}

class _MotionDetectedScreenState extends State<MotionDetectedScreen> {
  String? title;
  String? description;
  String? _dpCode;
  String? dpSensivity;
  TuyaCameraModel? _device;
  late TuyaCameraBloc _tuyaCameraBloc;
  bool _switchValue = false;
  bool _isLoading = false;
  int? _currentSensitivity;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _tuyaCameraBloc = sl<TuyaCameraBloc>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

      if (args != null) {
        _device = args['device'] as TuyaCameraModel?;
        setState(() {
          title = args['title'] as String?;
          description = args['description'] as String?;
        });
        _dpCode = args['dpCode'] as String?;
        dpSensivity = args['dpSensivity'] as String?;
      }
      _tuyaCameraBloc.add(GetDeviceByIdEvent(_device?.devId ?? ''));
      // 👇 lấy luôn DP độ nhạy nếu có
      if (_device?.devId != null && (dpSensivity?.isNotEmpty ?? false)) {
        _tuyaCameraBloc.add(GetDpJsonValueEvent(devId: _device!.devId, dpCode: dpSensivity!)); // "106"
      }
      debugPrint("ket qua device tra ve $_device");
    });
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
  }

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

    _tuyaCameraBloc.add(SetDpJsonValueEvent(deviceId: _device!.devId, dps: {_dpCode!: value}));
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final wantedKeys = {'detection_sensivity', 'discovery_calendar'};
    final shownItems = motionItems.where((e) => wantedKeys.contains(e.titleKey)).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(title ?? '', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
        iconTheme: IconThemeData(color: AppTheme.lightPrimaryColor),
      ),
      body: BlocProvider.value(
        value: _tuyaCameraBloc,
        child: BlocListener<TuyaCameraBloc, TuyaCameraState>(
          listener: (context, state) {
            debugPrint("Gọi state $state");
            if (state is DeviceByIdLoaded) {
              setState(() {
                _switchValue = _readCurrentDp(state.device.dps);
                _isLoading = false;
              });
            }
            if (state is TuyaCameraJsonSetSuccess) {
              Future.delayed(Duration(milliseconds: 400), () {
                _tuyaCameraBloc.add(GetDeviceByIdEvent(_device!.devId));
              });
            }
            if (state is DpJsonValueLoaded && state.dpCode == dpSensivity) {
              final v = int.parse(state.value);
              int? parsed;
              parsed = v;
              setState(() => _currentSensitivity = parsed);
            }
          },
          child: SingleChildScrollView(
            physics: NeverScrollableScrollPhysics(),
            child: Column(
              spacing: 14.h,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 9.w),
                  margin: EdgeInsets.only(left: 20.w, right: 20.w, top: 30.h, bottom: 16.h),
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(9.r), color: Color(0xffD9D9D9)),
                  width: double.infinity,
                  child: Container(
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(8.r), color: Colors.white),
                    padding: EdgeInsetsGeometry.all(8.sp),
                    height: 80.h,
                    child: SizedBox(width: 60.w, child: Image.asset('assets/images/camera-dome/camera-dome-0.png')),
                  ),
                ),
                Container(
                  color: isDarkMode ? Color(0xff767676) : Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 25.sp, vertical: 10.sp),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          spacing: 5.h,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localizations!.getTranslation(title ?? ''),
                              style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 14.sp),
                            ),
                            if (description?.isNotEmpty ?? false)
                              Text(
                                localizations.getTranslation(description!),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontSize: 12.sp,
                                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
                                ),
                              ),
                          ],
                        ),
                      ),
                      CustomSwitch(value: _switchValue, onChanged: _isLoading ? null : _toggle),
                    ],
                  ),
                ),
                if (_switchValue)
                  if (dpSensivity?.isNotEmpty ?? false)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 25.w, vertical: 10.h),
                          child: Text(localizations.setup_rule, style: GoogleFonts.inter(fontSize: 11.sp)),
                        ),

                        ...List.generate(shownItems.length, (index) {
                          final items = shownItems[index];
                          return GestureDetector(
                            onTap: () async {
                              if (items.route?.isNotEmpty == true) {
                                final res = await Navigator.pushNamed(
                                  context,
                                  items.route!,
                                  arguments: {
                                    'title': localizations.getTranslation(items.titleKey),
                                    'device': _device,
                                    'dpSensivity': dpSensivity,
                                  },
                                );
                                // 👇 sau khi quay lại, refresh DP 106 để cập nhật mô tả
                                if (res == true) {
                                  if (_device?.devId != null && (dpSensivity?.isNotEmpty ?? false)) {
                                    _tuyaCameraBloc.add(
                                      GetDpJsonValueEvent(devId: _device!.devId, dpCode: dpSensivity!),
                                    );
                                  }
                                }
                              }
                            },
                            child: Container(
                              color: isDarkMode ? Color(0xff767676) : Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 25.w),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(localizations.getTranslation(items.titleKey)),

                                  Row(
                                    spacing: 12.sp,
                                    children: [
                                      Text(
                                        items.titleKey == 'detection_sensivity'
                                            ? (_currentSensitivity != null
                                                // tuỳ ý: hiển thị số 0/1/2 hoặc map sang Low/Medium/High
                                                ? _currentSensitivity.toString()
                                                : localizations.getTranslation(items.descriptionKey ?? ''))
                                            : localizations.getTranslation(items.descriptionKey ?? ''),
                                      ),
                                      Icon(Icons.arrow_forward_ios_rounded),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
