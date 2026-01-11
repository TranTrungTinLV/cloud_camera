import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/tuya_camera/tuya_camera.dart';
import 'package:camera_app/src/widgets/bottom/customBottom.dart';
import 'package:camera_app/src/widgets/customSwitch/switch_custom.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AutoPatrolScreen extends StatefulWidget {
  const AutoPatrolScreen({super.key});

  @override
  State<AutoPatrolScreen> createState() => _AutoPatrolScreenState();
}

class _AutoPatrolScreenState extends State<AutoPatrolScreen> {
  static const dp174 = '174'; // cruise_switch
  static const dp175 = '175'; // cruise_mode
  static const dp176 = '176'; // cruise_time_mode
  static const dp178 = '178'; // memory_point_set
  static const dp179 = '179'; // cruise_status

  late TuyaCameraBloc _bloc;
  TuyaCameraEntity? _device;

  bool _switchValue = false;
  String _mode = "1"; // "1" = toàn cảnh, "0" = điểm nhớ
  String _timeMode = "0";
  String _memory = '';
  String _status = "0";

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _bloc = sl<TuyaCameraBloc>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      _device = args?['device'] as TuyaCameraEntity?;
      if (_device?.devId != null) {
        _bloc.add(GetDeviceByIdEvent(_device!.devId));
      }
    });
  }

  void _setDp(Map<String, dynamic> dps) {
    if (_device == null || _isLoading) return;
    setState(() {
      _isLoading = true;

      // 👇 Cập nhật local ngay để UI phản hồi liền
      if (dps.containsKey(dp174)) _switchValue = _parseBool(dps[dp174]);
      if (dps.containsKey(dp175)) _mode = dps[dp175].toString();
      if (dps.containsKey(dp176)) _timeMode = dps[dp176].toString();
      if (dps.containsKey(dp178)) _memory = dps[dp178].toString();
    });

    _bloc.add(SetDpJsonValueEvent(deviceId: _device!.devId, dps: dps));
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          localizations.auto_patrol,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp),
        ),
        centerTitle: true,
        iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
      ),
      body: BlocListener<TuyaCameraBloc, TuyaCameraState>(
        listener: (context, state) {
          debugPrint('AutoPatrolScreen state: $state');
          if (state is DeviceByIdLoaded) {
            final dev = state.device as TuyaCameraEntity;
            _device = dev;

            final dps = dev.dps;

            setState(() {
              _switchValue = _parseBool(dps[dp174]);
              _mode = dps[dp175]?.toString() ?? "1";
              _timeMode = dps[dp176]?.toString() ?? "0";
              _memory = dps[dp178]?.toString() ?? '';
              _status = dps[dp179]?.toString() ?? "0";
              _isLoading = false;
            });
          } else if (state is TuyaCameraJsonSetSuccess) {
            if (_device?.devId != null) {
              Future.delayed(const Duration(milliseconds: 400), () {
                _bloc.add(GetDeviceByIdEvent(_device!.devId));
              });
            }
          } else if (state is TuyaCameraError) {
            setState(() => _isLoading = false);
          }
        },
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: ListView(
            children: [
              _tile(
                title: localizations.toggle_patrol,
                trailing: CustomSwitch(value: _switchValue, onChanged: _isLoading ? null : (v) => _setDp({dp174: v})),
              ),
              _tile(
                title: localizations.patrol_mode,
                child: Row(
                  children: [
                    _modeButton(localizations.panoramic, "1", dp175),
                    SizedBox(width: 12.w),
                    _modeButton(localizations.site_patrol, "0", dp175),
                  ],
                ),
              ),
              _tile(
                title: localizations.time_mode,
                child: DropdownButton<String>(
                  value: _timeMode,
                  isExpanded: true,
                  items: [
                    DropdownMenuItem(value: "0", child: Text(localizations.by_cycle)),
                    DropdownMenuItem(value: "1", child: Text(localizations.by_schedule)),
                  ],
                  onChanged: (v) => _setDp({dp176: v}),
                ),
              ),
              _tile(title: localizations.patrol_status, trailing: Text(_parseStatus(_status, localizations))),
              _tile(
                title: localizations.setup_patrol_points,
                child: CustomBottom(
                  title: localizations.setup_points,
                  onPressed: () async {
                    final ctrl = TextEditingController(text: _memory);
                    final result = await showDialog<String>(
                      context: context,
                      builder:
                          (_) => AlertDialog(
                            title: Text(localizations.setup_patrol_points),
                            content: TextField(
                              controller: ctrl,
                              decoration: const InputDecoration(hintText: '{"num":1,"region0":...}'),
                              maxLines: 3,
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(localizations.cancel_action),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, ctrl.text),
                                child: Text(localizations.confirm),
                              ),
                            ],
                          ),
                    );
                    if (result != null && result.trim().isNotEmpty) {
                      _setDp({dp178: result});
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile({required String title, Widget? child, Widget? trailing}) {
    return Container(
      padding: EdgeInsets.all(14.w),
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(12.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          SizedBox(height: 10.h),
          if (child != null)
            child
          else
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [if (trailing != null) trailing]),
        ],
      ),
    );
  }

  Widget _modeButton(String label, String value, String dpCode) {
    final selected = _mode == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => _setDp({dpCode: value}),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          decoration: BoxDecoration(
            border: Border.all(color: selected ? AppTheme.lightPrimaryColor : Colors.black),
            borderRadius: BorderRadius.circular(8.r),
            color: selected ? AppTheme.lightPrimaryColor.withOpacity(0.08) : Colors.transparent,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(fontWeight: FontWeight.w600, color: selected ? AppTheme.lightPrimaryColor : null),
            ),
          ),
        ),
      ),
    );
  }

  bool _parseBool(dynamic v) {
    switch (v.toString().toLowerCase()) {
      case '1':
      case 'true':
        return true;
      default:
        return false;
    }
  }

  String _parseStatus(String v, S localizations) {
    switch (v) {
      case '0':
        return localizations.stopped;
      case '1':
        return localizations.running;
      case '2':
        return localizations.paused;
      case '2000':
        return localizations.error_title;
      default:
        return localizations.unknown;
    }
  }
}
