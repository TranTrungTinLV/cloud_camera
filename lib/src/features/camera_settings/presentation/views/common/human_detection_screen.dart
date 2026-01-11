import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/core/utils/app_localization_ext.dart';
import 'package:camera_app/src/features/camera_settings/data/datasources/human_detection_data_source.dart';
import 'package:camera_app/src/features/camera_settings/data/repositories/human_detection_repository_impl.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/human_detection/get_human_detection_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/human_detection/update_human_detection_settings_usecase.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/human_detection/human_detection_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/human_detection/human_detection_event.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/human_detection/human_detection_state.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/human_detection_sensitivity_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// Màn hình cài đặt phát hiện hình người
// Cho phép người dùng bật/tắt tính năng và điều chỉnh độ nhạy
class HumanDetectionScreen extends StatefulWidget {
  const HumanDetectionScreen({super.key});

  @override
  State<HumanDetectionScreen> createState() => _HumanDetectionScreenState();
}

class _HumanDetectionScreenState extends State<HumanDetectionScreen> {
  // BLoC xử lý logic nghiệp vụ
  late HumanDetectionBloc _humanDetectionBloc;

  // Trạng thái bật/tắt tính năng
  bool _isDetectionEnabled = false;

  // Độ nhạy của tính năng
  String _sensitivity = 'middle';

  // ID của thiết bị
  String _deviceId = '';

  @override
  void initState() {
    super.initState();

    // Khởi tạo các thành phần cần thiết theo mô hình Clean Architecture
    final dataSource = HumanDetectionDataSourceImpl();
    final repository = HumanDetectionRepositoryImpl(dataSource);

    _humanDetectionBloc = HumanDetectionBloc(
      getHumanDetectionSettingsUseCase: GetHumanDetectionSettingsUseCase(repository),
      updateHumanDetectionSettingsUseCase: UpdateHumanDetectionSettingsUseCase(repository),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Lấy ID thiết bị từ tham số truyền vào
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('deviceId') && args['deviceId'] != null) {
      _deviceId = args['deviceId'];
      print("Sử dụng device ID: $_deviceId");

      // Lấy cài đặt từ thiết bị
      _humanDetectionBloc.add(FetchHumanDetectionSettingsEvent(deviceId: _deviceId));
    } else {
      print("Không có device ID, sử dụng chế độ demo");
      // Chế độ demo khi không có device ID
      setState(() {
        _isDetectionEnabled = false;
        _sensitivity = 'middle';
      });
    }
  }

  @override
  void dispose() {
    // Đóng BLoC khi không cần thiết nữa
    _humanDetectionBloc.close();
    super.dispose();
  }

  // Cập nhật cài đặt lên thiết bị
  void _updateSettings() {
    if (_deviceId.isEmpty) {
      print("Không thể cập nhật cài đặt1: Không có device ID");
      return;
    }

    _humanDetectionBloc.add(
      UpdateHumanDetectionSettingsEvent(deviceId: _deviceId, enabled: _isDetectionEnabled, sensitivity: _sensitivity),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = S.of(context)!;
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    String title =
        args?['title'] ?? localization.getTranslation("human_detection_alarm") ?? "Báo động phát hiện hình người";

    return BlocProvider.value(
      value: _humanDetectionBloc,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
          iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
          centerTitle: true,
        ),
        body: BlocConsumer<HumanDetectionBloc, HumanDetectionState>(
          listener: (context, state) {
            // Xử lý các sự kiện trạng thái
            if (state is HumanDetectionLoaded) {
              // Cập nhật UI khi tải cài đặt thành công
              setState(() {
                _isDetectionEnabled = state.isEnabled;
                _sensitivity = state.sensitivity;
              });
            } else if (state is HumanDetectionUpdateSuccess) {
              // Cập nhật UI và hiển thị thông báo khi cập nhật thành công
              setState(() {
                _isDetectionEnabled = state.isEnabled;
                _sensitivity = state.sensitivity;
              });

              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(localization.settings_saved), backgroundColor: Colors.green));
            } else if (state is HumanDetectionError) {
              // Hiển thị thông báo lỗi
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red));
            }
          },
          builder: (context, state) {
            return Container(
              color: AppTheme.lightSurfaceColor,
              child: Column(
                children: [
                  // Công tắc bật/tắt phát hiện hình người
                  Container(
                    color: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                    margin: EdgeInsets.only(bottom: 1.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(localization.getTranslation("human_detection_alarm"), style: TextStyle(fontSize: 14.sp)),
                        Switch(
                          value: _isDetectionEnabled,
                          onChanged: (bool value) {
                            setState(() {
                              _isDetectionEnabled = value;
                            });
                            _updateSettings();
                          },
                        ),
                      ],
                    ),
                  ),

                  // Thanh trượt điều chỉnh độ nhạy (chỉ hiển thị khi tính năng được bật)
                  HumanDetectionSensitivitySlider(
                    initialSensitivity: _sensitivity,
                    enabled: _isDetectionEnabled,
                    localization: localization,
                    onSensitivityChanged: (sensitivity) {
                      setState(() {
                        _sensitivity = sensitivity;
                      });
                      _updateSettings();
                    },
                  ),

                  // Hiển thị trạng thái đang tải
                  if (state is HumanDetectionLoading)
                    Container(padding: EdgeInsets.all(16.w), child: Center(child: CircularProgressIndicator())),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
