import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/enums/night_vision_mode.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/features/camera_settings/domain/entities/setting_entity.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/widgets/customSwitch/switch_custom.dart';
import 'package:camera_app/src/widgets/toast/toast_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class widget_setting extends StatefulWidget {
  const widget_setting({
    super.key,
    required this.titleSettings,
    required this.setting,
    required this.device,
    this.nightVisionValue,
    this.onNightVisionRefreshNeeded,
  });
  final String titleSettings;
  final TuyaCameraEntity device;
  final List<SettingEntity> setting;
  final String? nightVisionValue;
  final VoidCallback? onNightVisionRefreshNeeded;

  @override
  State<widget_setting> createState() => _widget_settingState();
}

class _widget_settingState extends State<widget_setting> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    final dps = widget.device.dps;
    for (final setting in widget.setting) {
      final dpCode = titleKeyToDpCode[setting.titleKey];
      if (dpCode != null && dps.containsKey(dpCode)) {
        setting.switchValue = dps[dpCode] == true;
      }
    }
  }

  /// Lấy description cho night vision dựa trên giá trị DP 124
  String _getNightVisionDescription(S localizations) {
    if (widget.nightVisionValue == null) {
      return localizations.getTranslation("night_vision_description");
    }

    final mode = NightVisionMode.fromValue(widget.nightVisionValue!);
    switch (mode) {
      case NightVisionMode.auto:
        return localizations.view_mode_auto;
      case NightVisionMode.irMode:
        return localizations.view_mode_ir;
      case NightVisionMode.colorMode:
        return localizations.view_mode_color_mode;
    }
  }

  /// Gọi callback để refresh night vision value
  void _refreshNightVisionValue() {
    if (widget.onNightVisionRefreshNeeded != null) {
      widget.onNightVisionRefreshNeeded!();
    }
  }

  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
  }

  @override
  void didUpdateWidget(widget_setting oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Rebuild UI khi nightVisionValue thay đổi
    if (oldWidget.nightVisionValue != widget.nightVisionValue) {
      debugPrint("🔄 Night vision value changed from ${oldWidget.nightVisionValue} to ${widget.nightVisionValue}");
      setState(() {
        // Force rebuild
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).shadowColor.withOpacity(0.1),
                spreadRadius: 0,
                blurRadius: 4,
                offset: Offset(0, 4), // changes position of shadow
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 20.h),
          child: Column(
            spacing: 10.sp,
            children: List.generate(
              widget.setting.length,
              (index) => GestureDetector(
                onTap: () {
                  final route = widget.setting[index].routes;
                  final titleKey = widget.setting[index].titleKey!;
                  final title = S.of(context)!.getTranslation(titleKey);
                  switch (titleKey) {
                    case 'version' || 'sound_light_response':
                      ToastMessage.showDevToast(message: localizations.developing, context: context);
                  }
                  debugPrint(route);
                  debugPrint(title);
                  debugPrint('Key: ${widget.setting[index].title}');
                  if ((widget.setting[index].isSwitch ?? false)) return;

                  if (route != null && route.trim().isNotEmpty) {
                    debugPrint("Navigating to: $route");

                    // Tạo arguments map
                    Map<String, dynamic> arguments = {
                      'title': title,
                      'device': (ModalRoute.of(context)?.settings.arguments as Map?)?['device'],
                    };

                    // Nếu navigation đến night vision screen, truyền thêm nightVisionValue
                    if (route == '/modeViewNight' && widget.nightVisionValue != null) {
                      arguments['nightVisionValue'] = widget.nightVisionValue;
                      debugPrint("🌙 Passing night vision value: ${widget.nightVisionValue}");
                    }

                    // Navigation và lắng nghe kết quả để refresh nếu cần
                    Navigator.pushNamed(context, route, arguments: arguments).then((_) {
                      // Nếu quay lại từ night vision screen, trigger refresh
                      if (route == '/modeViewNight') {
                        debugPrint("🔄 Returned from night vision screen, triggering refresh");
                        _refreshNightVisionValue();
                      }
                    });
                  }
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 7.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              spacing: 10.w,
                              children: [
                                Icon(widget.setting[index].icon),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        localizations.getTranslation(widget.setting[index].titleKey!),
                                        style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 14.sp),
                                      ),
                                      if (widget.setting[index].description != null &&
                                          widget.setting[index].description!.isNotEmpty)
                                        Text(
                                          // Nếu là night vision, sử dụng description từ DP value
                                          widget.setting[index].titleKey == "night_vision"
                                              ? _getNightVisionDescription(localizations)
                                              : S.of(context)!.getTranslation(widget.setting[index].description!),
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            fontSize: 12.sp,
                                            color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.6),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          (widget.setting[index].isSwitch ?? false)
                              ? CustomSwitch(
                                value: widget.setting[index].switchValue,
                                onChanged: (value) {
                                  final titleKey = widget.setting[index].titleKey;
                                  final dpCode = titleKeyToDpCode[titleKey];

                                  if (dpCode != null) {
                                    final bloc = context.read<TuyaCameraBloc>();
                                    bloc.add(
                                      SetDpValueEvent(deviceId: widget.device.devId, dpCode: dpCode, value: value),
                                    );
                                  }

                                  if (mounted) {
                                    setState(() {
                                      widget.setting[index].switchValue = value;
                                    });
                                  }
                                },
                              )
                              : Icon(widget.setting[index].icon2, color: AppTheme.getPrimaryColor(context)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

const Map<String, String> titleKeyToDpCode = {
  'privacy_mode': DpCodes.basicPrivate,

  // thêm các cái khác ở đây...
};
