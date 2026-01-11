/// -------------------------------------------------------------------------
/// 📁 device_time_screen.dart
///
/// ✅ Mục đích:
/// Màn hình cài đặt thời gian cho thiết bị (timezone, DST, đồng bộ thời gian).
///
/// ✅ Flow:
/// - Lấy deviceId từ arguments.
/// - Khởi tạo repository + usecases + Bloc.
/// - Bloc gọi FetchDeviceTimeInfoEvent để lấy formatted time, timezone, DST.
/// - Cho phép:
///     + Chọn lại timezone từ dialog.
///     + Bật/tắt DST.
///     + Đồng bộ thời gian thiết bị với thời gian điện thoại.
/// - Bloc cập nhật lại state tương ứng (Loaded, SyncSuccess, SyncFailure...).
/// -------------------------------------------------------------------------
library;

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/features/camera_settings/data/datasources/device_time_data_source.dart';
import 'package:camera_app/src/features/camera_settings/data/repositories/device_time_repository_impl.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_time/get_device_dst_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_time/get_device_time_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_time/get_device_timezone_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_time/get_formatted_time_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_time/sync_device_time_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/device_time/sync_with_phone_time_usecase.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/device_time/device_time_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/device_time/device_time_event.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/device_time/device_time_state.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/Timezone_Selection_Dialog.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DeviceTimeScreen extends StatefulWidget {
  const DeviceTimeScreen({super.key});

  @override
  State<DeviceTimeScreen> createState() => _DeviceTimeScreenState();
}

class _DeviceTimeScreenState extends State<DeviceTimeScreen> {
  late DeviceTimeBloc _deviceTimeBloc;
  bool isDST = false;
  String deviceId = '123455666666';
  int selectedTimezone = DateTime.now().timeZoneOffset.inHours;

  /// 👉 Khởi tạo repository, usecases và DeviceTimeBloc.
  /// 👉 Thiết lập timezone mặc định dựa theo máy.
  @override
  void initState() {
    super.initState();

    // Tìm múi giờ gần nhất
    selectedTimezone = findClosestTimezone();

    // Tạo data source, repository và use cases
    try {
      final dataSource = DeviceTimeDataSourceImpl();
      print("Đã khởi tạo dataSource");

      final repository = DeviceTimeRepositoryImpl(dataSource);
      print("Đã khởi tạo repository");

      final syncDeviceTimeUseCase = SyncDeviceTimeUseCase(repository);
      final getFormattedTimeUseCase = GetFormattedTimeUseCase(repository);
      final getDeviceTimeUseCase = GetDeviceTimeUseCase(repository);
      final getDeviceTimezoneUseCase = GetDeviceTimezoneUseCase(repository);
      final getDeviceDSTUseCase = GetDeviceDSTUseCase(repository);
      final syncWithPhoneTimeUseCase = SyncWithPhoneTimeUseCase(repository);

      print("Use cases được khởi tạo thành công");

      // Tạo và khởi tạo BLoC
      _deviceTimeBloc = DeviceTimeBloc(
        syncDeviceTimeUseCase: syncDeviceTimeUseCase,
        getFormattedTimeUseCase: getFormattedTimeUseCase,
        getDeviceTimeUseCase: getDeviceTimeUseCase,
        getDeviceTimezoneUseCase: getDeviceTimezoneUseCase,
        getDeviceDSTUseCase: getDeviceDSTUseCase,
        syncWithPhoneTimeUseCase: syncWithPhoneTimeUseCase,
      );

      print("Đã khởi tạo thành công BLoC");
    } catch (e) {
      print("Lỗi khi khởi tạo bloc: $e");
    }
  }

  @override
  /// 👉 Lấy deviceId từ arguments (nếu có).
  /// 👉 Gửi FetchDeviceTimeInfoEvent để lấy thông tin thời gian.
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null &&
        args.containsKey('deviceId') &&
        args['deviceId'] != null &&
        args['deviceId'].toString().isNotEmpty) {
      deviceId = args['deviceId'].toString();
      print("Đã lấy được deviceId từ args: $deviceId");
    } else {
      print("Sử dụng deviceId mặc định: $deviceId");
    }

    try {
      // Lấy thông tin thời gian từ thiết bị
      print("Gọi FetchDeviceTimeInfoEvent với deviceId: $deviceId");
      _deviceTimeBloc.add(FetchDeviceTimeInfoEvent(deviceId: deviceId));
    } catch (e) {
      print("Lỗi khi gọi FetchDeviceTimeInfoEvent: $e");
    }
  }

  @override
  void dispose() {
    _deviceTimeBloc.close();
    super.dispose();
  }

  /// 👉 Hiển thị dialog chọn timezone và gửi UpdateTimezoneEvent.
  // Hiển thị hộp thoại chọn múi giờ
  void _showTimezoneSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return TimezoneSelectionDialog(
          selectedTimezone: selectedTimezone,
          onTimezoneSelected: (timezone) {
            setState(() {
              selectedTimezone = timezone;
            });

            try {
              print("Gọi UpdateTimezoneEvent với timezone: $selectedTimezone");
              _deviceTimeBloc.add(UpdateTimezoneEvent(timezone: selectedTimezone));
              print("Đã cập nhật múi giờ thành công");
            } catch (e) {
              print("Lỗi khi cập nhật múi giờ: $e");
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    String? title = args?['title'];

    // Thông tin múi giờ hiển thị
    String getTimezoneDisplay() {
      return formatTimezoneDisplay(selectedTimezone);
    }

    return BlocProvider.value(
      value: _deviceTimeBloc,
      child: Scaffold(
        appBar: AppBar(
          title: Text('$title', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
          iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
          centerTitle: true,
        ),
        body: BlocBuilder<DeviceTimeBloc, DeviceTimeState>(
          bloc: _deviceTimeBloc,
          builder: (context, state) {
            /// 👉 Khi state là Loaded: cập nhật formattedTime, timezone, DST.
            // Biến để lưu thông tin từ state
            String formattedTime = "";
            String timezoneDisplay = getTimezoneDisplay();
            bool isLoading = state is DeviceTimeSyncing || state is DeviceTimeLoading;

            // Cập nhật thông tin từ state
            if (state is DeviceTimeLoaded) {
              formattedTime = state.formattedTime;
              isDST = state.isDST;
              // Chỉ cập nhật múi giờ nếu đang không trong trạng thái load/sync
              if (!isLoading) {
                selectedTimezone = state.timezone;
                timezoneDisplay = state.timezoneDisplay;
              }
            }
            /// 👉 Khi state là SyncSuccess: hiển thị success + update UI.
            else if (state is DeviceTimeSyncSuccess) {
              formattedTime = state.formattedTime;
              timezoneDisplay = state.timezoneDisplay;
            }

            /// 👉 Khi state là SyncFailure: hiển thị lỗi.

            return Container(
              margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 30.h),
              child: Column(
                children: [
                  // Thông tin múi giờ thiết bị
                  GestureDetector(
                    onTap: () {
                      _showTimezoneSelectionDialog();
                    },
                    child: Container(
                      color: Theme.of(context).cardColor,
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 20.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(localization.getTranslation("device_timezone")),
                          Row(
                            children: [
                              Text(timezoneDisplay),
                              SizedBox(width: 4.w),
                              Icon(Icons.arrow_drop_down, size: 20.w),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Thông tin thời gian hệ thống
                  Container(
                    color: Theme.of(context).cardColor,
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 20.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [Text(localization.getTranslation("system_time")), Text(formattedTime)],
                    ),
                  ),

                  SizedBox(height: 10.h),

                  // Cài đặt DST
                  Container(
                    color: Theme.of(context).cardColor,
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text("DST", style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 14.sp)),
                        Switch(
                          value: isDST,
                          onChanged: (value) {
                            setState(() {
                              isDST = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                  // Hiển thị lỗi nếu có
                  if (state is DeviceTimeSyncFailure)
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(top: 10.h),
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                      color: Colors.red.shade100,
                      child: Text(state.error, style: TextStyle(color: Colors.red.shade800, fontSize: 14.sp)),
                    ),

                  // Hiển thị thông báo thành công nếu có
                  if (state is DeviceTimeSyncSuccess)
                    Container(
                      width: double.infinity,
                      margin: EdgeInsets.only(top: 10.h),
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                      color: Colors.green.shade100,
                      child: Text(
                        localization.getTranslation("sync_success"),
                        style: TextStyle(color: Colors.green.shade800, fontSize: 14.sp),
                      ),
                    ),

                  Spacer(),

                  /// 👉 Nút đồng bộ thời gian thiết bị với thời gian điện thoại.
                  /// 👉 Gửi SyncWithPhoneTimeEvent với deviceId, isDST, timezone.
                  CustomBottom(
                    onPressed:
                        isLoading
                            ? () {}
                            : () {
                              try {
                                print(
                                  "Gọi SyncWithPhoneTimeEvent với deviceId: $deviceId, isDST: $isDST, timezone: $selectedTimezone",
                                );
                                _deviceTimeBloc.add(
                                  SyncWithPhoneTimeEvent(deviceId: deviceId, isDST: isDST, timezone: selectedTimezone),
                                );
                              } catch (e) {
                                print("Lỗi khi gọi SyncWithPhoneTimeEvent: $e");
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Lỗi: $e")));
                              }
                            },
                    horizontal: 20.w,
                    title: isLoading ? localization.syncing : (localization.async_time),
                  ),

                  SizedBox(height: 20.h),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
