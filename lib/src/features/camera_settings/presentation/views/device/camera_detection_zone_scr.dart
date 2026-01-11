/*
 * Màn hình cài đặt vùng phát hiện (Detection Zone)
 *
 * Chức năng:
 * - Hiển thị và chỉnh sửa vùng phát hiện chuyển động
 * - Cho phép người dùng kéo/thả các điểm để tạo đa giác
 * - Cho phép điều chỉnh độ nhạy của vùng phát hiện
 * - Lưu và cập nhật cấu hình vùng phát hiện lên máy chủ
 *
 * Các thành phần chính:
 * - DetectionZoneEditor: Hiển thị và cho phép chỉnh sửa vùng phát hiện
 * - DraggablePointWidget: Điểm có thể kéo/thả để thay đổi hình dạng đa giác
 * - ZoneControlButtons: Các nút để xóa và lưu cấu hình
 * - TargetFrameSwitch: Bật/tắt hiển thị khung mục tiêu
 * - SensitivitySlider: Điều chỉnh độ nhạy của vùng phát hiện
 */

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/camera_settings/data/datasources/detection_zone_data_source.dart';
import 'package:camera_app/src/features/camera_settings/data/repositories/detection_zone_repository_impl.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/detection_zone/get_detection_zone_config_usecase.dart';
import 'package:camera_app/src/features/camera_settings/domain/usecases/detection_zone/update_detection_zone_config_usecase.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/detection_zone/detection_zone_bloc.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/detection_zone/detection_zone_event.dart';
import 'package:camera_app/src/features/camera_settings/presentation/bloc/detection_zone/detection_zone_state.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/painter_detection_zone/detection_zone_editor_widget.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/painter_detection_zone/sensitivity_slider_widget.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/painter_detection_zone/zone_controls_button_widget.dart';
import 'package:camera_app/src/widgets/customSwitch/switch_custom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

// ignore: must_be_immutable
class SettingDetectionZoneScreen extends StatefulWidget {
  const SettingDetectionZoneScreen({super.key});
  @override
  State<SettingDetectionZoneScreen> createState() => _SettingDetectionZoneScreenState();
}

class _SettingDetectionZoneScreenState extends State<SettingDetectionZoneScreen> {
  // Danh sách điểm mặc định (6 điểm tạo đa giác)
  List<Offset> points = [];

  bool showTargetFrame = true; // Trạng thái hiển thị khung
  String sensitivity = 'middle'; // Độ nhạy

  // Device ID và Channel ID
  String _deviceId = '';
  final String _channelId = '1'; // Mặc định là kênh 1

  // BLoC quản lý trạng thái khu vực phát hiện
  late DetectionZoneBloc _detectionZoneBloc;

  @override
  void initState() {
    super.initState();

    // Khởi tạo các thành phần
    final dataSource = DetectionZoneDataSourceImpl();
    final repository = DetectionZoneRepositoryImpl(dataSource);

    // Khởi tạo BLoC
    _detectionZoneBloc = DetectionZoneBloc(
      getDetectionZoneConfigUseCase: GetDetectionZoneConfigUseCase(repository),
      updateDetectionZoneConfigUseCase: UpdateDetectionZoneConfigUseCase(repository),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Khởi tạo điểm mặc định với giá trị màn hình
    if (points.isEmpty) {
      double screenWidth = MediaQuery.of(context).size.width;
      double zoneHeight = 252.h;
      double marginLeft = 20; // Margin trái mặc định
      double marginTop = 20; // Margin trên mặc định

      points = [
        Offset(marginLeft, marginTop), // Trên-trái
        Offset(screenWidth / 2, marginTop), // Trên-giữa
        Offset(screenWidth - marginLeft, marginTop), // Trên-phải
        Offset(screenWidth - marginLeft, zoneHeight - marginTop), // Dưới-phải
        Offset(screenWidth / 2, zoneHeight - marginTop), // Dưới-giữa
        Offset(marginLeft, zoneHeight - marginTop), // Dưới-trái
      ];
    }

    // Lấy deviceId từ arguments
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('deviceId') && args['deviceId'] != null) {
      _deviceId = args['deviceId'].toString();
    }

    // Nếu có deviceId, lấy cấu hình khu vực phát hiện
    if (_deviceId.isNotEmpty) {
      _detectionZoneBloc.add(FetchDetectionZoneEvent(deviceId: _deviceId, channelId: _channelId));
    }
  }

  @override
  void dispose() {
    _detectionZoneBloc.close();
    super.dispose();
  }

  // Xóa khu vực (đặt lại về các điểm mặc định)
  void _clearZone() {
    double screenWidth = MediaQuery.of(context).size.width;
    double zoneHeight = 252.h;
    double marginLeft = 20.w; // Margin trái mặc định
    double marginTop = 20.h; // Margin trên mặc định

    final defaultPoints = [
      Offset(marginLeft, marginTop), // Trên-trái
      Offset(screenWidth / 2, marginTop), // Trên-giữa
      Offset(screenWidth - marginLeft, marginTop), // Trên-phải
      Offset(screenWidth - marginLeft, zoneHeight - marginTop), // Dưới-phải
      Offset(screenWidth / 2, zoneHeight - marginTop), // Dưới-giữa
      Offset(marginLeft, zoneHeight - marginTop), // Dưới-trái
    ];

    // Cập nhật state UI
    setState(() {
      points = List.from(defaultPoints);
    });

    // Gửi event xóa khu vực đến BLoC
    if (_deviceId.isNotEmpty) {
      _detectionZoneBloc.add(
        ClearDetectionZoneEvent(
          deviceId: _deviceId,
          channelId: _channelId,
          defaultPoints: defaultPoints,
          enabled: showTargetFrame,
          sensitivity: sensitivity,
        ),
      );
    }
  }

  // Lưu khu vực cài đặt
  void _saveZone() {
    // Gửi event cập nhật khu vực đến BLoC
    if (_deviceId.isNotEmpty) {
      _detectionZoneBloc.add(
        UpdateDetectionZoneEvent(
          deviceId: _deviceId,
          channelId: _channelId,
          points: points,
          enabled: showTargetFrame,
          sensitivity: sensitivity,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    String? title = args?['title'];
    final localizations = S.of(context);
    return BlocProvider.value(
      value: _detectionZoneBloc,
      child: Scaffold(
        appBar: AppBar(
          title: Text('$title', style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp)),
          iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
          centerTitle: true,
        ),
        body: BlocConsumer<DetectionZoneBloc, DetectionZoneState>(
          listener: (context, state) {
            if (state is DetectionZoneLoaded) {
              setState(() {
                points = state.points;
                showTargetFrame = state.enabled;
                sensitivity = state.sensitivity;
              });
            } else if (state is DetectionZoneUpdateSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(localizations?.save_zone_success ?? "Cập nhật thành công!"),
                  backgroundColor: Colors.green,
                ),
              );
            } else if (state is DetectionZoneError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message), backgroundColor: Colors.red));
            }
          },
          builder: (context, state) {
            return Column(
              children: [
                // Detection Zone Editor
                DetectionZoneEditor(
                  points: points,
                  showTargetFrame: showTargetFrame,
                  onPointUpdated: (index, newPoint) {
                    setState(() {
                      points[index] = newPoint;
                    });
                  },
                  isLoading: state is DetectionZoneLoading,
                ),

                // Buttons Row
                ZoneControlButtons(onClear: _clearZone, onSave: _saveZone),

                // Setting Controls
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Column(
                    children: [
                      // Target Frame Switch
                      TargetFrameSwitch(
                        value: showTargetFrame,
                        onChanged: (value) {
                          setState(() {
                            showTargetFrame = value;
                          });
                        },
                        localization: localizations!,
                      ),
                      if (showTargetFrame)
                        // Sensitivity Slider
                        SliderShapeWidget(labels: [], levels: [], initialValue: 0,),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Widget show button to toggle target frame visibility
class TargetFrameSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final S localization;
  const TargetFrameSwitch({super.key, required this.value, required this.onChanged, required this.localization});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(localization.show_editor_zone, style: Theme.of(context).textTheme.bodyLarge),
          CustomSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
