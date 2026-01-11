// ! Màn hình cài đặt cảnh báo
// ! Chức năng: Cho phép người dùng cấu hình các tùy chọn cảnh báo cho camera
// ! Bao gồm: Phát hiện hình người, Phát hiện chuyển động, Cài đặt thời gian phát hiện, khu vực phát hiện, v.v.

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/features/camera_settings/data/datasources/human_detection_data_source.dart';
import 'package:camera_app/src/features/camera_settings/data/datasources/motion_detection_data_source.dart';
import 'package:camera_app/src/features/camera_settings/data/mock/setting_warning_mock.dart';
import 'package:camera_app/src/features/camera_settings/data/models/setting_warning_models.dart';
import 'package:camera_app/src/features/camera_settings/data/repositories/human_detection_repository_impl.dart';
import 'package:camera_app/src/features/camera_settings/data/repositories/motion_detection_repository_impl.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/human_detection/get_human_detection_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/human_detection/update_human_detection_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/motion_detection/get_motion_detection_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/motion_detection/update_motion_detection_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/human_detection/human_detection_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/human_detection/human_detection_event.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/human_detection/human_detection_state.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/motion_detection/motion_detection_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/motion_detection/motion_detection_event.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/motion_detection/motion_detection_state.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/human_detection_sensitivity_slider.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/select_time_bottom_sheet_widget.dart';
import 'package:camera_app/src/widgets/customSwitch/switch_custom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Widget hiển thị màn hình cấu hình cảnh báo
class ConfigureWarningScreen extends StatefulWidget {
  const ConfigureWarningScreen({super.key});

  @override
  State<ConfigureWarningScreen> createState() => _ConfigureWarningScreenState();
}

class _ConfigureWarningScreenState extends State<ConfigureWarningScreen> {
  // BLoC xử lý tính năng phát hiện hình người
  late HumanDetectionBloc _humanDetectionBloc;

  // BLoC xử lý tính năng phát hiện chuyển động
  late MotionDetectionBloc _motionDetectionBloc;

  // Trạng thái bật/tắt tính năng phát hiện hình người
  bool _isHumanDetectionEnabled = false;
  // Trạng thái bật/tắt tính năng phát hiện chuyển động
  bool _isMotionDetectionEnabled = false;

  // Độ nhạy của tính năng phát hiện hình người
  String _sensitivity = 'middle';

  // Độ nhạy của tính năng phát hiện chuyển động
  String _motionSensitivity = 'middle';

  // ID của thiết bị camera
  String _deviceId = '12345678';

  // ID kênh của thiết bị camera (thường là "1")
  final String _channelId = '1';

  // Khởi tạo các thành phần cần thiết khi widget được tạo
  @override
  void initState() {
    super.initState();

    // Khởi tạo BLoC phát hiện hình người
    final humanDataSource = HumanDetectionDataSourceImpl();
    final humanRepository = HumanDetectionRepositoryImpl(humanDataSource);

    _humanDetectionBloc = HumanDetectionBloc(
      getHumanDetectionSettingsUseCase: GetHumanDetectionSettingsUseCase(humanRepository),
      updateHumanDetectionSettingsUseCase: UpdateHumanDetectionSettingsUseCase(humanRepository),
    );

    // Khởi tạo BLoC phát hiện chuyển động
    final motionDataSource = MotionDetectionDataSourceImpl();
    final motionRepository = MotionDetectionRepositoryImpl(motionDataSource);

    _motionDetectionBloc = MotionDetectionBloc(
      getMotionDetectionSettingsUseCase: GetMotionDetectionSettingsUseCase(motionRepository),
      updateMotionDetectionSettingsUseCase: UpdateMotionDetectionSettingsUseCase(motionRepository),
    );
  }

  // Lấy ID thiết bị từ tham số và tải cài đặt ban đầu
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    String deviceIdFromArgs = '';
    if (args != null && args.containsKey('deviceId') && args['deviceId'] != null) {
      deviceIdFromArgs = args['deviceId'].toString();
    }

    setState(() {
      // Nếu deviceId từ args rỗng, giữ nguyên giá trị mặc định
      _deviceId = deviceIdFromArgs.isNotEmpty ? deviceIdFromArgs : _deviceId;
    });

    print("Sử dụng deviceId: $_deviceId");

    // Chỉ gọi API khi có deviceId hợp lệ
    if (_deviceId.isNotEmpty) {
      _humanDetectionBloc.add(FetchHumanDetectionSettingsEvent(deviceId: _deviceId));
      _motionDetectionBloc.add(FetchMotionDetectionSettingsEvent(deviceId: _deviceId, channelId: _channelId));
    }
  }

  // Giải phóng tài nguyên khi widget bị hủy
  @override
  void dispose() {
    _humanDetectionBloc.close();
    _motionDetectionBloc.close();
    super.dispose();
  }

  // Cập nhật cài đặt phát hiện hình người lên thiết bị
  void _updateSettings() {
    if (_deviceId.isEmpty) {
      print("Không có mã thiết bị");
    }

    _humanDetectionBloc.add(
      UpdateHumanDetectionSettingsEvent(
        deviceId: _deviceId,
        enabled: _isHumanDetectionEnabled,
        sensitivity: _sensitivity,
      ),
    );
  }

  // Cập nhật cài đặt phát hiện chuyển động lên thiết bị
  void _updateMotionDetectionSettings() {
    if (_deviceId.isEmpty) {
      print("Không có mã thiết bị");
      return;
    }

    // Gọi API cập nhật cài đặt phát hiện chuyển động
    _motionDetectionBloc.add(
      UpdateMotionDetectionSettingsEvent(
        deviceId: _deviceId,
        channelId: _channelId,
        enabled: _isMotionDetectionEnabled,
        sensitivity: _motionSensitivity,
      ),
    );
  }

  // Xây dựng giao diện màn hình cấu hình cảnh báo
  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    String? title = args?['title'];

    // In ra deviceId để kiểm tra

    return MultiBlocProvider(
      providers: [BlocProvider.value(value: _humanDetectionBloc), BlocProvider.value(value: _motionDetectionBloc)],
      child: Scaffold(
        appBar: AppBar(
          title: Text('$title', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
          iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
          centerTitle: true,
        ),
        body: Column(
          children: [
            // BLoC listener cho phát hiện hình người
            BlocListener<HumanDetectionBloc, HumanDetectionState>(
              listener: (context, state) {
                if (state is HumanDetectionLoaded) {
                  setState(() {
                    _isHumanDetectionEnabled = state.isEnabled;
                    _sensitivity = state.sensitivity;
                  });
                } else if (state is HumanDetectionUpdateSuccess) {
                  setState(() {
                    _isHumanDetectionEnabled = state.isEnabled;
                    _sensitivity = state.sensitivity;
                  });
                }
              },
              child: Container(),
            ),

            // BLoC listener cho phát hiện chuyển động
            BlocListener<MotionDetectionBloc, MotionDetectionState>(
              listener: (context, state) {
                if (state is MotionDetectionLoaded) {
                  setState(() {
                    _isMotionDetectionEnabled = state.isEnabled;
                    _motionSensitivity = state.sensitivity;
                  });
                } else if (state is MotionDetectionUpdateSuccess) {
                  setState(() {
                    _isMotionDetectionEnabled = state.isEnabled;
                    _motionSensitivity = state.sensitivity;
                  });
                }
              },
              child: Container(),
            ),

            // Nội dung chính của màn hình
            Expanded(
              child: Container(
                color: Theme.of(context).cardColor,
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
                child: Column(
                  children: [
                    // Công tắc bật/tắt phát hiện hình người
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          localization.getTranslation("human_detection_alarm"),
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 14.sp),
                        ),
                        CustomSwitch(
                          value: _isHumanDetectionEnabled,
                          onChanged: (bool value) {
                            setState(() {
                              _isHumanDetectionEnabled = value;

                              // Nếu bật phát hiện hình người, tắt phát hiện chuyển động
                              if (value && _isMotionDetectionEnabled) {
                                _isMotionDetectionEnabled = false;
                                _updateMotionDetectionSettings();

                                // Tìm và cập nhật giá trị switch của phát hiện chuyển động
                                for (var i = 0; i < settingWarningScreen.length; i++) {
                                  if (settingWarningScreen[i].titleKey == "motion_detection_alarm") {
                                    settingWarningScreen[i].switchValue = false;
                                    break;
                                  }
                                }
                              }
                            });
                            _updateSettings();
                          },
                        ),
                      ],
                    ),
                    // Thanh trượt điều chỉnh độ nhạy phát hiện hình người
                    HumanDetectionSensitivitySlider(
                      initialSensitivity: _sensitivity,
                      enabled: _isHumanDetectionEnabled,
                      localization: S.of(context)!,
                      onSensitivityChanged: (sensitivity) {
                        setState(() {
                          _sensitivity = sensitivity;
                        });
                        _updateSettings();
                      },
                    ),

                    SizedBox(height: 10.h),

                    // Công tắc bật/tắt phát hiện chuyển động
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          localization.getTranslation("motion_detection"),
                          style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 14.sp),
                        ),
                        CustomSwitch(
                          value: _isMotionDetectionEnabled,
                          onChanged: (bool value) {
                            setState(() {
                              _isMotionDetectionEnabled = value;

                              // Nếu bật phát hiện chuyển động, tắt phát hiện hình người
                              if (value && _isHumanDetectionEnabled) {
                                _isHumanDetectionEnabled = false;
                                _updateSettings(); // Cập nhật API phát hiện hình người
                              }
                            });
                            _updateMotionDetectionSettings();
                          },
                        ),
                      ],
                    ),

                    // Thanh trượt điều chỉnh độ nhạy phát hiện chuyển động
                    HumanDetectionSensitivitySlider(
                      initialSensitivity: _motionSensitivity,
                      enabled: _isMotionDetectionEnabled,
                      localization: S.of(context)!,
                      onSensitivityChanged: (sensitivity) {
                        setState(() {
                          _motionSensitivity = sensitivity;
                        });
                        _updateMotionDetectionSettings();
                      },
                    ),

                    SizedBox(height: 10.h),

                    // Hiển thị danh sách các tùy chọn cảnh báo khác
                    ...List.generate(settingWarningScreen.length, (index) {
                      return GestureDetector(
                        onTap: () {
                          final route = settingWarningScreen[index].routes;
                          final itemTitle = settingWarningScreen[index].title;
                          final titleKey = settingWarningScreen[index].titleKey;

                          if ((settingWarningScreen[index].isSwitch ?? false)) return;

                          // Hiển thị NotificationTimeBottomSheet khi mục "alarm_message_time"
                          if (titleKey == "alarm_message_time") {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder:
                                  (context) => NotificationTimeBottomSheet(
                                    localization: S.of(context)!,
                                    initialValue: settingWarningScreen[index].labelIcon,
                                    options: const ["1", "2", "3", "4", "5"],
                                    onSave: (value) {
                                      if (value != null) {
                                        // Tạo mới SettingWarningModels với labelIcon được update
                                        final updatedItem = SettingWarningModels(
                                          routes: settingWarningScreen[index].routes,
                                          title: settingWarningScreen[index].title,
                                          titleKey: settingWarningScreen[index].titleKey!,
                                          icon: settingWarningScreen[index].icon!,
                                          labelIcon: value,
                                          labelKey: settingWarningScreen[index].labelKey,
                                          isSwitch: settingWarningScreen[index].isSwitch,
                                          switchValue: settingWarningScreen[index].switchValue,
                                          child: settingWarningScreen[index].child,
                                        );

                                        setState(() {
                                          settingWarningScreen[index] = updatedItem;
                                        });
                                      }
                                    },
                                  ),
                            );
                            return;
                          }

                          if (route != null && route.trim().isNotEmpty) {
                            Navigator.pushNamed(context, route, arguments: {'title': itemTitle, 'deviceId': _deviceId});
                          }
                        },
                        child: Container(
                          margin: EdgeInsets.only(bottom: 10.h),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              (settingWarningScreen[index].child ?? false)
                                  ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        localization.getTranslation(settingWarningScreen[index].titleKey!),
                                        style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 14.sp),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.only(left: 34.w),
                                        child: Container(width: 315.w, height: 2, color: Colors.black),
                                      ),
                                    ],
                                  )
                                  : Text(
                                    localization.getTranslation(settingWarningScreen[index].titleKey!),
                                    style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 14.sp),
                                  ),

                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (settingWarningScreen[index].labelIcon?.isNotEmpty ?? false)
                                    Text(
                                      localization.getTranslation(settingWarningScreen[index].labelKey!),
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 12.sp),
                                    ),

                                  ((settingWarningScreen[index].isSwitch ?? false))
                                      ? Switch(
                                        value: settingWarningScreen[index].switchValue,
                                        onChanged: (value) {
                                          // Kiểm tra xem đây có phải là tùy chọn phát hiện chuyển động không
                                          if (settingWarningScreen[index].titleKey == "motion_detection_alarm") {
                                            setState(() {
                                              // Cập nhật giá trị switch của phát hiện chuyển động
                                              settingWarningScreen[index].switchValue = value;
                                              _isMotionDetectionEnabled = value;

                                              // Nếu bật phát hiện chuyển động, tắt phát hiện hình người
                                              if (value && _isHumanDetectionEnabled) {
                                                _isHumanDetectionEnabled = false;
                                                // Gọi hàm cập nhật API phát hiện hình người
                                                _updateSettings();
                                              }
                                            });

                                            // Gọi hàm cập nhật cài đặt phát hiện chuyển động
                                            _updateMotionDetectionSettings();
                                          } else {
                                            setState(() {
                                              settingWarningScreen[index].switchValue = value;
                                            });
                                          }
                                        },
                                      )
                                      : ((settingWarningScreen[index].child ?? false))
                                      ? Container()
                                      : Icon(settingWarningScreen[index].icon, color: AppTheme.lightSecondButtonColor),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    // Hiển thị thông báo cập nhật
                    BlocBuilder<HumanDetectionBloc, HumanDetectionState>(
                      builder: (context, humanState) {
                        return BlocBuilder<MotionDetectionBloc, MotionDetectionState>(
                          builder: (context, motionState) {
                            // Hiển thị thông báo lỗi Phát hiện con người
                            if (humanState is HumanDetectionError) {
                              // return Container(
                              //   width: double.infinity,
                              //   margin: EdgeInsets.only(top: 10.h),
                              //   padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                              //   color: Colors.red.shade100,
                              //   child: Text(
                              //     humanState.message,
                              //     style: TextStyle(color: Colors.red.shade800, fontSize: 14.sp),
                              //   ),
                              // );
                            }

                            if (motionState is MotionDetectionError) {
                              // return Container(
                              //   width: double.infinity,
                              //   margin: EdgeInsets.only(top: 10.h),
                              //   padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                              //   color: Colors.red.shade100,
                              //   child: Text(
                              //     motionState.message,
                              //     style: TextStyle(color: Colors.red.shade800, fontSize: 14.sp),
                              //   ),
                              // );
                              debugPrint("Xử lý Lỗi khi lấy cài đặt phát hiện chuyển động ở đây");
                            }

                            // Hiển thị thông báo thành công nếu cập nhật thành công
                            if (humanState is HumanDetectionUpdateSuccess ||
                                motionState is MotionDetectionUpdateSuccess) {
                              return Container(
                                width: double.infinity,
                                margin: EdgeInsets.only(top: 10.h),
                                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                                color: Colors.green.shade100,
                                child: Text(
                                  localization.settings_saved,
                                  style: TextStyle(color: Colors.green.shade800, fontSize: 14.sp),
                                ),
                              );
                            }

                            return Container();
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
