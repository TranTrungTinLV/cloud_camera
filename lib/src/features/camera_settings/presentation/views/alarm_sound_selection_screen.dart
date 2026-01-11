import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/injection_container.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/audio_visual_alarm/presentation/bloc/audio_visual_alarm_bloc.dart';
import 'package:camera_app/src/features/audio_visual_alarm/presentation/bloc/audio_visual_alarm_event.dart';
import 'package:camera_app/src/features/audio_visual_alarm/presentation/bloc/audio_visual_alarm_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AlarmSoundSelectionScreen extends StatefulWidget {
  final String deviceId;
  final bool? isAudioEnabled;
  final bool? isFlashingEnabled;
  final String? currentSoundType;

  const AlarmSoundSelectionScreen({
    super.key,
    required this.deviceId,
    this.isAudioEnabled = false,
    this.isFlashingEnabled = false,
    this.currentSoundType,
  });

  @override
  State<AlarmSoundSelectionScreen> createState() => _AlarmSoundSelectionScreenState();
}

class _AlarmSoundSelectionScreenState extends State<AlarmSoundSelectionScreen> {
  late AudioVisualAlarmBloc _audioVisualAlarmBloc;
  String _selectedSoundType = '';

  @override
  void initState() {
    super.initState();
    debugPrint("currentSoundType::::: ${widget.deviceId}");

    _audioVisualAlarmBloc = sl<AudioVisualAlarmBloc>();
    // Chuyển đổi từ tên hiển thị sang giá trị mã hóa
    _selectedSoundType = _getSoundTypeFromName(widget.currentSoundType) ?? 'dog_bark';
    debugPrint("_selectedSoundType::: $_selectedSoundType");
  }

  // Hàm chuyển đổi từ tên hiển thị sang giá trị mã hóa
  String? _getSoundTypeFromName(String? soundTypeName) {
    switch (soundTypeName) {
      case 'custom':
        return S.of(context)!.custom_record;
      case 'dog_bark':
        return S.of(context)!.barking;
      case 'siren':
        return S.of(context)!.whistle;
      default:
        return S.of(context)!.whistle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);

    return BlocProvider.value(
      value: _audioVisualAlarmBloc,
      child: BlocConsumer<AudioVisualAlarmBloc, AudioVisualAlarmState>(
        listener: (context, state) {
          if (state is AudioVisualAlarmLoaded) {
            // Cập nhật _selectedSoundType khi trạng thái được tải
            setState(() {
              _selectedSoundType = state.soundType ?? _selectedSoundType;
            });
          } else if (state is AudioVisualAlarmError) {
            // Hiển thị thông báo lỗi
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Lỗi: ${state.message}'), backgroundColor: Colors.red));
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                localizations?.sound_type ?? "",
                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 20.sp),
              ),
              iconTheme: IconThemeData(color: AppTheme.lightSecondButtonColor),
              centerTitle: true,
            ),
            body: Stack(
              children: [
                // Danh sách các loại âm thanh
                ListView(
                  children: [
                    _buildSoundOption(title: localizations!.custom_record, soundType: 'custom'),
                    _buildDivider(),
                    _buildSoundOption(title: localizations.whistle, soundType: 'siren'),
                    _buildDivider(),
                    _buildSoundOption(title: localizations.barking, soundType: 'dog_bark'),
                  ],
                ),

                // Hiển thị màn hình loading
                if (state is AudioVisualAlarmLoading)
                  Container(
                    color: Colors.black.withOpacity(0.1),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Tạo divider giữa các option
  Widget _buildDivider() {
    return Divider(height: 1, thickness: 1, color: Colors.grey.withOpacity(0.2));
  }

  // Tạo option chọn loại âm thanh
  Widget _buildSoundOption({required String title, required String soundType}) {
    bool isSelected = _selectedSoundType == soundType;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedSoundType = soundType;
        });

        // Gửi sự kiện cập nhật cài đặt âm thanh
        _audioVisualAlarmBloc.add(
          UpdateAudioVisualAlarmSettingsEvent(
            deviceId: widget.deviceId,
            isAudioEnabled: widget.isAudioEnabled!,
            isFlashingEnabled: widget.isFlashingEnabled!,
            soundType: soundType,
          ),
        );
        Navigator.pop(context, soundType);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        color: Theme.of(context).cardColor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w400)),
            if (isSelected) Icon(Icons.check_circle, color: Colors.blue, size: 24.w),
          ],
        ),
      ),
    );
  }
}
