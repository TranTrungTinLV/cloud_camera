import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/camera_settings/presentation/widgets/painter_detection_zone/sensitivity_slider_widget.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DetectionSensivity extends StatefulWidget {
  const DetectionSensivity({super.key});

  @override
  State<DetectionSensivity> createState() => _DetectionSensivityState();
}

class _DetectionSensivityState extends State<DetectionSensivity> {
  String? title;
  TuyaCameraModel? device;
  String? dpSensivity;
  List<String> _range = [];
  int currentLevel = 1;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      setState(() {
        title = (args?['title'] as String?) ?? '';
        device = args?['device'] as TuyaCameraModel?;
        dpSensivity = args?['dpSensivity'] as String? ?? '';
      });
      final devId = device?.devId;

      if (device != null && dpSensivity != null && dpSensivity!.isNotEmpty) {
        _range = getDpRange(device!.schema, dpSensivity!) ?? [];
        debugPrint('📌 motion_sensitivity range = $_range');

        if (devId != null && devId.isNotEmpty) {
          context.read<TuyaCameraBloc>().add(GetDpJsonValueEvent(devId: devId, dpCode: dpSensivity!));
        }
      }
    });
  }

  /// Lấy range theo DP id
  List<String>? getDpRange(List<Map<String, dynamic>> schema, String dpId) {
    try {
      final item = schema.firstWhere((e) => e['id'] == int.parse(dpId));
      final property = item['property'];
      if (property is Map && property['range'] != null) {
        return List<String>.from(property['range']);
      }
    } catch (_) {}
    return null;
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("đây nè");
    final localization = S.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            if (device!.devId.isNotEmpty) {
              context.read<TuyaCameraBloc>().add(GetDeviceByIdEvent(device!.devId));
            }
            Navigator.pop(context, true);
          },
        ),
        title: Text(title ?? '', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 20.sp)),
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
      ),
      body: BlocBuilder<TuyaCameraBloc, TuyaCameraState>(
        builder: (context, state) {
          if (state is DpJsonLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is TuyaCameraError) {
            return Center(child: Text(state.message));
          }
          if (state is DpJsonValueLoaded && state.dpCode == dpSensivity) {
            final v = int.tryParse(state.value.toString());
            if (v != null) currentLevel = v;
          }

          final levels = _range.map((e) => int.tryParse(e) ?? 0).toList()..sort();
          final labels = levels.map((e) => e.toString()).toList();

          return Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 23.h),
                child: Text(
                  localization?.sensitivity_notice ?? '',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13.sp),
                ),
              ),
              Container(
                decoration: BoxDecoration(color: Theme.of(context).cardColor),
                padding: EdgeInsets.symmetric(vertical: 46.h, horizontal: 5.w),
                child: SliderShapeWidget(
                  levels: levels.isNotEmpty ? levels : [0, 1, 2], // fallback
                  initialValue: currentLevel,
                  labels: labels, // hoặc ['Thấp','TB','Cao']
                  onChanged: (newDpValue) {
                    final devId = device?.devId;
                    if (devId == null || devId.isEmpty) return;

                    // 1) cập nhật UI ngay (optimistic)
                    setState(() {
                      currentLevel = newDpValue;
                    });

                    // 2) gửi set
                    context.read<TuyaCameraBloc>().add(
                      SetDpJsonValueEvent(
                        deviceId: devId,
                        dps: {dpSensivity!: newDpValue.toString()}, // enum cần string
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
